public class RefreshServiceController {
    
    @AuraEnabled     // Method must be AuraEnabled in apex
    public static String refreshProfileRecord(String recordId)
    {
        String response = '';
       list<Service_Provider_Questionnaire__c> services = [SELECT Id, Name, Profile__c FROM Service_Provider_Questionnaire__c 
                                                           WHERE id=:recordId];
        if(services.size()>0)
        {
            Service_Provider_Questionnaire__c service = services[0];
            if(service.Profile__c != null)
            {
                list<String> profileIds = new list<String>();
                profileIds.add(service.Profile__c);
                Database.executeBatch(new GetAllProfilesBatch(profileIds),1);  response = 'Success';
            }
            else
            {
                response = 'No Profile'; 
            }
        }
        else
        {
            response = 'No Service'; 
        }
        return response;
    }
}