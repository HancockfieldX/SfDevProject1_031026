@isTest
public class ServiceProviderWebServiceTest {
    @isTest
    public static void m1()
    {
        Service_Provider_Questionnaire__c service = new Service_Provider_Questionnaire__c();
        service.Name = 'QWERTYY';
        service.Service_Territory_Zip__c = '20001';
        service.Service_Territory_Zip2__c = '20001';
        service.Status__c = 'Active';
        service.Profile_Status__c = 'Compliant';
        service.Provider_Type__c = 'Engineer';
        //service.Unverified_Zip_Codes_2__c = '20001';
        insert service;
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        Service_Provider_Questionnaire__c service1 = new Service_Provider_Questionnaire__c();
        service1.Name = 'QWERTYY1';
        service1.Status__c = 'Active';
        service1.Profile_Status__c = 'Compliant';
        service1.Provider_Type__c = 'Building Consultant';
        insert service1;
        Zip_Code__c zip = new Zip_Code__c(name='20001');
        insert zip;
        Zip_Code__c zip1 = new Zip_Code__c(name='20002');
        insert zip1;
        Zip_Code__c zip2 = new Zip_Code__c(name='20003');
        insert zip2;
        
       /**/ Service_Provider_Zip_Code_Junction__c newjunction  = new Service_Provider_Zip_Code_Junction__c();
        newjunction.Zip_Code__c = zip.Id;
        newjunction.Service_Provider__c = service.Id;
        newjunction.More_Action_Needed__c = true;
        insert newjunction;
        Service_Provider_Zip_Code_Junction__c newjunction1  = new Service_Provider_Zip_Code_Junction__c();
        newjunction1.Zip_Code__c = zip1.Id;
        newjunction1.Service_Provider__c = service.Id;
        newjunction1.More_Action_Needed__c = false;
        insert newjunction1;
        Profile__c profile = new Profile__c();
        profile.Name = 'qwerty';
        profile.profile_id__c = '0404d68d-aad3-4172-9d12-371d42afab20';
        profile.Service_Provider__c = service.Id;
        //profile.Verified_Zip_Codes_1__c = '32103';
        insert profile;
        String body = '{"ZipCode":"20001","ServiceType":""}';
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/ServiceProviderWebService'; 
        req.httpMethod = 'Post';
        req.addHeader('Content', '1'); 
        req.addHeader('Username', label.ServiceProviderAPIUsername); 
        req.addHeader('Password', label.ServiceProviderAPIPassword); 
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        RestContext.response = res; 
        Test.startTest();
        
        ServiceProviderWebService.doPost();
        body = '{"ZipCode":"20001","ServiceType":"Engineer"}';
        req.requestBody = Blob.valueOf(body);
        ServiceProviderWebService.doPost();
        
        body = '{"ZipCode":"20001","ServiceType":""}';
        req.requestBody = Blob.valueOf(body);
        ServiceProviderWebService.doPost();
        
        body = '{"ZipCode":"20001","ServiceType":"Building Consultant"}';
        req.requestBody = Blob.valueOf(body);
        ServiceProviderWebService.doPost();
        
        ServiceProviderWebService.isQualified('Test1;Test 2','Test1');
        Test.stopTest(); 
    }
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            Service_Provider_Questionnaire__c serviceProviders = [SELECT Id, Name FROM Service_Provider_Questionnaire__c LIMIT 1 ];
            String body = '{"ZipCode":"20001","ServiceType":""}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(200);
            return res;
        }
    }
}