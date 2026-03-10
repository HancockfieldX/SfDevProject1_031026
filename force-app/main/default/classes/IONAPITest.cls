@isTest
public class IONAPITest {
    
    // Test Data Setup
    @TestSetup
    public static void setupData() {
        Account acc = new Account(Name = 'Test', Pause_Invoice_Emails__c = true);
        insert acc;
        
        Case c = new Case(
            claim__c = 'test',
            Service_Provider_Billing__c = acc.Id,
            claim_number__c = 'testEngineering'
        );
        insert c;
        
        Service_Provider_Questionnaire__c service = new Service_Provider_Questionnaire__c(
            Name = 'QWERTYY',
            Service_Territory_Zip__c = '20001',
            Service_Territory_Zip2__c = '20001',
            Status__c = 'Active',
            Profile_Status__c = 'Compliant',
            Provider_Type__c = 'Engineer',
            ION_GroupId__c = '21013154001',
            Assignment_E_mail__c = 'Test123@gmail.com'
        );
        insert service;
        
        Managed_Repair_Network__c mrn = new Managed_Repair_Network__c(
            Workflow_Status__c = 'New',
            PRN_Claim_Status__c = 'Ready To Pay',
            Link_to_Claim_System__c = 'linkToClaimSystem',
            Claim_Number__c = 'CDP-00096928',
            MFN__c = '043W70H',
            Claim__c = 'CDP-00096928',
            Subject_Line__c = 'New Claim',
            //Program_Manager__c = 'Greg Nelsen',
            Zip_Code__c = '12345',
            PRN_Job_Completed__c = true,
            Service_Provider__c = service.Id
        );
        insert mrn;
        
        ION_Form__c form = new ION_Form__c(
            Managed_Repair_Network__c = mrn.Id,
            Service_Provider__c = service.Id,
            Status__c = 'Dispatched');
        insert form;
        
        Contact ct = new Contact();
        ct.FirstName = 'TestCt';
        ct.LastName = 'Lasttest';
        ct.Email = 'test@gmail.com';
        ct.ION_UserId__c = 'TESTCT';
        
        INSERT Ct;
    }
    
    
    
    // Mock Callout Class for Form Creation
    
