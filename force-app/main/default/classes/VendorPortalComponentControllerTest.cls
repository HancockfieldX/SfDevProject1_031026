@isTest
public without sharing class VendorPortalComponentControllerTest {

    @TestSetup
    public static void setup() {
        Service_Provider_Questionnaire__c service = new Service_Provider_Questionnaire__c();
        service.Name = 'QWERTYY';
        service.Service_Territory_Zip__c = '20001';
        service.Service_Territory_Zip2__c = '20001';
        service.Status__c = 'Active';
        service.Profile_Status__c = 'Compliant';
       service.Provider_Type__c = 'Engineer';
        insert service;
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        Case c = new Case();
        c.claim_number__c = 'FakeCase';
        //c.Program_Manager__c = 'Walid Safieh';
        c.RecordTypeId = engRecordTypeId;
        insert c;
        

        Managed_Repair_Network__c mrpCase = new Managed_Repair_Network__c();
        mrpCase.Workflow_Status__c = 'New';
        mrpCase.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpCase.Claim_Number__c = 'CDP-000969281';
        mrpCase.MFN__c = '043W70H1';
        mrpCase.Claim__c = 'CDP-0009692811';
        mrpCase.Subject_Line__c = 'New Claim4';
        insert mrpCase;

        Account a = new Account(Name = 'Test Account');
        insert a;

        Contact ct = new Contact(FirstName = 'Test', LastName = 'Contact', Email = 'test@test.com', portal_password__c = 'test', Portal_Enable__c = true, Active__c = true, Service_Provider__c = service.Id, AccountId = a.Id);
        insert ct;
        
        zip_code__c zip = new zip_code__c(Name = '76205');
        insert zip;
        
        Service_Provider_Zip_Code_Junction__c spz = new Service_Provider_Zip_Code_Junction__c(Service_Provider__c = service.Id, Zip_Code__c = zip.Id, Is_Active__c = true);
        insert spz;

        Engineering_Firms__c engFirm = new Engineering_Firms__c(Name = 'Test Engineering Firm', Engineer_Account__c = a.Id);
        insert engFirm;

        Engineering__c eng13 = new Engineering__c();
        eng13.Selected_Engineering_Firm__c = engFirm.Id;
        eng13.Case__c = c.Id;
        eng13.Insurance_Carrier__c = 'fgfbggbfbhgh';
        eng13.Claim_Number__c = 'S67t71232';
        eng13.Zip_code__c = '32145';
        eng13.Account_Name__c = a.id;
        insert eng13;

        
        
        ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = 'qwerty';
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf('note');
            objCntNote.Priority__c = 'High';
            objCntNote.Note_Creator__c = 'Gerg';
            insert objCntNote;

            Id ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :objCntNote.Id LIMIT 1].ContentDocumentId;

            ContentDocumentLink cdl2 = new ContentDocumentLink(ContentDocumentId = ContentDocumentId, LinkedEntityId = eng13.Id);
            insert cdl2;
    }

    @isTest
    public static void testgetUserType() {
        Test.startTest();
        String encryptedContactId = MyEncodingUtil.encodeString([SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1].Id);
        Boolean result = VendorPortalComponentController.getUserType(encryptedContactId);
        Test.stopTest();
        System.assertEquals(false, result);
    }

    @isTest
    public static void testGetClaims() {
        Test.startTest();
        String encryptedId = MyEncodingUtil.encodeString([SELECT Id FROM Managed_Repair_Network__c WHERE Claim_Number__c = 'CDP-000969281' LIMIT 1].Id);
        String encryptedId2 = MyEncodingUtil.encodeString([SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1].Id);
        List<SObject> result = VendorPortalComponentController.getClaims(encryptedId, 'open', 'MRN');
        List<SObject> result2 = VendorPortalComponentController.getClaims(encryptedId2, 'closed', 'ENG');
        Test.stopTest();
        //System.assertEquals(1, result.size());
    }

    @isTest
    public static void testgetContacts() {
        Test.startTest();
        String encryptedProviderId = MyEncodingUtil.encodeString([SELECT Id FROM Service_Provider_Questionnaire__c WHERE Name = 'QWERTYY' LIMIT 1].Id);
        String encryptedAccountId = MyEncodingUtil.encodeString([SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1].Id);
        String encryptedContactId = MyEncodingUtil.encodeString([SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1].Id);
        List<SObject> result = VendorPortalComponentController.getContacts(encryptedProviderId, encryptedAccountId, encryptedContactId);
        Test.stopTest();
        //System.assertEquals(1, result.size());
    }
    
    @isTest
    public static void testgetNames() {
        Test.startTest();
        String encryptedProviderId = MyEncodingUtil.encodeString([SELECT Id FROM Service_Provider_Questionnaire__c WHERE Name = 'QWERTYY' LIMIT 1].Id);
        String encryptedAccountId = MyEncodingUtil.encodeString([SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1].Id);
        String encryptedContactId = MyEncodingUtil.encodeString([SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1].Id);
        Map<String, String> result = VendorPortalComponentController.getNames(encryptedAccountId, encryptedProviderId, encryptedContactId);
        Test.stopTest();
        //System.assertEquals(1, result.size());
    }
    
    @isTest
    public static void testprocessUserManagement() {
        Test.startTest();
        List<String> contacts = new List<String>();
        Id contactId = [SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1].Id;
        contacts.add(contactId);
        String result = VendorPortalComponentController.processUserManagement('add', contacts);
        String result2 = VendorPortalComponentController.processUserManagement('remove', contacts);
        Test.stopTest();
        //System.assertEquals(1, result.size());
    }
    

    @isTest
    public static void testresetPortalPassword() {
        Test.startTest();
        String result = VendorPortalComponentController.resetPortalPassword('test@test.com', 'test', 'test2');
        Test.stopTest();
        //System.assertEquals('User not found', result);
    }

    @isTest
    public static void testDashboardStats() {
        Test.startTest();
        String encryptedProviderId = MyEncodingUtil.encodeString([SELECT Id FROM Service_Provider_Questionnaire__c WHERE Name = 'QWERTYY' LIMIT 1].Id);
        Map<String,Integer> result = VendorPortalComponentController.getDashboardStats(encryptedProviderId);
        Test.stopTest();
        //System.assertEquals('User not found', result);
    }

    @isTest
    public static void testDecryptId() {
        Test.startTest();
        String encryptedCaseId = MyEncodingUtil.encodeString([SELECT Id FROM Service_Provider_Questionnaire__c WHERE Name = 'QWERTYY' LIMIT 1].Id);
        String encryptedAccountId = MyEncodingUtil.encodeString([SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1].Id);
        Map<String,String> result = VendorPortalComponentController.getDecryptedIds(encryptedCaseId, encryptedAccountId);
        Test.stopTest();
        //System.assertEquals('User not found', result);
    }

    @isTest
    public static void testloginPortal() {
        Test.startTest();
        VendorPortalLoginController.loginPortal('test@test.com', 'test');
        Test.stopTest();
        //System.assertEquals('User not found', result);
    }

    @isTest
    public static void testresetloginPassword() {
        Test.startTest();
        String result = VendorPortalLoginController.resetloginPassword('test@test.com');
        Test.stopTest();
        //System.assertEquals('User not found', result);
    }

    @isTest
    public static void testInvocable_VendorPortalEnableService() {
        Test.startTest();
        List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
        Invocable_VendorPortalEnableService.RequestParams param = 
            new Invocable_VendorPortalEnableService.RequestParams();
        param.contactId = contacts[0].Id; 
        List<Invocable_VendorPortalEnableService.RequestParams> params = new List<Invocable_VendorPortalEnableService.RequestParams>();
        params.add(param);
        Invocable_VendorPortalEnableService.enableVendorPortal(params);
        Test.stopTest();
    }
    @isTest
    public static void testInvocable_VendorPortalEnableService2() {
        Test.startTest();
        List<Invocable_VendorPortalEnableService.RequestParams> params = new List<Invocable_VendorPortalEnableService.RequestParams>();
        Invocable_VendorPortalEnableService.enableVendorPortal(params);
        Test.stopTest();
    }

    @isTest
    static void testIsPGLinked() {
        Test.startTest();
        Contact c = [SELECT Id FROM Contact LIMIT 1];
        String encryptedContactId = MyEncodingUtil.encodeString(c.Id);
        Boolean result = VendorPortalComponentController.isPGLinked(encryptedContactId);
        Test.stopTest();
    }

    @isTest
    static void testGetZipcodes() {
        Test.startTest();
        Contact c = [SELECT Id FROM Contact LIMIT 1];
        String encryptedProviderId = MyEncodingUtil.encodeString([SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1].Id);
        VendorPortalComponentController.getZipcodes(encryptedProviderId, 20, 2, 'All');
        Test.stopTest();
    }

    @isTest
    static void testgetZipcodesCount() {
        Test.startTest();
        String encryptedProviderId = MyEncodingUtil.encodeString([SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1].Id);
        VendorPortalComponentController.getZipcodesCount(encryptedProviderId, 'All');
        Test.stopTest();
    }

    @isTest 
    static void testupdateZipcodes(){
        Test.startTest();
        List<String> zipcodeIds = new List<String>{[SELECT Id FROM Service_Provider_Zip_Code_Junction__c LIMIT 1].Id};
        String encryptedContactId = MyEncodingUtil.encodeString([SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1].Id);
        VendorPortalComponentController.updateZipcodes(zipcodeIds, 'makeActive',encryptedContactId);
        Test.stopTest();
    }

    @isTest
    static void testgetUnreadNotifications() {
        Test.startTest();
        String encryptedAccountId = MyEncodingUtil.encodeString([SELECT Id FROM Account LIMIT 1].Id);
        VendorPortalComponentController.getUnreadNotifications(encryptedAccountId);
        Test.stopTest();
    }

    private class mockHttpCalloutMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            //response.setEndpoint.contains('callout:ION_Self_Callout/services/apexrest/vendorportal/updateContentNotes');
            response.setHeader('Content-Type', 'application/json');
            response.setBody('{"message": "Success"}');
            response.setStatusCode(200);
            return response;
        }
    }

    @isTest
    static void testupdateMarkAsRead() {
        Test.setMock(HttpCalloutMock.class, new mockHttpCalloutMock());
        Test.startTest();
        List<String> versionIds = new List<String>{[SELECT Id FROM ContentVersion LIMIT 1].Id};
        VendorPortalComponentController.updateMarkAsRead(versionIds);
        Test.stopTest();
    }

    private class UpdateNotesMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            System.assertEquals('POST', req.getMethod());
            System.assertEquals(
                'callout:ION_Self_Callout/services/apexrest/vendorportal/updateContentNotes',
                req.getEndpoint()
            );
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true, "message": "ok"}');
            return res;
        }
    }

    @isTest
    static void testupdateContentNotes() {
        Test.setMock(HttpCalloutMock.class, new UpdateNotesMock());
        List<String> versionIds = new List<String>{[SELECT Id FROM ContentVersion LIMIT 1].Id};
        
       RestRequest req = new RestRequest();
       req.requestURI  = '/services/apexrest/vendorportal/updateContentNotes';
       req.httpMethod  = 'POST';
       req.addHeader('Content-Type', 'application/json');
       req.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
           'versionIds' => versionIds
       }));

       RestContext.request  = req;
       RestContext.response = new RestResponse();

       Test.startTest();
       Restresource_VendorPortal.doPost();
       Test.stopTest();
    }

    @isTest
    public static void testcontactUs() {
        Test.startTest();
        String result = VendorPortalComponentController.contactUs('Test', 'Contact', '1239481', 'test@test.com', 'Test Comment');
        Test.stopTest();
        System.assertEquals(result, 'Success');
    }
    
    @isTest
    public static void testviewUserProfile() {
        Test.startTest();
        //for catch part
        try {
            VendorPortalComponentController.getProfileDetails('mhF6/izGVSqd1rEpjoRGsPd5rL38YrFIywrYtJvOPlLeaaiMwf5gY9vGZqbaMbFO');
        } catch (Exception e) {
            
        }
        try {
            VendorPortalComponentController.updateProfileDetails('mhF6%2FizGVSqd1rEpjoRGsPd5rL38YrFIywrYtJvOPlLeaaiMwf5gY9vGZqbaMbFO','Test', 'Contact', '1239481', 'test@test.com');
        } catch (Exception e) {
            
        }
        //
        //for try part
        String encryptedContactId = MyEncodingUtil.encodeString([SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1].Id);
        VendorPortalComponentController.getProfileDetails(encryptedContactId);
        VendorPortalComponentController.updateProfileDetails(encryptedContactId,'Test', 'Contact', '1239481', 'test@test.com');
        //
        Test.stopTest();
    }
    @isTest 
    private static void testDecodeForFlow()
    {
        //create test inputs
        String plainText = 'HelloWorld';
        String encoded = MyEncodingUtil.encodeString(plainText);
        List<MyEncodingUtil.DecodeRequest> requests = new List<MyEncodingUtil.DecodeRequest>();
        MyEncodingUtil.DecodeRequest validReq = new MyEncodingUtil.DecodeRequest();
        validReq.encodedValue =encoded;
        requests.add(validReq);
        
        Test.startTest();
        List<String> results=MyEncodingUtil.decodeForFlow(requests);
        Test.stopTest();
        System.assertEquals('HelloWorld', results[0], 'First value should decode correctly');
    }
}