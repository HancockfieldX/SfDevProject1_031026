@isTest
public class UpdateXactCasesTest {

    @isTest
    public static void m1()
    {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
        account a2 = new account();
        a2.name = 'Maison Insurance';
        insert a2;
        account a3 = new account();
        a3.name = 'Swyfft';
        insert a3;
        account a4 = new account();
        a4.name = 'Olympus Insurance Company';
        insert a4;
        addUtilityClass.addAccountTest();
        contact con = new contact();
        con.lastname = 'dev';
        con.AccountId = a.id;
        insert con;
        
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996';
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        service.Xactnet_Address__c = 'wwiwehi@786';
        insert service;
        
        
        Test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Claim__c = 'qwe23456';
        cs.Service_Provider__c = service.Id;
        cs.mfn__c = '056VRFB';
        cs.RecordTypeId = mrnRecordTypeId;
        cs.PRN_Claim_Status__c = 'New';
        cs.Status = 'New';
        insert cs;
        
        RunXactScript.runScript();
        Test.stopTest();  
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            String body = '<?xml version="1.0" encoding="UTF-8" ?> <ASSIGNMENT_CONFIRMATION transactionId = "056VRFB" claimNumber = "TEST 12345" federalTIN = "" thirdPartyId = "" recipientsId = "" recipientsXNAddress = "WPALMER.GEOMNI" recipientsXM8UserId = "" recipientsCompanyName = "" recipientsUsersName = "wpalmer" carrierId = "3250106" priceList = "FLMI8X_SEP21" cancellation = "0" errorCode = "" errorDescription = "" />';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(201);
            return res;
        }
    }
}