public class SyncMRNToCase {
    
    
    // this method will be used to fetch the custom metaData Records.
    // these records will be used to Insert and update Engineering record.
    private static List<Case_MRN_Mapping__mdt>  getCustomMetaData(){
        return [SELECT Id,Case_Field__c,MRN_Field__c,Type__c 
                FROM Case_MRN_Mapping__mdt];
    }
    
    // this method is used to create the engineering object record when new case is inserted
    public static void createCaseRec(List<Managed_repair_network__c> newMRNRecList){
        List<Case> caseRecList = new List<Case>();
        
        // Case  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        System.debug('caseRecordTypeId ' + caseRecordTypeId);
        
        //get metadate list
        List<Case_MRN_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        Set<ID> MRNRecIds = new Set<ID>();
        for(Managed_repair_network__c mrn : newMRNRecList){
            Case caseRecord = makeCaseInstance(mrn, fieldsVAlList);
            // calling method to make engg object for insert
            CaseRecList.add(caseRecord);
            MRNRecIds.add(mrn.id);
            
        }  
        System.debug('CaseRecList :- '+CaseRecList);
        if(CaseRecList != null && !CaseRecList.isEmpty()){
            //This statement will be used to stop trigger recursion.
            StopTriggerRecursion.insertCaseRecMRN = False;
            StopTriggerRecursion.UpdateCaseRecMRN = False;
            insert CaseRecList;
            
            
            Map<Id,managed_repair_network__c> updateMRNCaseField = fetchMRN(MRNRecIds);
            for(case cs : CaseRecList){
                managed_repair_network__c mrn = updateMRNCaseField.get(cs.managed_repair_network__c);
                mrn.case__c = cs.id;
                
            }
            StopTriggerRecursion.updateMRNRec = False;
            StopTriggerRecursion.updateCaseRecMRN = False;
            update updateMRNCaseField.values();
            
        }
        
    }
    
    //this method will be used to get Engineering Record map based on their Id set 
    private static Map<Id,Managed_repair_network__c> fetchMRN(Set<Id> MRNIdSet){
        return new Map<Id,Managed_Repair_Network__c>([SELECT Id, Case__c 
                                                      FROM Managed_Repair_Network__c
                                                      WHERE Id IN:MRNIdSet ]);
    }
    
    
    
    
    
