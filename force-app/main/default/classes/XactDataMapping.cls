public class XactDataMapping {
    
    public static void setValues(SObject record , XactAssignmentWrapper xactResponse){
        Map<Id,List<Xact_SF_Mapping__mdt>> xactAttributeMap = new Map<Id,List<Xact_SF_Mapping__mdt>>();
        Schema.DescribeSObjectResult  objectName = record.getSObjectType().getDescribe();
        Map<String,Schema.SObjectField> sObjectTypeFields= objectName.fields.getMap();
        List<Xact_SF_Mapping__mdt> sfMappings = [SELECT Salesforce_Field__c,Xact_Attribute__c FROM Xact_SF_Mapping__mdt where Object__c =: objectName.getName()];
        for(Xact_SF_Mapping__mdt sfMapping : sfMappings){
            if(xactAttributeMap.containsKey(sfMapping.Xact_Attribute__c)){
                xactAttributeMap.get(sfMapping.Xact_Attribute__c).add(sfMapping);
            }else{
                xactAttributeMap.put(sfMapping.Xact_Attribute__c,new List<Xact_SF_Mapping__mdt>{sfMapping});
            }
        }
    	List<Xact_Value_Mapping__mdt> xactValueMappings = [SELECT Xact_Attribute__r.DeveloperName,Value__c,Salesforce_Value__c,Xact_SF_Mapping__r.Salesforce_Field__c FROM Xact_Value_Mapping__mdt WHERE Xact_Attribute__c IN: xactAttributeMap.keySet()];
        
        Map<String,Object> jsonResponse = (Map<String,Object>)JSON.deserializeUntyped(JSON.serialize(xactResponse));
        for(String key : jsonResponse.keySet()){
            for(Xact_Value_Mapping__mdt xactValueMapping : xactValueMappings){
                if(key == xactValueMapping.Xact_Attribute__r.DeveloperName && jsonResponse.get(key) == xactValueMapping.Value__c && sObjectTypeFields.containsKey(xactValueMapping.Xact_SF_Mapping__r.Salesforce_Field__c)){
                    record.put(xactValueMapping.Xact_SF_Mapping__r.Salesforce_Field__c, xactValueMapping.Salesforce_Value__c);
                }
            }
        }
    }
}