public class CaseQueries {

    public static List<Case> fetchCaseRecList(set<string> caseId){
        string fieldName = 'Id ';
         //get metadate list
        List<Case_Engineering_Mapping__mdt> fieldsVAlList = getCustomMetaData();
        for(Case_Engineering_Mapping__mdt metadata : fieldsVAlList){
            if(metadata.Case_Field__c != 'Id'){
                fieldName = fieldName + ','+ metadata.Case_Field__c;
            }
            
        }
        
        string querry = 'SELECT '+ fieldName + '  FROM Case WHERE Id IN: caseId';
        System.debug('querry :- '+querry);
        List<Case> caseList = Database.query(querry);
        System.debug('caseList :- '+caseList);
        return caseList;
    }
    
     // this method will be used to fetch the custom metaData Records.
    // these records will be used to Insert and update Engineering record.
    private static List<Case_Engineering_Mapping__mdt>  getCustomMetaData(){
        return [SELECT Id,Case_Field__c,Engineering_Field__c,Type__c 
                FROM Case_Engineering_Mapping__mdt];
    }
}