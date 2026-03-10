public class SyncCaseToMRN {

    
    // this method will be used to fetch the custom metaData Records.
    // these records will be used to Insert and update Engineering record.
    private static List<Case_MRN_Mapping__mdt>  getCustomMetaData(){
        return [SELECT Id,Case_Field__c,MRN_Field__c,Type__c 
                FROM Case_MRN_Mapping__mdt];
    }
    
    // this method is used to create the engineering object record when new case is inserted
    public static void createMRNRec(List<Case> newCaseRecList){
        List<Managed_repair_network__c> MRNRecList = new List<Managed_repair_network__c>();
        
        // Case  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        System.debug('caseRecordTypeId ' + caseRecordTypeId);
        
        //get metadate list
        List<Case_MRN_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        Set <ID> CaseRecIDs = new Set<ID>();
        for(Case cs : newCaseRecList){
            if(cs.RecordtypeId == caseRecordTypeId && cs.Delete_Xact_Ninja_Form__c != True){
                Managed_repair_network__c MRNRecord = makeMRNInstance(cs, fieldsVAlList);
                // calling method to make engg object for insert
                MRNRecList.add(MRNRecord);
                CaseRecIDs.add(cs.id);
            }
        }  
        System.debug('MRNRecList :- '+MRNRecList);
        if(MRNRecList != null && !MRNRecList.isEmpty()){
             //This statement will be used to stop trigger recursion.
            StopTriggerRecursion.insertMRNRec = False;
            StopTriggerRecursion.updateMRNRec = False;
            insert MRNRecList;
            
            
            Map<Id,Case> newCaseRecMap = fetchCase(CaseRecIds);
            for(managed_repair_network__c mrn : MRNRecList){
                case cs = newCaseRecMap.get(mrn.case__c);
                cs.Managed_Repair_Network__c = mrn.id;
                 
            }
            StopTriggerRecursion.updateMRNRec = False;
            StopTriggerRecursion.updateCaseRecMRN = False;
            update newCaseRecMap.values();
           
        }
        
    }
    
        //this method will be used to get Engineering Record map based on their Id set 
    private static Map<Id,Case> fetchCase(Set<Id> CaseIdSet){
        return new Map<Id,Case>([SELECT Id, managed_repair_network__c 
                                           FROM Case
                                           WHERE Id IN:CaseIdSet ]);
    }
    
    // this method is used for making the instance of the Eng object from case object
    private static Managed_repair_network__c makeMRNInstance(Case caseRec, List<Case_MRN_Mapping__mdt> lstFieldMapping){
        
        // making Engineering__c instance which will be returned
        Managed_repair_network__c MRNRec = new Managed_repair_network__c();
        
        // for each mapping fields
        for(Case_MRN_Mapping__mdt fieldMapping : lstFieldMapping){
            
            // checking field type to get fields value 
            if(fieldMapping.Type__c == 'String') {
                MRNRec.put(fieldMapping.MRN_Field__c, (string)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Date') {
                MRNRec.put(fieldMapping.MRN_Field__c, (Date)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Datetime') {
                MRNRec.put(fieldMapping.MRN_Field__c, (Datetime)caseRec.get(fieldMapping.Case_Field__c)); 
            }
            
            else if(fieldMapping.Type__c == 'Boolean') {
                MRNRec.put(fieldMapping.MRN_Field__c, (boolean)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Decimal') {
                MRNRec.put(fieldMapping.MRN_Field__c, (decimal)caseRec.get(fieldMapping.Case_Field__c));
            }
        }
        system.debug('\n--MRNRec--'+MRNRec);
        return MRNRec;
    }
    
    // this method is used to update the engineering object record when their parent case record is updated.
    public static void updateMRNRec(List<Case> newCaseRecList, Map<Id,case> oldRecMap){
        
          System.debug('Update Call updateEngineeringRec');
        List<Managed_repair_network__c> MRNRecList = new List<Managed_repair_network__c>();
        
        // case  record type Id
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        System.debug('caseRecordTypeId ' + caseRecordTypeId);
        
        //get metadate list
        List<Case_MRN_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        //this set will be used to store case id 
        Set<string> updatedCaseIDSet = new Set<string>();
        List<Case> updatedCaseList = new List<Case>();
        
        set<string> caseIdSet = new set<string>();
        
        for(Case cs : newCaseRecList){
            Case oldRec = oldRecMap.get(cs.Id);
            // Check case recordtype is Engineering
            if(cs.RecordtypeId == caseRecordTypeId){
                caseIdSet.add(cs.Id);
                for(Case_MRN_Mapping__mdt fieldMapping : fieldsVAlList){
                    
                    //Check old Case record and new case rocord field values is not equal
                    if(cs.get(fieldMapping.Case_Field__c) != oldRec.get(fieldMapping.Case_Field__c)){
                        updatedCaseIDSet.add(cs.Id);
                        updatedCaseList.add(cs);
                        break;
                    }
                }
            }
            
        }
        System.debug('updatedCaseIDSet -- > '+ updatedCaseIDSet);
        
        if(updatedCaseIDSet != null){
          
            
            //this list will be used to update the Engineering Record.
            List<Managed_repair_network__c> updatedMRNList = new List<Managed_repair_network__c>();
            
            //this map will be used to get case related Enginnering object
            //this map contains case Id as a key and Engineering Record as a key
            map<Id,Managed_repair_network__c> MRNRecMap = getMRNRecordMap(updatedCaseIDSet);
            if(MRNRecMap != null && !MRNRecMap.isEmpty()){
                list<Id> mrnIds = new list<Id>();
                for(case updatedCase : updatedCaseList){
                    if(MRNRecMap.containsKey(updatedCase.Id)){
                        Managed_repair_network__c RelatedMRNRec = MRNRecMap.get(updatedCase.Id);
                        //modify the Enginnering record and add into list.
                        mrnIds.add(RelatedMRNRec.Id);
                        updatedMRNList.add(updateMRNRec(updatedCase,RelatedMRNRec.Id,fieldsVAlList));
                    }
                    
                }
                System.debug('updatedMRNList :' + updatedMRNList);
                 //This statement will be used to stop trigger recursion.
                StopTriggerRecursion.updateMRNRec = False;
                System.debug('StopTriggerRecursion.updateMRNRec :' + StopTriggerRecursion.updateMRNRec);
                if(updatedMRNList != null && !updatedMRNList.isEmpty()){
                     //Update the engineering record list.
                //list<Managed_repair_network__c> mrns = [SELECT id,Name FROM Managed_repair_network__c WHERE id in :mrnIds FOR UPDATE];
                update updatedMRNList;
                }
               
            }
            
        }
        
        
    }
    
    //this method will be use to update the Engineering record based on their parent record.
    private static Managed_repair_network__c updateMRNRec(Case caseRec,string MRNRecId,List<Case_MRN_Mapping__mdt> lstFieldMapping){
        System.debug('MRNRecId :- '  + MRNRecId);
        // this record used to update the eng  value
        Managed_repair_network__c MRNRec = new Managed_repair_network__c();
        
        
        // for each mapping fields
        for(Case_MRN_Mapping__mdt fieldMapping : lstFieldMapping){
            
            // checking field type to get fields value 
            if(fieldMapping.Type__c == 'String') {
                // update lookup field value
                if(fieldMapping.Case_Field__c == 'Id' ){
                    if(MRNRec.Case__c == null &&
                       fieldMapping.MRN_Field__c == 'Case__c'){
                           MRNRec.put(fieldMapping.MRN_Field__c, (string)caseRec.get(fieldMapping.Case_Field__c));
                       }
                }else{
                    // this is not lookup field 
                     MRNRec.put(fieldMapping.MRN_Field__c, (string)caseRec.get(fieldMapping.Case_Field__c));
                }
            }
            
            else if(fieldMapping.Type__c == 'Date') {
                MRNRec.put(fieldMapping.MRN_Field__c, (Date)caseRec.get(fieldMapping.Case_Field__c));
            }
            
            else if(fieldMapping.Type__c == 'Datetime') {
                MRNRec.put(fieldMapping.MRN_Field__c, (Datetime)caseRec.get(fieldMapping.Case_Field__c)); 
            }
            
            else if(fieldMapping.Type__c == 'Boolean') {
                MRNRec.put(fieldMapping.MRN_Field__c, (boolean)caseRec.get(fieldMapping.Case_Field__c));
            }
            
             else if(fieldMapping.Type__c == 'Decimal') {
                MRNRec.put(fieldMapping.MRN_Field__c, (decimal)caseRec.get(fieldMapping.Case_Field__c));
            }
        }
        MRNRec.Id = MRNRecId;
        system.debug('\n--MRNRec--'+MRNRec);
        return MRNRec;
    }
    
    
    
    
    
    // this method will be used to fetch Emgineering record by their parent(Case) Id.
    private static map<Id,Managed_Repair_Network__c> getMRNRecordMap(Set<string> caseId){
        List<Managed_Repair_Network__c> MRNList = [SELECT Id,Case__c 
                                        FROM Managed_Repair_Network__c
                                        WHERE Case__c IN: caseId
                                        ];
        map<Id,Managed_Repair_Network__c> MRNMap = new map<Id,Managed_Repair_Network__c>();
        for(Managed_Repair_Network__c MRN : MRNList){
            MRNMap.put(MRN.Case__c, MRN);
        }
        return MRNMap;
    }
}