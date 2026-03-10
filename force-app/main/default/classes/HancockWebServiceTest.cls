@isTest
public class HancockWebServiceTest {
    
    
    @isTest
    public static void testHancock() {
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        HancockService.getClaimDetailsByClaimNumber('CC12345'); 
        
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        
        Case_MRN_Program_Manager_Setup__c  setting1 = new Case_MRN_Program_Manager_Setup__c();
        setting1.Assignment_Order__c = 1;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        setting1.Current_Case_Count__c = 0;
        setting1.Program_Manager__c = 'Kelly West';
        setting1.Number_Of_Cases__c = 2;
        insert setting1;
        
        
        Case_Engineer_Program_Manager_Assignment__c  setting2 = new Case_Engineer_Program_Manager_Assignment__c();
        setting2.Assignment_Order__c = 1;
        setting2.Account_Name__c = 'American Integrity Insurance Co';
        setting2.Name = 'American Integrity Insurance Co';
        setting2.Current_Case_Count__c = 0;
        setting2.Program_Manager__c = 'Kelly West';
        setting2.Number_Of_Cases__c = 2;
        insert setting2;
        
        
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996'; 
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.AccountId = a.Id;
        caseRec.MFN__c = '41564-56';
        caseRec.Claim__c = 'CC12345';
        caseRec.Subject = 'New Claim';
        caseRec.Case_Origins__c = 'Xact API';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Zip_code__c = '11111';
        caseRec.Initial_Contact_Date__c = DateTime.now();
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Planned_Inspection_Date__c = DateTime.now();
        caseRec.Underwriting_Company__c = 'Southern Fidelity Insurance Company';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.Service_Provider__c = service.Id;
        caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.Send_request_to_Hancock__c = true;
        caseRec.claim_job_type__c = 'General Contractor'; // 
        //caseRec.Hancock_Claim_Id__c = '2033052';
        insert caseRec;
        
        
        
        
        HancockService.createClaim(caseRec.Id);
        
        HancockService.updateInspectionDateTime(caseRec.Id,DateTime.now());
        
        Database.executeBatch( new HancockAllClaimsBatch() );
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleHancockBatch',  CRON_EXP, new ScheduleHancockBatch());
        jobId = System.schedule('ScheduleHancockRequests',  CRON_EXP, new ScheduleHancockRequests());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();  
        
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            String response = '';
            String endpoint = req.getEndpoint();
            if( endpoint.contains('claim-comments') ) {
                response = '{ "ClaimComments": [ { "Id": 19505232, "CommentText": "attempted to call insured at (321) 123-4567 but both numbers are bad ", "CreatedOn": "2022-09-30T08:20:52.223Z", "IsSeenByOthers": true, "ProjectId": 2125783 }, { "Id": 19507506, "CommentText": "attempted to call Preferred Repair Network @ (800) 649-7552 to get a better contact number for insured and adjuster and was not able to talk to a live rep due to hold time being too long. ", "CreatedOn": "2022-09-30T11:10:39.627Z", "IsSeenByOthers": true, "ProjectId": 2125783 } ] }}';
            }
            else if( endpoint.endsWithIgnoreCase('claims') ) {
                response = '[ { "ClaimId": 2033052, "ProjectNumber": "2209290852", "CompanyId": 881 } ]';
            }
            else if( endpoint.endsWithIgnoreCase('claim') ) {
                response = '{ "result": "success", "description": "Claim created with Claim Number test-Mo6", "data": { "Claim ID": 2033052, "Project Number": 2208250001, "InspectionScheduled": false } }';
            }
            else if( endpoint.contains('claim-assets') ) {
                response = '{ "ClaimAssets": [ { "Id": 59332466, "AssetName": "RE 2209270180  01000060931", "CreatedOn": "2022-09-27T17:38:33.893Z", "Description": "adjuster quote approval", "FileName": "174c9e6001624649b0a2c46efb8b30f9.msg", "OriginalFileTypeExtension": "msg", "ProjectId": 2123133 }, { "Id": 59332493, "AssetName": "Re 2209270180", "CreatedOn": "2022-09-27T17:38:52.323Z", "Description": "FM quote approval", "FileName": "5abaf75955bb447b837e1bddfa9f1d71.msg", "OriginalFileTypeExtension": "msg", "ProjectId": 2123133 }, { "Id": 59376538, "AssetName": "FW_ 2209270180 __ 01000060931", "CreatedOn": "2022-09-28T22:40:50.307Z", "Description": "", "FileName": "a9eba3729e6d4f228bb8109e355656fb.msg", "OriginalFileTypeExtension": "msg", "ProjectId": 2123133 }, { "Id": 59417940, "AssetName": "RE_ 2209270180 __ 01000060931", "CreatedOn": "2022-09-29T22:42:41.140Z", "Description": "", "FileName": "Structure 1.pdf", "OriginalFileTypeExtension": "msg", "ProjectId": 2123133 } ] }';
            }
            else if( endpoint.contains('claim-details') ) {
                response = '{ "claimId": 2033052, "ClaimNumber": "TESTPRNAPI12340", "CompanyId": 881, "policyHolderInformation": { "firstName": "JOHN", "lastName": "SMITH", "phoneNumber": "(321) 123-4568", "mobileNumber": "(321) 123-4567", "streetAddress": "445 BLOSSOM AVE", "city": "PORTLAND", "postalCode": "97080", "state": "OR" }, "adjusterInformation": { "firstName": "Preferred Repair", "lastName": "Network", "primaryPhoneNumber": "(800) 649-7552", "secondaryphoeNumber": "", "primaryEmail": "customercare@hancockclaims.com" }, "projectInformation": { "id": 2125783, "projectNumber": "2209290852", "addressLatitude": 45.484172, "addressLongitude": -122.384875, "adjusterAssignedOn": "2022-09-29T21:53:30.250Z", "adjusterId": 63027, "serviceType": 43, "status": "Call Queue" } }}';
            }
            else if( endpoint.contains('claims-inspection-date') ) {
                response = '{ "result": "success", "description": "Claim created with Claim Number test-Mo6", "data": { "Claim ID": 1775520, "Project Number": 2208250001, "InspectionScheduled": false } }';
            }
            else if( endpoint.contains('claim-details') ) {
                response = '{ "claimId": 2033052, "ClaimNumber": "TESTPRNAPI12340", "CompanyId": 881, "policyHolderInformation": { "firstName": "JOHN", "lastName": "SMITH", "phoneNumber": "(321) 123-4568", "mobileNumber": "(321) 123-4567", "streetAddress": "445 BLOSSOM AVE", "city": "PORTLAND", "postalCode": "97080", "state": "OR" }, "adjusterInformation": { "firstName": "Preferred Repair", "lastName": "Network", "primaryPhoneNumber": "(800) 649-7552", "secondaryphoeNumber": "", "primaryEmail": "customercare@hancockclaims.com" }, "projectInformation": { "id": 2125783, "projectNumber": "2209290852", "addressLatitude": 45.484172, "addressLongitude": -122.384875, "adjusterAssignedOn": "2022-09-29T21:53:30.250Z", "adjusterId": 63027, "serviceType": 43, "status": "Review" } }';
            }
            else
            {
                response = '[ { "ClaimId": 2033052, "ProjectNumber": "2209290852", "CompanyId": 881 } ]';
            }
            
            
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(response);
            res.setStatusCode(200);
            return res;
        }
    }
}