    // this method is used for making the instance of the Eng object from case object
    private static Case makeCaseInstance(Managed_repair_network__c mrnRec, List<Case_MRN_Mapping__mdt> lstFieldMapping){
        
        // making Engineering__c instance which will be returned
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case caseRec = new Case();
        caseRec.RecordTypeId = caseRecordTypeId;
        // for each mapping fields
        for(Case_MRN_Mapping__mdt fieldMapping : lstFieldMapping){
            
            // checking field type to get fields value 
            if(fieldMapping.Type__c == 'String') {
                CaseRec.put(fieldMapping.Case_Field__c, (string)MRNRec.get(fieldMapping.MRN_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Date') {
                CaseRec.put(fieldMapping.Case_Field__c, (Date)MRNRec.get(fieldMapping.MRN_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Datetime') {
                CaseRec.put(fieldMapping.Case_Field__c, (Datetime)MRNRec.get(fieldMapping.MRN_Field__c)); 
            }
            
            else if(fieldMapping.Type__c == 'Boolean') {
                CaseRec.put(fieldMapping.Case_Field__c, (boolean)MRNRec.get(fieldMapping.MRN_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Decimal') {
                CaseRec.put(fieldMapping.Case_Field__c, (decimal)MRNRec.get(fieldMapping.MRN_Field__c));
            }
        }
        system.debug('\n--CaseRec--'+CaseRec);
        return CaseRec;
    }
    
    // this method is used to update the engineering object record when their parent case record is updated.
    public static void updateCaseRec(List<Managed_repair_network__c> newMRNRecList, Map<Id,Managed_repair_network__c> oldRecMap){
        
        System.debug('Update Call updateMRNRec');
        List<Case> caseRecList = new List<Case>();
        
        //get metadate list
        List<Case_MRN_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        //this set will be used to store case id 
        Set<string> updatedMRNIDSet = new Set<string>();
        List<Managed_Repair_Network__c> updatedMRNList = new List<Managed_Repair_Network__c>();
        
        set<string> MRNIdSet = new set<string>();
        
        for(Managed_Repair_Network__c mrn : newMRNRecList){
            Managed_Repair_Network__c mrnRec = oldRecMap.get(mrn.Id);
            mrnIdSet.add(mrn.Id);
            for(Case_MRN_Mapping__mdt fieldMapping : fieldsVAlList){
                
                //Check old Case record and new case rocord field values is not equal
                if(mrn.get(fieldMapping.mrn_Field__c) != mrnRec.get(fieldMapping.mrn_Field__c)){
                    updatedmrnIDSet.add(mrn.Id);
                    updatedmrnList.add(mrn);
                    break;
                }
            }
            
            
        }
        System.debug('updatedCaseIDSet -- > '+ updatedmrnIDSet);
        
        if(updatedmrnIDSet != null){
            
            
            //this list will be used to update the Engineering Record.
            List<Case> updatedcaseList = new List<case>();
            
            //this map will be used to get case related Enginnering object
            //this map contains case Id as a key and Engineering Record as a key
            map<Id,Case> caseRecMap = getCaseRecordMap(updatedMRNIDSet);
            if(CaseRecMap != null && !CaseRecMap.isEmpty()){
                list<Id> caseIds = new list<Id>();
                for(Managed_repair_network__c updatedMRN : updatedMRNList){
                    if(CaseRecMap.containsKey(updatedMRN.Id)){
                        Case RelatedCaseRec = CaseRecMap.get(updatedMRN.Id);
                        caseIds.add(RelatedCaseRec.Id);
                        //modify the Enginnering record and add into list.
                        updatedCaseList.add(updateCaseRec(updatedMRN,RelatedCaseRec.Id,fieldsVAlList));
                    }
                    
                }
                System.debug('updatedCaseList :' + updatedCaseList);
                //This statement will be used to stop trigger recursion.
                StopTriggerRecursion.updateCaseRecMRN = False;
                if(updatedCaseList != null && !updatedCaseList.isEmpty()){
                    //Update the engineering record list.
                  list<Case> cases = [SELECT id,CaseNumber FROM Case WHERE id in :caseIds FOR UPDATE];
                    update updatedCaseList;
                }
                
            }
            
        }
        
        
    }
    
    //this method will be use to update the Engineering record based on their parent record.
    private static Case updateCaseRec(Managed_Repair_network__c MRNRec,string CaseRecId,List<Case_MRN_Mapping__mdt> lstFieldMapping){
        System.debug('MRNRecId :- '  + CaseRecId);
        // this record used to update the eng  value
        Case CaseRec = new Case();
        
        
        // for each mapping fields
        for(Case_MRN_Mapping__mdt fieldMapping : lstFieldMapping){
            
            // checking field type to get fields value 
            if(fieldMapping.Type__c == 'String') {
                // update lookup field value
                if(fieldMapping.mrn_Field__c == 'Id' ){
                    if(caseRec.managed_repair_network__c == null &&
                       fieldMapping.Case_Field__c == 'Managed_Repair_Network__c'){
                           caseRec.put(fieldMapping.case_Field__c, (string)mrnRec.get(fieldMapping.mrn_Field__c));
                       }
                }else{
                    // this is not lookup field 
                    caseRec.put(fieldMapping.case_Field__c, (string)MRNRec.get(fieldMapping.MRN_Field__c));
                }
            }
            
            else if(fieldMapping.Type__c == 'Date') {
                CaseRec.put(fieldMapping.Case_Field__c, (Date)MRNRec.get(fieldMapping.MRN_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Datetime') {
                CaseRec.put(fieldMapping.Case_Field__c, (Datetime)MRNRec.get(fieldMapping.MRN_Field__c)); 
            }
            
            else if(fieldMapping.Type__c == 'Boolean') {
                CaseRec.put(fieldMapping.Case_Field__c, (boolean)MRNRec.get(fieldMapping.MRN_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Decimal') {
                CaseRec.put(fieldMapping.Case_Field__c, (decimal)MRNRec.get(fieldMapping.MRN_Field__c));
            }
        }
        caseRec.Id = caseRecId;
        system.debug('\n--caseRec--'+caseRec);
        return caseRec;
    }
    
    
    
    
    
    // this method will be used to fetch Emgineering record by their parent(Case) Id.
    private static map<Id,Case> getCaseRecordMap(Set<string> MRNId){
        List<case> CaseList = [SELECT Id,Managed_repair_network__c
                               FROM Case
                               WHERE managed_repair_network__c IN: MRNId
                              ];
        map<Id,Case> CaseMap = new map<Id,Case>();
        for(Case cs : caseList){
            caseMap.put(cs.managed_repair_network__c, cs);
        }
        return caseMap;
    }
}