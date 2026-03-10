public class SyncCaseToEngineering {
    
    // this method will be used to fetch the custom metaData Records.
    // these records will be used to Insert and update Engineering record.
    private static List<Case_Engineering_Mapping__mdt>  getCustomMetaData(){
        return [SELECT Id,Case_Field__c,Engineering_Field__c,Type__c 
                FROM Case_Engineering_Mapping__mdt];
    }
    
    // this method is used to create the engineering object record when new case is inserted
    public static void createEngineeringRec(List<Case> newCaseRecList){
        List<Engineering__c> engineeringRecList = new List<Engineering__c>();
        
        // Case  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();

        
        //get metadate list
        List<Case_Engineering_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        for(Case cs : newCaseRecList){
            if(cs.RecordtypeId == caseRecordTypeId){
                Engineering__c engRecord = makeEnggInstance(cs, fieldsVAlList);
                // calling method to make engg object for insert
                engineeringRecList.add(engRecord);
            }
        }  

        if(engineeringRecList != null && !engineeringRecList.isEmpty()){
             //This statement will be used to stop trigger recursion.
        StopTriggerRecursion.insertCaseRec = false;
        StopTriggerRecursion.UpdateCaseRec = false;
        StopTriggerRecursion.InsertEngRec = false;
        StopTriggerRecursion.UpdateEngRec = false;
            insert engineeringRecList;
        }
        
    }
    
    // this method is used for making the instance of the Eng object from case object
    private static Engineering__c makeEnggInstance(Case caseRec, List<Case_Engineering_Mapping__mdt> lstFieldMapping){
        
        // making Engineering__c instance which will be returned
        Engineering__c engRec = new Engineering__c();
        
        // for each mapping fields
        for(Case_Engineering_Mapping__mdt fieldMapping : lstFieldMapping){
            
            // checking field type to get fields value 
            if(fieldMapping.Type__c == 'String') {
                engRec.put(fieldMapping.Engineering_Field__c, (string)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Date') {
                engRec.put(fieldMapping.Engineering_Field__c, (Date)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Datetime') {
                engRec.put(fieldMapping.Engineering_Field__c, (Datetime)caseRec.get(fieldMapping.Case_Field__c)); 
            }
            
            else if(fieldMapping.Type__c == 'Boolean') {
                engRec.put(fieldMapping.Engineering_Field__c, (boolean)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Decimal') {
                engRec.put(fieldMapping.Engineering_Field__c, (decimal)caseRec.get(fieldMapping.Case_Field__c));
            }
        }

        
        return engRec;
    }
    
    // this method is used to update the engineering object record when their parent case record is updated.
    public static void updateEngineeringRec(Map<Id,case> oldRecMap,List<Case> newCaseRecList){
        
          System.debug('Update Call updateEngineeringRec');
        List<Engineering__c> engineeringRecList = new List<Engineering__c>();
        
        // case  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        System.debug('caseRecordTypeId ' + caseRecordTypeId);
        
        //get metadate list
        List<Case_Engineering_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        //this set will be used to store case id 
        Set<string> updatedCaseIDSet = new Set<string>();
        List<Case> updatedCaseList = new List<Case>();
        
        set<string> caseIdSet = new set<string>();
        
        for(Case cs : newCaseRecList){
            Case oldRec = oldRecMap.get(cs.Id);
            // Check case recordtype is Engineering
            if(cs.RecordtypeId == caseRecordTypeId){
                caseIdSet.add(cs.Id);
                for(Case_Engineering_Mapping__mdt fieldMapping : fieldsVAlList){
                    
                    //Check old Case record and new case rocord field values is not equal
                    if(cs.get(fieldMapping.Case_Field__c) != oldRec.get(fieldMapping.Case_Field__c)){
                        updatedCaseIDSet.add(cs.Id);
                        updatedCaseList.add(cs);
                        break;
                    }
                }
            }
            
        }
        
        if(updatedCaseIDSet != null){
          
            
            //this list will be used to update the Engineering Record.
            List<Engineering__c> updatedEngineeringList = new List<Engineering__c>();
            
            //this map will be used to get case related Enginnering object
            //this map contains case Id as a key and Engineering Record as a key
            map<Id,Engineering__c> engRecMap = getEngineeringRecordMap(updatedCaseIDSet);
            if(engRecMap != null && !engRecMap.isEmpty()){
                list<Id> enggIds = new list<Id>();
                for(case updatedCase : updatedCaseList){
                    if(engRecMap.containsKey(updatedCase.Id)){
                        Engineering__c RelatedEngRec = engRecMap.get(updatedCase.Id);
                        //modify the Enginnering record and add into list.
                        enggIds.add(RelatedEngRec.Id);
                        updatedEngineeringList.add(updateEngineeringRec(updatedCase,RelatedEngRec.Id,fieldsVAlList));
                    }
                    
                }

                
                 //This statement will be used to stop trigger recursion.
                StopTriggerRecursion.updateCaseRec = false;
                StopTriggerRecursion.updateEngRec = false;
                if(updatedEngineeringList != null && !updatedEngineeringList.isEmpty()){
                     //Update the engineering record list.
                    list<Engineering__c> enggs = [SELECT id,Name FROM Engineering__c WHERE id in :enggIds FOR UPDATE];
                update updatedEngineeringList;
                }
               
            }
            
        }
        
                
        
        if(!System.isFuture()
           && !System.isBatch()){
               // call future method to update engineering milestones fields
               updateMilestonesFields(caseIdSet);
           }
        
    }
    
    //this method will be use to update the Engineering record based on their parent record.
    private static Engineering__c updateEngineeringRec(Case caseRec,string engRecId,List<Case_Engineering_Mapping__mdt> lstFieldMapping){

        
        // this record used to update the eng  value
        Engineering__c engRec = new Engineering__c();
        
        
        // for each mapping fields
        for(Case_Engineering_Mapping__mdt fieldMapping : lstFieldMapping){
            
            // checking field type to get fields value 
            if(fieldMapping.Type__c == 'String') {
                // update lookup field value
                if(fieldMapping.Case_Field__c == 'Id' ){
                    if(engRec.Case__c == null 
                       && fieldMapping.Engineering_Field__c == 'Case__c'
                       || engRec.Parent_Id__c == null
                       && fieldMapping.Engineering_Field__c == 'Parent_Id__c'){
                           engRec.put(fieldMapping.Engineering_Field__c, (string)caseRec.get(fieldMapping.Case_Field__c));
                       }
                }else{
                    // this is not lookup field 
                     engRec.put(fieldMapping.Engineering_Field__c, (string)caseRec.get(fieldMapping.Case_Field__c));
                }
            }
            
            else if(fieldMapping.Type__c == 'Date') {
                engRec.put(fieldMapping.Engineering_Field__c, (Date)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Datetime') {
                engRec.put(fieldMapping.Engineering_Field__c, (Datetime)caseRec.get(fieldMapping.Case_Field__c)); 
            }
            
            else if(fieldMapping.Type__c == 'Boolean') {
                engRec.put(fieldMapping.Engineering_Field__c, (boolean)caseRec.get(fieldMapping.Case_Field__c));
            }
            
             else if(fieldMapping.Type__c == 'Decimal') {
                engRec.put(fieldMapping.Engineering_Field__c, (decimal)caseRec.get(fieldMapping.Case_Field__c));
            }
        }
        engRec.Id = engRecId;

        
        return engRec;
    }
    
    // this method will be used to update the eng object milestones field.
    @future
    public static void updateMilestonesFields(set<string> caseIDSet){
        System.debug(' Future method call ');
        // get case records
        List<case> csRecList = fetchCaseRec(caseIDSet);
        
        Map<Id,CaseMilestone> caseMilestoneMap = fetchCaseMilestones(csRecList);
        map<Id,Engineering__c> engMap = getEngineeringRecordMap(caseIDSet);
        List<Engineering__c> engList = new List<Engineering__c>();
        
       
        for(Case cs : csRecList){
            if(caseMilestoneMap != null && !caseMilestoneMap.isEmpty() 
               && engMap != null && !engMap.isEmpty() 
               && caseMilestoneMap.containsKey(cs.Id) && engMap.containsKey(cs.Id)){
                   
                   CaseMilestone cmileRec = caseMilestoneMap.get(cs.Id);
                   Engineering__c engRec = engMap.get(cs.Id);
                   
                   //Modify the eng rec with milestone vlue
                   engRec.Start_Date__c = cmileRec.StartDate;
                   engRec.Target_Date__c = cmileRec.TargetDate;
                   engRec.MileStone_Name__c = cmileRec.MilestoneType.name;
                   engList.add(engRec);
                   
               }
            else if(engMap.containsKey(cs.Id) && engMap != null && !engMap.isEmpty()){
                Engineering__c engRec = engMap.get(cs.Id);
                
                //Modify the eng rec with milestone vlue
                engRec.Start_Date__c = null;
                engRec.Target_Date__c = null;
                engRec.MileStone_Name__c = '';
                engList.add(engRec);
            }
        }
        //This statement will be used to stop trigger recursion.
        StopTriggerRecursion.updateEngRec = false;
        StopTriggerRecursion.updateCaseRec = false;
        if(engList != null && !engList.isEmpty()){
            update engList;
        }
        
    }
    
    // fetch case records
    private static List<Case> fetchCaseRec(set<string> caseIds){
        return [SELECT Id
                FROM Case
                WHERE Id IN: caseIds];
    }
    
    // get caseMilestone record based on case id
    public static  Map<Id,CaseMilestone> fetchCaseMilestones(List<Case> caseList){
        set<string> caseIDsSet = new set<string>();
        for(Case cs : caseList){
            caseIDsSet.add(cs.Id);
        }
        
        List<CaseMilestone> caseMileList =  [SELECT Id,CaseId,StartDate,TargetDate,
                                             MilestoneTypeId,MilestoneType.name 
                                             FROM CaseMilestone
                                             WHERE CaseId IN: caseIDsSet
                                             ORDER by CreatedDate desc];
        Map<Id,CaseMilestone> caseMileMap = new Map<Id,CaseMilestone>();
        
        if(caseMileList != null && !caseMileList.isEmpty()){
            for(CaseMilestone cmile : caseMileList){
                if(!caseMileMap.containsKey(cmile.CaseId)){
                    caseMileMap.put(cmile.CaseId,cmile);
                }
                
            }
        }
        
        
        return caseMileMap;
    }
    
    
    // this method will be used to fetch Emgineering record by their parent(Case) Id.
    private static map<Id,Engineering__c> getEngineeringRecordMap(Set<string> caseId){
        List<Engineering__c> engList = [SELECT Id,Case__c,parent_id__c 
                                        FROM Engineering__c 
                                        WHERE Case__c IN: caseId
                                       OR Parent_Id__c IN: caseId];
        

        map<Id,Engineering__c> engMap = new map<Id,Engineering__c>();
        for(Engineering__c eng : engList){
            if(eng.case__c != null){
                engMap.put(eng.Case__c, eng);
            }
            else{
                engMap.put(eng.parent_id__c, eng);
                    }
        }

        return engMap;
    }
    
    //this method will be used to delete the Engineering record which is related by delete case record
    public static void deleteEngineeringRec(List<Case> deletedCaseList){

        
        // Engineering  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();

        
        
        Set<string> caseIdSet = new Set<string>();
        for(Case cs : deletedCaseList){
            if(cs.RecordTypeId == caseRecordTypeId){
                caseIdSet.add(cs.Id);
            }
        }
        
        System.debug('caseIdSet :-'+ caseIdSet);
        
        map<Id,Engineering__c> engDeleteRecMAp = getEngineeringRecordMap(caseIdSet);

        if(engDeleteRecMAp != null){
             //This statement will be used to stop trigger recursion.
            StopTriggerRecursion.deleteEngRec = false;
             delete engDeleteRecMAp.values();
        }
    }
    
   
    // this method will be used to update the eng object milestones field.
    public static void updateMilestonesField(set<string> caseIDSet){
        // get case records
        List<case> csRecList = fetchCaseRec(caseIDSet);
        
        Map<Id,CaseMilestone> caseMilestoneMap = fetchCaseMilestones(csRecList);
        map<Id,Engineering__c> engMap = getEngineeringRecordMap(caseIDSet);
        List<Engineering__c> engList = new List<Engineering__c>();
        
       
        for(Case cs : csRecList){
            if(caseMilestoneMap != null && !caseMilestoneMap.isEmpty() 
               && engMap != null && !engMap.isEmpty() 
               && caseMilestoneMap.containsKey(cs.Id) && engMap.containsKey(cs.Id)){
                   
                   CaseMilestone cmileRec = caseMilestoneMap.get(cs.Id);
                   Engineering__c engRec = engMap.get(cs.Id);
                   
                   //Modify the eng rec with milestone vlue
                   engRec.Start_Date__c = cmileRec.StartDate;
                   engRec.Target_Date__c = cmileRec.TargetDate;
                   engRec.MileStone_Name__c = cmileRec.MilestoneType.name;
                   engList.add(engRec);
                   
               }
            else if(engMap.containsKey(cs.Id) && engMap != null && !engMap.isEmpty()){
                Engineering__c engRec = engMap.get(cs.Id);
                
                //Modify the eng rec with milestone vlue
                engRec.Start_Date__c = null;
                engRec.Target_Date__c = null;
                engRec.MileStone_Name__c = '';
                engList.add(engRec);
            }
        }
        //This statement will be used to stop trigger recursion.
        StopTriggerRecursion.updateEngRec = false;
        if(engList != null && !engList.isEmpty()){
            update engList;
        }
        
    }
    
    
}