    private class MockIONSelfCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('IONFormCallout')) {
                res.setStatusCode(200);
                res.setBody('"a0B8b00000XYZ123AAB"'); // Fake Form_Response__c Id
            }
            return res;
        }
    }  
    
    public class CheckDispatchedFormsMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"pageData": [{ "identifier": "Form001" },{ "identifier": "Form002" }]}');
            return res;
        }
    }
    
    
    
    
    // Mock Callout Class for Dispatch
    
    private class MockIONDispatchCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/api/1.1/data/dispatch')) {
                res.setStatusCode(200);
                res.setBody('{"dataId": "123456XYZ"}');
            }
            return res;
        }
    }
    private class MockIONDispatchCallout2 implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/api/1.1/data/dispatch')) {
                res.setStatusCode(400);
                res.setBody('{"dataId": "123456XYZ"}');
            }
            return res;
        }
    }
    
    
    // Test: ION Dispatch Flow
    
    @isTest
    public static void testIONAPIServiceExecute() {
        // Register both mocks
        Test.setMock(HttpCalloutMock.class, new MockIONSelfCallout());
        Test.setMock(HttpCalloutMock.class, new MockIONDispatchCallout());
        
        Managed_Repair_Network__c mrn = [
            SELECT Id, Service_Provider__r.ION_GroupId__c
            FROM Managed_Repair_Network__c
            LIMIT 1
        ];
        
        IONAPIServiceExecute.RequestParams rp = new IONAPIServiceExecute.RequestParams();
        rp.ManagedRepairNetworkId = mrn.Id;
        rp.Username = mrn.Service_Provider__r.ION_GroupId__c;
        rp.UserIdORGroupId = 'groupId';
        
        Test.startTest();
        List<IONAPIServiceExecute.ResponseParams> responses = IONAPIServiceExecute.dispatchForm(new List<IONAPIServiceExecute.RequestParams>{ rp });
        Test.stopTest();
        
        System.assertEquals(1, responses.size());
        System.assert(responses[0].ResponseFromION.contains('Success'));
    }
    @isTest
    public static void testIONAPIServiceExecute2() {
        // Register both mocks
        Test.setMock(HttpCalloutMock.class, new MockIONSelfCallout());
        Test.setMock(HttpCalloutMock.class, new MockIONDispatchCallout2());
        
        Managed_Repair_Network__c mrn = [
            SELECT Id, Service_Provider__r.ION_GroupId__c
            FROM Managed_Repair_Network__c
            LIMIT 1
        ];
        
        IONAPIServiceExecute.RequestParams rp = new IONAPIServiceExecute.RequestParams();
        rp.ManagedRepairNetworkId = mrn.Id;
        rp.Username = mrn.Service_Provider__r.ION_GroupId__c;
        rp.UserIdORGroupId = 'groupId';
        
        Test.startTest();
        List<IONAPIServiceExecute.ResponseParams> responses = IONAPIServiceExecute.dispatchForm(new List<IONAPIServiceExecute.RequestParams>{ rp });
        Test.stopTest();
    }
    
    
    
    // Mock Callout for User Create (If needed in your org)
    
    private class MockUserCreateCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/api/1.1/users')) {
                res.setStatusCode(200);
                res.setBody('{"identifier": "123456XYZ"}');
            }
            return res;
        }
    }
    
    
    // Test: ION User Create
    
    @isTest
    public static void testIONAPIUserCreateService() {
        Test.setMock(HttpCalloutMock.class, new MockUserCreateCallout());
        
        Contact ct = new Contact(
            FirstName = 'Yesy2',
            LastName = 'Test2',
            Email = 'test1232@gmali.com'
        );
        insert ct;
        
        Managed_Repair_Network__c mrn = [
            SELECT Id, Service_Provider__r.ION_GroupId__c
            FROM Managed_Repair_Network__c
            LIMIT 1
        ];
        
        IONAPIUserCreateService.RequestParams rp = new IONAPIUserCreateService.RequestParams();
        rp.inputString = ct.Id;
        rp.inputGroupId = mrn.Service_Provider__r.ION_GroupId__c;
        
        Test.startTest();
        IONAPIUserCreateService.processString(new List<IONAPIUserCreateService.RequestParams>{ rp });
        Test.stopTest();
    }
    
    @isTest
    static void testCreateFormDataSuccess() {
        // Get MRN to pass in the body
        Managed_Repair_Network__c mrn = [SELECT Id FROM Managed_Repair_Network__c LIMIT 1];
        
        // Create mock request body
        Map<String, Object> body = new Map<String, Object>{
            'MRNId' => mrn.Id
                };
                    
                    RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/IONFormCallout/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(body));
        RestContext.request = req;
        
        RestResponse res = new RestResponse();
        RestContext.response = res;
        
        Test.startTest();
        Id formResponseId = Restresource_ION_InternalCallout.createFormData();
        Test.stopTest();
        
        System.assertNotEquals(null, formResponseId, 'Form Response ID should not be null');
        
        Form_Response__c createdFormResponse = [SELECT Id, ION_Form__c FROM Form_Response__c WHERE Id = :formResponseId];
        System.assertNotEquals(null, createdFormResponse.ION_Form__c, 'Related ION Form should exist');
    }
    
    // ION resubmit Flow
    private class MockResubmitCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('ION_API/api/1.1/data/')) {
                res.setStatusCode(200);
            }
            return res;
        }
    }
    @isTest
    public static void IONAPIResubmitFormService() {
        Test.setMock(HttpCalloutMock.class, new MockResubmitCallout());
        Managed_Repair_Network__c mrn = [
            SELECT Id, Service_Provider__c, Service_Provider__r.Id, Service_Provider__r.ION_GroupId__c
            FROM Managed_Repair_Network__c
            LIMIT 1
        ];
        
        IONAPIResubmitFormService.RequestParams rp = new IONAPIResubmitFormService.RequestParams();
        rp.ManagedRepairNetworkId = mrn.Id;
        rp.PriorSPId = mrn.Service_Provider__c;
        
        Test.startTest();
        IONAPIResubmitFormService.dispatchForm(new List<IONAPIResubmitFormService.RequestParams>{ rp });
        Test.stopTest();
    }
    @isTest
    static void testDispatchForm_EmptyList() {
        try {
            IONAPIResubmitFormService.dispatchForm(new List<IONAPIResubmitFormService.RequestParams>()); 
        } catch (IllegalArgumentException e) {
            System.assertEquals('Request parameters cannot be empty.', e.getMessage());
        }
    }
    
    @isTest
    static void testDispatchForm_MissingFields() {
        IONAPIResubmitFormService.RequestParams rp = new IONAPIResubmitFormService.RequestParams();
        try {
            IONAPIResubmitFormService.dispatchForm(new List<IONAPIResubmitFormService.RequestParams>{ rp });
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('ManagedRepairNetworkId'));
        }
    }
    
    
    // ION UserDelete Service
    // 
    @isTest
    public static void IONAPIUserDeleteService() {
       // Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.setMock(HttpCalloutMock.class, new MockUserCreateCallout());
        Contact ct = new Contact(
            FirstName = 'Yesy2',
            LastName = 'Test2',
            Email = 'test1232@gmali.com'
        );
        insert ct;
        
        IONAPIUserDeleteService.RequestParams rp = new IONAPIUserDeleteService.RequestParams();
        
        rp.ContactRecordIds = new List<String>{ct.Id};
            rp.Stage='step1';
        
        Test.startTest();
        IONAPIUserDeleteService.processString(new List<IONAPIUserDeleteService.RequestParams>{ rp });
        Test.stopTest();
        IONAPIUserDeleteService.DeleteUserRecord(ct);
    }
    @isTest
    static void testCheckDispatchedFormsInfo() {
        Test.setMock(HttpCalloutMock.class, new CheckDispatchedFormsMock());
        
        Contact testContact = new Contact(
            FirstName = 'Yesy2',
            LastName = 'Test2',
            Email = 'test1232@gmali.com',
            ION_UserId__c = 'testUser123');
        Test.startTest();
        IONAPIUserDeleteService.checkDispatchedFormsInfo(testContact);
        Test.stopTest();
    }
    
        @isTest
    static void testCheckDispatchedFormsInfo2() {
        Test.setMock(HttpCalloutMock.class, new CheckDispatchedFormsMock());
        
        Contact testContact = new Contact(
            FirstName = 'Yesy2',
            LastName = 'Test2',
            Email = 'test1232@gmali.com',
            ION_UserId__c = 'testUser123');
        Test.startTest();
        String JSONString = '{"pageData": [{"identifier": "FORM-001"}]}';
        IONAPIUserDeleteService.processReassignForm(testContact, JSONString);
        Test.stopTest();
    }
    @isTest
    public static void IONAPIUserDeleteService2() {
        
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.setMock(HttpCalloutMock.class, new MockUserCreateCallout());
        Contact ct = new Contact(
            FirstName = 'Yesy2',
            LastName = 'Test2',
            Email = 'test1232@gmali.com'
        );
        insert ct;
        
        IONAPIUserDeleteService.RequestParams rp = new IONAPIUserDeleteService.RequestParams();
        
        rp.ContactRecordIds = new List<String>{ct.Id};
            rp.Stage='step2';
        
        Test.startTest();
        IONAPIUserDeleteService.processString(new List<IONAPIUserDeleteService.RequestParams>{ rp });
        Test.stopTest();
    }
    
    // ION USER EDIT SERVICE
    // 
    @isTest
    public static void IONAPIUserEditService() {
        Test.setMock(HttpCalloutMock.class, new MockUserCreateCallout());
        Contact ct = new Contact(
            FirstName = 'Yesy2',
            LastName = 'Test2',
            Email = 'test1232@gmali.com'
        );
        insert ct;
        
        IONAPIUserEditService.RequestParams rp = new IONAPIUserEditService.RequestParams();
        
        rp.IONUserId = 'Test13521';
        rp.firstName = 'Test2312';
        rp.lastName = 'Tedb24';
        rp.phone = '9989754110';
        
        Test.startTest();
        IONAPIUserEditService.processString(new List<IONAPIUserEditService.RequestParams>{ rp });
        Test.stopTest();
    }
    
    
    // ION Form DELETE SERVICE
    // 
    @isTest
    public static void IONAPIDELETEService() {
        Test.setMock(HttpCalloutMock.class, new MockResubmitCallout());
        
        Managed_Repair_Network__c mrn = [
            SELECT Id, Service_Provider__c, Service_Provider__r.Id, Service_Provider__r.ION_GroupId__c
            FROM Managed_Repair_Network__c
            LIMIT 1
        ];
        
        IONAPIFormDeleteService.RequestParams rp = new IONAPIFormDeleteService.RequestParams();
        
        rp.ManagedRepairNetworkId = mrn.Id;
        
        
        Test.startTest();
        IONAPIFormDeleteService.processDelete(new List<IONAPIFormDeleteService.RequestParams>{ rp });
        Test.stopTest();
    }
    
    // ION USER UPDATE SERVICE
    // 
    @isTest
    public static void testIONAPIUserUpdateService() {
        Test.setMock(HttpCalloutMock.class, new MockUserCreateCallout());
        
        
        IONAPIUserUpdateService.RequestParams rp = new IONAPIUserUpdateService.RequestParams();
        rp.IONUserId = 'TESTBVH';
        rp.groupId = 'grouopsud';
        
        Test.startTest();
        IONAPIUserUpdateService.processString(new List<IONAPIUserUpdateService.RequestParams>{ rp });
        Test.stopTest();
    }
    
    // ION RESENT SAME FORM SERVICE
    // 
    // 
    private class MockResentCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/api/1.1/data')) {
                res.setStatusCode(200);
                res.setBody('{"identifier": "123456XYZ"}');
            }
            return res;
        }
    }
    
    @isTest
    public static void testIONAPIResentService() {
        Test.setMock(HttpCalloutMock.class, new MockResentCallout());
        
        Managed_Repair_Network__c mrn = [SELECT Id FROM Managed_Repair_Network__c LIMIT 1];
        IONAPIResubmitCorrectionService.RequestParams rp = new IONAPIResubmitCorrectionService.RequestParams();
        rp.IONUserId = 'TESTCT';
        rp.FormUniqueId = 'grouopsud12121';
        rp.Instructions = 'TEST DATA';
        rp.MRNId = mrn.Id;
        
        Test.startTest();
        IONAPIResubmitCorrectionService.processString(new List<IONAPIResubmitCorrectionService.RequestParams>{ rp });
        Test.stopTest();
    }
}