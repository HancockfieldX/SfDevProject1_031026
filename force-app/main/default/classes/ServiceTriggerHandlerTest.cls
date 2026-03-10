@isTest
public class ServiceTriggerHandlerTest {

    @istest
    public static void m1()
    {
        
         Zip_Code__c zip = new Zip_Code__c(name='34995');
        insert zip;
        Zip_Code__c zip1 = new Zip_Code__c(name='32103');
        insert zip1;
        Zip_Code__c zip2 = new Zip_Code__c(name='34996');
        insert zip2;
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996';
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
        service.Verify_Zip_Codes__c = true;
        Service_Provider_Zip_Code_Junction__c junction = new Service_Provider_Zip_Code_Junction__c();
        junction.Service_Provider__c = service.Id;
        junction.Zip_Code__c = zip.id;
        junction.More_Action_Needed__c = true;
        insert junction;
        update service;
        
        
        
    }
}