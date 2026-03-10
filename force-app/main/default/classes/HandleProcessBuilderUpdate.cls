public without sharing class HandleProcessBuilderUpdate {
    
    @InvocableMethod(label='Update Engineering' description='Update the list of Engineering to the specified Case IDs.')
    public static void updateEngRec(List<Id> caseIds){
        System.debug('updateEngReccaseIdsList :- '+ caseIds);
        
        set<string> caseRecIds = new set<string>();
        
        
        if(caseIds != null
           && !caseIds.isEmpty()){
               for(Id str : caseIds){
                   caseRecIds.add(string.valueof(str));
               }
           }
         //get metadate list
        List<Case_Engineering_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        
        //this map contains case Id as a key and Engineering Record as a key
        map<Id,Engineering__c> engRecMap = new  map<Id,Engineering__c>();
          engRecMap  = getEngineeringRecordMap(caseRecIds);
          System.debug('engRecMap :- '+ engRecMap);
        
        if(engRecMap == null
          || engRecMap.isEmpty()){
              List<case> dupList = getcaserec(caseRecIds);
              
              System.debug('dupList :- '+ dupList);
              if(dupList != null
                && !dupList.isEmpty()){
                    set<string> engIds = new set<string>();
                    map<string,string> engrecmaps = new map<string,string>();
                    for(case c : dupList){
                        engIds.add(c.Engineering_Id__c);
                        engrecmaps.put(c.Engineering_Id__c,c.Id);
                    }
                    
                    engRecMap = getEngRecMap(engIds,engrecmaps);
              }
              
        }
        System.debug('engRecMap 2:- '+ engRecMap);
        
        //store case record with total field values
        List<Case> caseList = new List<case>();
         System.debug('caseList :- '+ caseList);
        
        //this list will be used to update the Engineering Record.
        List<Engineering__c> updatedEngineeringList = new List<Engineering__c>();
       
        if(caseRecIds != null
           && !caseRecIds.isEmpty()){
               //get case records
               caseList =  CaseQueries.fetchCaseRecList(caseRecIds);
               
               if(caseList != null
                  && !caseList.isEmpty()
                  && engRecMap != null
                  && !engRecMap.isEmpty()){
                      for(case updatedCase : caseList){
                          if(engRecMap.containsKey(updatedCase.Id)){
                              Engineering__c RelatedEngRec = engRecMap.get(updatedCase.Id);
                              //modify the Enginnering record and add into list.
                              updatedEngineeringList.add(updateEngineeringRec(updatedCase,RelatedEngRec.Id,fieldsVAlList));
                          }
                      }
                  }
               
               System.debug('updatedEngineeringList :- '+ updatedEngineeringList);
               
               if(updatedEngineeringList != null
                 && !updatedEngineeringList.isEmpty()){
                     StopTriggerRecursion.updateCaseRec = false;
                   update updatedEngineeringList;
                     System.debug('updatedEngineeringList 2:- '+ updatedEngineeringList);
               }
           }
        
    }
    
    private static Engineering__c updateEngineeringRec(Case caseRec,string engRecId,List<Case_Engineering_Mapping__mdt> lstFieldMapping){
        System.debug('engRecId :- '  + engRecId);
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
        system.debug('\n--engRec--'+engRec);
        return engRec;
    }
    
    // this method will be used to fetch Emgineering record by their parent(Case) Id.
    private static map<Id,Engineering__c> getEngineeringRecordMap(Set<string> caseId){
        List<Engineering__c> engList = [SELECT Id,Case__c,Parent_Id__c 
                                        FROM Engineering__c 
                                        WHERE Case__c IN: caseId 
                                        OR Parent_Id__c IN: caseId FOR UPDATE];
        map<Id,Engineering__c> engMap = new map<Id,Engineering__c>();
        for(Engineering__c eng : engList){
            engMap.put(eng.Case__c, eng);
        }
        return engMap;
    }
    
    // this method will be used to fetch Emgineering record by their parent(Case) Id.
    private static map<Id,Engineering__c> getEngRecMap(Set<string> engId,map<string,string> engrecmap){
        List<Engineering__c> engList = [SELECT Id,Case__c,Parent_Id__c 
                                        FROM Engineering__c 
                                        WHERE Id IN: engId FOR UPDATE];
        map<Id,Engineering__c> engMap = new map<Id,Engineering__c>();
        for(Engineering__c eng : engList){
            engMap.put(engrecmap.get(eng.Id), eng);
        }
        return engMap;
    }
    
    
    
    
      // this method will be used to fetch the custom metaData Records.
    // these records will be used to Insert and update Engineering record.
    private static List<Case_Engineering_Mapping__mdt>  getCustomMetaData(){
        return [SELECT Id,Case_Field__c,Engineering_Field__c,Type__c 
                FROM Case_Engineering_Mapping__mdt];
    }
    
    public static List<case> getcaserec(Set<string> caseId){
        return [SELECT Id,Engineering_Id__c
                FROM Case 
                WHERE Id IN: caseId];
    }
}