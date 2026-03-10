public class SyncEngineeringToCase {
    
    // this method will be used to fetch the custom metaData Records.
    // these records will be used to Insert and update Engineering record.
    private static List<Case_Engineering_Mapping__mdt>  getCustomMetaData(){
        return [SELECT Id,Case_Field__c,Engineering_Field__c,Type__c 
                FROM Case_Engineering_Mapping__mdt];
    }
    
    
    public static void  createCaseRec(List<Engineering__c> newRecList){
        System.debug('createCaseRec :- ' + newRecList);
        // Case  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        System.debug('caseRecordTypeId ' + caseRecordTypeId);
        
        //get metadate list
        List<Case_Engineering_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        List<Case> newCaseList = new List<Case>();
        System.debug('newRecList :- ' +newRecList);
        
        //get wlid user record
        List<User> userList = getUser();
        //this record will be used to update case owner id
        User usr = new User();
        if(userList != null
           && !userList.isEmpty()){
            usr = userList[0];
        }
        
        Set<Id> engRecIds = new Set<Id>();
        
        for(Engineering__c eng : newRecList){
            // calling method to make case object for insert
            newCaseList.add(makeCaseInstance(eng,fieldsVAlList,caseRecordTypeId,usr));
            
            engRecIds.add(eng.Id);
        }
        //This statement will be used to stop trigger recursion.
        StopTriggerRecursion.insertCaseRec = false;
        StopTriggerRecursion.UpdateCaseRec = false;
        StopTriggerRecursion.InsertEngRec = false;
        StopTriggerRecursion.UpdateEngRec = false;
        insert newCaseList;
        System.debug('newCaseList :- ' +newCaseList);
        
        //get Eng records based on their case ids
        Map<Id,Engineering__c> newEngRecMap = fetchEng(engRecIds);
        System.debug('newEngRecMap :- ' +newEngRecMap);
        
        // iterate new inserted case list to update their ids in related Engineering records.
        for(Case cs : newCaseList){
            if(cs.RecordTypeId == caseRecordTypeId){
            Engineering__c Engineering = newEngRecMap.get(cs.Engineering_Id__c);
            Engineering.Case__c = cs.Id;
            Engineering.Parent_Id__c = cs.Id; 
        }
        }
        //This statement will be used to stop trigger recursion.
        StopTriggerRecursion.updateEngRec = false;
        StopTriggerRecursion.UpdateCaseRec = false;
        update newEngRecMap.values();

    }
    
    //this method will be used to get Engineering Record map based on their Id set 
    private static Map<Id,Engineering__c> fetchEng(Set<Id> engIdSet){
        return new Map<Id,Engineering__c>([SELECT Id,Case__c,Parent_Id__c 
                                           FROM Engineering__c 
                                           WHERE Id IN:engIdSet ]);
    }
    
    
    // this method is used for making the instance of the Case object from engineering object
    private static Case makeCaseInstance(Engineering__c engRec, List<Case_Engineering_Mapping__mdt> lstFieldMapping,Id caseRecTypeId,user usrRec){
        
        // making case instance which will be returned
        Case csRec = new Case();
        csRec.RecordtypeId = caseRecTypeId;
        
        //if user rec can not be null then modify case owner 
        if(usrRec != null){
           csRec.OwnerId = usrRec.Id; 
        }
        
        // for each mapping fields
        for(Case_Engineering_Mapping__mdt fieldMapping : lstFieldMapping){
            if(fieldMapping.Case_Field__c != 'StopStartDate' && fieldMapping.Case_Field__c != 'ClosedDate'){
                // checking field type to get fields value 
                if(fieldMapping.Type__c == 'String') {
                    csRec.put(fieldMapping.Case_Field__c, (string)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Date') {
                    csRec.put(fieldMapping.Case_Field__c, (date)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Datetime') {
                    csRec.put(fieldMapping.Case_Field__c, (datetime)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Boolean') {
                    
                    csRec.put(fieldMapping.Case_Field__c, (boolean)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Decimal') {
                    csRec.put(fieldMapping.Case_Field__c, (decimal)engRec.get(fieldMapping.Engineering_Field__c));
                }
            }
           
        }

        return csRec;
    }
    
    //this method will be used to update the parent case record 
    public static void updateCaseRec(List<Engineering__c> updateEngList,Map<Id,Engineering__c> oldEngRecMap){
        //get metadate list
        List<Case_Engineering_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        //this set will be used to store case id 
        Set<string> updatedCaseIDSet = new Set<string>();
        // this list store the eng record which are actually updated
        List<Engineering__c> engUpdatedRecList = new List<Engineering__c>();
        
        //iterate the new updated list to found actual update record and store their parent id in set
        for(Engineering__c engRec : updateEngList){
            Engineering__c  oldEngValue = oldEngRecMap.get(engRec.Id);
            for(Case_Engineering_Mapping__mdt fieldMapping : fieldsVAlList){
                if(engRec.get(fieldMapping.Engineering_Field__c) != oldEngValue.get(fieldMapping.Engineering_Field__c)){
                    updatedCaseIDSet.add(engRec.case__c);
                    engUpdatedRecList.add(engRec);
                    break;
                }
            }
        }
        
        // Check parent Id set values
        if(updatedCaseIDSet != null){
            Map<Id,Case> parentCaseMap = getCaseRec(updatedCaseIDSet);
            List<case> updatedCaseRec = new List<Case>();
                list<Id> caseIds = new list<Id>();
            // Iterate actual updated eng record to update thier related case record
            for(Engineering__c eng : engUpdatedRecList){
                Case cs = parentCaseMap.get(eng.Case__c);
                // get updated case records
                caseIds.add( cs.Id );
                updatedCaseRec.add(updateCaseRec(eng,cs.Id,fieldsVAlList));
                
            }

            //This statement will be used to stop trigger recursion
            //
            StopTriggerRecursion.updateEngRec = false;
            StopTriggerRecursion.updateCaseRec = false;
            list<Case> cases = [SELECT id,CaseNumber FROM Case WHERE id in :caseIds FOR UPDATE];
            update updatedCaseRec;
            
            
            
            
            if(!System.isFuture()
               && !System.isBatch()){
                   //this is future method
                   //method will be used to update the eng rec milestone fields.
                   SyncCaseToEngineering.updateMilestonesFields(updatedCaseIDSet);
               }
        }
        
       
        
        
    }
    
    // this method is used for making the instance of the Case object from engineering object
    private static Case updateCaseRec(Engineering__c engRec,String caseId, List<Case_Engineering_Mapping__mdt> lstFieldMapping){
        
        // making case instance which will be returned
        Case csRec = new Case();
        csRec.Id = caseId;
        // for each mapping fields
        for(Case_Engineering_Mapping__mdt fieldMapping : lstFieldMapping){
            if(fieldMapping.Case_Field__c != 'StopStartDate' && fieldMapping.Case_Field__c != 'ClosedDate'){
                // checking field type to get fields value 
                if(fieldMapping.Type__c == 'String') {
                    if(fieldMapping.Engineering_Field__c == 'Case__c'){
                        
                    }else{
                        csRec.put(fieldMapping.Case_Field__c, (string)engRec.get(fieldMapping.Engineering_Field__c));
                    }
                    
                }
                
                else if(fieldMapping.Type__c == 'Date') {
                    csRec.put(fieldMapping.Case_Field__c, (date)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Datetime') {
                    csRec.put(fieldMapping.Case_Field__c, (datetime)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Boolean') {
                    
                    csRec.put(fieldMapping.Case_Field__c, (boolean)engRec.get(fieldMapping.Engineering_Field__c));
                }
                
                else if(fieldMapping.Type__c == 'Decimal') {
                    csRec.put(fieldMapping.Case_Field__c, (decimal)engRec.get(fieldMapping.Engineering_Field__c));
                }
            }
        }
        csRec.Id = caseId;

        return csRec;
    }
    
    
    
    // get case map based on their case Id
    private static Map<Id,Case> getCaseRec(Set<string> caseIds){
        return new map<Id,Case>([SELECT Id FROM Case WHERE Id IN: caseIds]);
    }
    
    // this method willl be used to delete the case record
    public static void deleteCaseRec(List<Engineering__c> oldEngRec){
        Set<String> caseIDSet = new set<String>();
        for(Engineering__c eng : oldEngRec){
            caseIDSet.add(eng.Parent_Id__c);
        }
        
        // this map will be used to delete the case records.
        Map<Id,Case> parentCaseMap = getCaseRec(caseIDSet);
        
        //This statement will be used to stop the trigger recursion
        StopTriggerRecursion.deleteCaseRec = false;
        
        // Delete case records.
        delete parentCaseMap.values();
    }
    
    //get walid user
    public static List<User> getUser(){
        //return [SELECT Id FROM User 
          //                          WHERE (FirstName='Walid' AND LastName='Safieh')
            //                        AND (Profile.Name = 'System Administrator' AND IsActive = true)];
        	return [
                SELECT id 
				FROM User
				Where Id =: System.Label.ProcessOwner AND IsActive = true
            ];
    }
    
    
    /*
    public static void modifyEngRecbeforeInsert(List<Engineering__c> engRecList){
        //list will be used to update the owner id
        List<User> ownerUserList = [SELECT Id FROM User 
                                    WHERE (FirstName='Walid' AND LastName='Safieh')
                                    AND (Profile.Name = 'System Administrator' AND IsActive = true)];
        
        
        //store the community user record
        List<User> communtityUser = [SELECT Id 
                                     FROM User 
                                     WHERE ContactId != null];
        
        //store the community user ids
        set<string> communityUserIds = new set<string>();
        
        //modify the set values
        if(communtityUser != null
          && !communtityUser.isEmpty()){
              for(User u : communtityUser){
                  communityUserIds.add(u.Id);
              }
        }
        
        //modify the engineering record value
        for(Engineering__c eng : engRecList){
            if(ownerUserList != null
               && !ownerUserList.isEmpty()
               && communityUserIds != null
               && !communityUserIds.isEmpty()
               && communityUserIds.contains(eng.ownerId)){
                   eng.OwnerId = ownerUserList[0].Id;
               }
        }
        
    }   */

}