public class programManagerListController {
    
    @AuraEnabled(Cacheable=true)
    public static List<Data> getProgramManagerData(){
        List<Data> records = new List<Data>();
        Map<String,Data> mapOfManager = new Map<String,Data>();
        List<AggregateResult> results = [SELECT count(Id),Program_Manager__c 
                                         FROM Managed_Repair_Network__c 
                                         WHERE PRN_Claim_Status__c Not IN ('Awaiting Payment','Closed','Job Not Sold','Ready to Pay','Subrogation')
                                         AND Program_Manager__c!=null 
                                         GROUP BY Program_Manager__c 
                                         ORDER BY count(Id) asc];
        for(AggregateResult aggResult : results){
            Data data = new Data(String.valueOf(aggResult.get('Program_Manager__c')));
            data.countOfMRN= Integer.valueOf(aggResult.get('expr0'));
            mapOfManager.put(String.valueOf(aggResult.get('Program_Manager__c')),data);
        }
        List<AggregateResult> engineeringResults = [SELECT count(Id),Program_Manager__c 
                                                    FROM Engineering__c 
                                                    WHERE Status__c Not IN ('Invoiced','Closed','Cancelled','Ready to Pay','Awaiting Payment')
                                                    AND Program_Manager__c!=null 
                                                    GROUP BY Program_Manager__c 
                                                    ORDER BY count(Id) asc];
        for(AggregateResult aggResult : engineeringResults){
            if(mapOfManager.containsKey(String.valueOf(aggResult.get('Program_Manager__c')))){
                mapOfManager.get(String.valueOf(aggResult.get('Program_Manager__c'))).countOfERN=Integer.valueOf(aggResult.get('expr0'));
            }else{
                Data data = new Data(String.valueOf(aggResult.get('Program_Manager__c')));
                data.countOfERN= Integer.valueOf(aggResult.get('expr0'));
                mapOfManager.put(String.valueOf(aggResult.get('Program_Manager__c')),data);
            }
        }
        Map<String,Data> mapOfMgr = createPicklist();
        List<String> names = new List<String>();
        for(User usr : [SELECT Name FROM User where IsActive = true AND Name IN: mapOfMgr.keySet()]){
            names.add(usr.Name);
        }
        for(String manager:mapOfManager.keySet()){
            if(names.contains(manager))
                mapOfMgr.put(manager,mapOfManager.get(manager));
        }
        return mapOfMgr.values();
    }
    
    private static Map<String,Data> createPicklist(){
        Map<String,Data> mapOfMgr = new Map<String,Data>();
        String sobjName = 'Managed_Repair_Network__c';
        String objField = 'Program_Manager__c';
        List<Schema.DescribeSObjectResult> describeResults = Schema.describeSObjects(new List<String>{sobjName});
        Schema.DescribeFieldResult fieldResult = Managed_Repair_Network__c.Program_Manager__c.getDescribe();
        if(fieldResult != null && fieldResult.getType().toString() == 'PICKLIST') {
            List<Schema.PicklistEntry> picklistValues = fieldResult.getPicklistValues();
            for(Schema.PicklistEntry picklistEntry : picklistValues) {
                System.debug('API Name: ' + picklistEntry.getValue());
                System.debug('Label: ' + picklistEntry.getLabel());
                System.debug('Is Active: ' + picklistEntry.isActive());
                System.debug('Is Default: ' + picklistEntry.isDefaultValue());
                mapOfMgr.put(picklistEntry.getLabel(),new Data(picklistEntry.getLabel()));
            }
        }
        return mapOfMgr;
    }
    
    @AuraEnabled
    public static void setProgramManager(Id recordId,String name){
        SObject sobj = recordId.getSObjectType().newSObject(recordId) ;
        sobj.put('Program_Manager__c',name);
        UPDATE sobj;
    }
    
    public class Data{
        @AuraEnabled
        public String name;
        @AuraEnabled
        public Integer countOfMRN=0;
        @AuraEnabled
        public Integer countOfERN=0;
        public Data(String name){
            this.Name=name;
        }
    }
}