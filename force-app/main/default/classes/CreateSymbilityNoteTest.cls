@isTest
public class CreateSymbilityNoteTest {

    @testSetup
    public static void setUp() {
        addUtilityClass.addAccountTest();
    	Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
          account Southern = new account();
        Southern.name = 'Southern Fidelity Insurance';
        insert Southern;
        System.debug('Southern'+Southern);
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.AccountId = Southern.Id;
        caseRec.Claim__c = '12345';
        caseRec.Case_Origins__c = 'Symbility API';
        caseRec.Symbility_Claim_Id__c = 'Symbility API';
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now();
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Planned_Inspection_Date__c = DateTime.now();
        caseRec.Underwriting_Company__c = 'Southern Fidelity Insurance Company';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.MFN__c = 'cdfcdg-89';
        insert caseRec;
        
        
        System.debug('caseRec'+caseRec);
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Case_Origins__c = 'Symbility API';
        mrpRec.Symbility_Claim_Id__c = 'Symbility API';
        mrpRec.case__c = caseRec.id;
        mrpRec.Accounts__c = Southern.Id;
        mrpRec.mfn__c = 'tfwygduhiwe-23';
        insert mrpRec;
        
    }
    
    @isTest
    public static void m1() {
        
        list<Case> cases = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        list<CreateSymbilityNote.ActionRequest> reqs = new list<CreateSymbilityNote.ActionRequest>();
        CreateSymbilityNote.ActionRequest req = new CreateSymbilityNote.ActionRequest();
        req.title = 'cds qwer';
        req.note = 'esdrtfyghuijok';
        req.recordId = cases[0].Id;
        reqs.add(req);
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Invoice';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('note');
        objCntNote.FirstPublishLocationId = cases[0].Id;  // ParentId
        objCntNote.Engineering_Portal_Case_Id__c =cases[0].Id;
        insert objCntNote;
        
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleSymbilityNotes',  CRON_EXP, new ScheduleSymbilityNotes());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();   
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            String response = '';
            if(req.getHeader('Content') == '1')
            {
                response = '{ "access_token": "CfDJ8KY8RKaifcBKtfToeM97XZLtLCUsBCgrYX0mToXnq8AnNVvBAy7HhbYphzyrK32+bOVrsBbsD7qwOmAjym6MVUA1w3vuc0qAVQQ1iIDIlU7EwveVbyXx5BTJwo2Q3U+bVrVWKDs/GTI+P2KbFpVTRyuOtJCAOAgj1Pw6vArFaOe/CzSp8DTM4S64ZWLBjQH1fYQOhwGTP3+jFrSnOpW8brNNYZQjIwJ+zp/dZ39LydORDgwpewSRm77hZjhbSJASeSctrO3Cfx3XKq4+h3hPYEg6Km5FiXCLic7DmIevEcjrMLkYF29SCynJ/5XWXHyy9A==", "expires_in": 3600, "token_type": "Bearer","Number": "123","AssignmentID": -21474836231, "ParentAssignmentID": -2147483647, "Name": "Textile Restoration", "FriendlyName": "Clothing or Electronic Restoration", "AssignmentTypeCode": "mrn","InsuredContact": { "Company": { "CompanyType": "InsuranceCompany", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Swyfft", "ContactFirstName": "John", "ContactLastName": "Langowski", "Phone": "(877) 799-3389 x0280", "MobilePhone": "", "Fax": "", "Email": "john.langowski@swyfft.com", "Address": { "Line1": "7411 Fullerton St.", "Line2": "Suite 201", "City": "Jacksonville", "State": "Florida", "Country": "UnitedStates", "ZipCode": "32256", "Latitude": 30.1888573, "Longitude": -81.5499766 }, "Users": null }, "User": { "LoginName": "preston.kuhn@swyfft.com", "Title": "", "FirstName": "Preston ", "LastName": "Kuhn", "Email": "preston.kuhn@swyfft.com", "UserGroup": "Standard", "Role": "Assignee", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Swyfft", "UserRole": "", "Phone": "(877) 799-3389 x0649", "AssigneeStatus": "AcceptingAssignments" }, "DisplayName": "Preston  Kuhn", "Phone": "(877) 799-3389 x0649", "Email": "preston.kuhn@swyfft.com" }, "LossAddress": { "Line1": "1707 B West Dennis Drive", "Line2": "", "City": "Mount Prospect", "State": "Illinois", "Country": "UnitedStates", "ZipCode": "60056", "Latitude": 42.030786, "Longitude": -87.962268 }, "Type": ["Residential"], "Status": "AssignmentReceived", "Notes": "", "AssignedBy": { "CompanyType": "InsuranceCompany", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Preferred Repair Network, LLC", "ContactFirstName": "John", "ContactLastName": "Langowski", "Phone": "(877) 799-3389 x0280", "MobilePhone": "", "Fax": "", "Email": "john.langowski@swyfft.com", "Address": { "Line1": "7411 Fullerton St.", "Line2": "Suite 201", "City": "Jacksonville", "State": "Florida", "Country": "UnitedStates", "ZipCode": "32256", "Latitude": 30.1888573, "Longitude": -81.5499766 } },';
                response = response + '",Assignee": { "CompanyType": "IntermediaryContractorNetwork", "HeadOfficeCompanyID": "981-320-277", "CompanyID": "981-320-277", "ExternalSystemCompanyCode": "", "CompanyName": "Preferred Repair Network, LLC", "ContactFirstName": "Don Crouch", "ContactLastName": "Care", "Phone": "(800) 649-7552", "MobilePhone": "", "Fax": "", "Email": "customercare@hancockclaims.com", "Address": { "Line1": "14502 N. Dale Mabry Hwy", "Line2": "#301", "City": "Tampa", "State": "Florida", "Country": "UnitedStates", "ZipCode": "33618", "Latitude": 28.0803334, "Longitude": -82.5078344 } }, "InternalAssignee": null, "AssignmentSentDate": "2021-04-26T16:41:00.563", "AssignmentReceivedDate": "2021-04-26T16:42:50.177", "InsuredContactedDate": 2021-04-26T16:41:00.563, "InsuredContactedUserDate": 2021-04-26T16:41:00.563, "InspectionScheduledDate": "2021-04-26T16:41:00.56", "InspectionScheduledUserDate": "2021-04-26T16:41:00.56", "InspectionAppointmentDate": null, "InspectionPerformedDate": "2021-04-26T16:41:00.56", "InspectionPerformedUserDate": "2021-04-26T16:41:00.56",';
                response = response + '"MitigationWorkStartedDate": 2021-04-26T16:41:00.563,"InsuredAddress": { "Line1": "7915 Crystal Moon Dr", "Line2": "", "City": "Houston", "State": "Texas", "Country": "UnitedStates", "ZipCode": "77040", "Latitude": 29.8941553, "Longitude": -95.5185712 }, "MitigationWorkStartedUserDate": null, "MitigationWorkCompletedDate": 2021-04-26T16:41:00.563, "MitigationWorkCompletedUserDate": 2021-04-26T16:41:00.563, "EstimateReadyForReviewDate": 2021-04-26T16:41:00.563, "EstimateCompletedDate": 2021-04-26T16:41:00.563, "EstimateApprovedDate": 2021-04-26T16:41:00.563, "JobScheduledDate": 2021-04-26T16:41:00.563, "JobScheduledUserDate": 2021-04-26T16:41:00.563, "JobNotSoldDate": 2021-04-26T16:41:00.563, "JobStartedDate": 2021-04-26T16:41:00.563, "JobStartedUserDate": 2021-04-26T16:41:00.563, "JobCompletedDate": "2021-04-26T16:41:00.56", "JobCompletedUserDate": "2021-04-26T16:41:00.56", "JobScheduledJobStartDate": "2021-04-26T16:41:00.56", "JobScheduledJobCompleteDate": "2021-04-26T16:41:00.56", "AssignmentCompletedDate": "2021-04-26T16:41:00.56", "AssignmentCancelledDate": "2021-04-26T16:41:00.56", "AssignmentReopenedDate": "2021-04-26T16:41:00.56", "CustomFields": [] }';
            }
            else if(req.getHeader('Content') == '2')
            {
                response = '{ "access_token": "CfDJ8KY8RKaifcBKtfToeM97XZLtLCUsBCgrYX0mToXnq8AnNVvBAy7HhbYphzyrK32+bOVrsBbsD7qwOmAjym6MVUA1w3vuc0qAVQQ1iIDIlU7EwveVbyXx5BTJwo2Q3U+bVrVWKDs/GTI+P2KbFpVTRyuOtJCAOAgj1Pw6vArFaOe/CzSp8DTM4S64ZWLBjQH1fYQOhwGTP3+jFrSnOpW8brNNYZQjIwJ+zp/dZ39LydORDgwpewSRm77hZjhbSJASeSctrO3Cfx3XKq4+h3hPYEg6Km5FiXCLic7DmIevEcjrMLkYF29SCynJ/5XWXHyy9A==", "expires_in": 3600, "token_type": "Bearer","Number": "1234","AssignmentID": -21474836232, "ParentAssignmentID": -2147483647, "Name": "Textile Restoration", "FriendlyName": "Clothing or Electronic Restoration", "AssignmentTypeCode": "engineer","InsuredContact": { "Company": { "CompanyType": "InsuranceCompany", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Swyfft", "ContactFirstName": "John", "ContactLastName": "Langowski", "Phone": "(877) 799-3389 x0280", "MobilePhone": "", "Fax": "", "Email": "john.langowski@swyfft.com", "Address": { "Line1": "7411 Fullerton St.", "Line2": "Suite 201", "City": "Jacksonville", "State": "Florida", "Country": "UnitedStates", "ZipCode": "32256", "Latitude": 30.1888573, "Longitude": -81.5499766 }, "Users": null }, "User": { "LoginName": "preston.kuhn@swyfft.com", "Title": "", "FirstName": "Preston ", "LastName": "Kuhn", "Email": "preston.kuhn@swyfft.com", "UserGroup": "Standard", "Role": "Assignee", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Swyfft", "UserRole": "", "Phone": "(877) 799-3389 x0649", "AssigneeStatus": "AcceptingAssignments" }, "DisplayName": "Preston  Kuhn", "Phone": "(877) 799-3389 x0649", "Email": "preston.kuhn@swyfft.com" }, "LossAddress": { "Line1": "1707 B West Dennis Drive", "Line2": "", "City": "Mount Prospect", "State": "Illinois", "Country": "UnitedStates", "ZipCode": "60056", "Latitude": 42.030786, "Longitude": -87.962268 }, "Type": ["Residential"], "Status": "AssignmentReceived", "Notes": "", "AssignedBy": { "CompanyType": "InsuranceCompany", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Preferred Repair Network, LLC", "ContactFirstName": "John", "ContactLastName": "Langowski", "Phone": "(877) 799-3389 x0280", "MobilePhone": "", "Fax": "", "Email": "john.langowski@swyfft.com", "Address": { "Line1": "7411 Fullerton St.", "Line2": "Suite 201", "City": "Jacksonville", "State": "Florida", "Country": "UnitedStates", "ZipCode": "32256", "Latitude": 30.1888573, "Longitude": -81.5499766 } },';
                response = response + '",Assignee": { "CompanyType": "IntermediaryContractorNetwork", "HeadOfficeCompanyID": "981-320-277", "CompanyID": "981-320-277", "ExternalSystemCompanyCode": "", "CompanyName": "Preferred Repair Network, LLC", "ContactFirstName": "Don Crouch", "ContactLastName": "Care", "Phone": "(800) 649-7552", "MobilePhone": "", "Fax": "", "Email": "customercare@hancockclaims.com", "Address": { "Line1": "14502 N. Dale Mabry Hwy", "Line2": "#301", "City": "Tampa", "State": "Florida", "Country": "UnitedStates", "ZipCode": "33618", "Latitude": 28.0803334, "Longitude": -82.5078344 } }, "InternalAssignee": "2021-04-26T16:41:00.56", "AssignmentSentDate": "2021-04-26T16:41:00.56", "AssignmentReceivedDate": "2021-04-26T16:42:50.177", "InsuredContactedDate": "2021-04-26T16:41:00.56", "InsuredContactedUserDate": "2021-04-26T16:41:00.56", "InspectionScheduledDate": "2021-04-26T16:41:00.56", "InspectionScheduledUserDate": "2021-04-26T16:41:00.56", "InspectionAppointmentDate": null, "InspectionPerformedDate": "2021-04-26T16:41:00.56", "InspectionPerformedUserDate": "2021-04-26T16:41:00.56",';
                response = response + '"MitigationWorkStartedDate": null,"InsuredAddress": { "Line1": "7915 Crystal Moon Dr", "Line2": "", "City": "Houston", "State": "Texas", "Country": "UnitedStates", "ZipCode": "77040", "Latitude": 29.8941553, "Longitude": -95.5185712 }, "MitigationWorkStartedUserDate": "2021-04-26T16:41:00.56", "MitigationWorkCompletedDate": "2021-04-26T16:41:00.56", "MitigationWorkCompletedUserDate": "2021-04-26T16:41:00.56", "EstimateReadyForReviewDate": "2021-04-26T16:41:00.56", "EstimateCompletedDate": "2021-04-26T16:41:00.56", "EstimateApprovedDate": "2021-04-26T16:41:00.56", "JobScheduledDate": "2021-04-26T16:41:00.56", "JobScheduledUserDate": null, "JobNotSoldDate": "2021-04-26T16:41:00.56", "JobStartedDate": "2021-04-26T16:41:00.56", "JobStartedUserDate": "2021-04-26T16:41:00.56", "JobCompletedDate": "2021-04-26T16:41:00.56", "JobCompletedUserDate": , "JobScheduledJobStartDate": "2021-04-26T16:41:00.56", "JobScheduledJobCompleteDate": "2021-04-26T16:41:00.56", "AssignmentCompletedDate": "2021-04-26T16:41:00.56", "AssignmentCancelledDate": "2021-04-26T16:41:00.56", "AssignmentReopenedDate": "2021-04-26T16:41:00.56", "CustomFields": [] }';
                
            }
            else 
            {
                response = '{ "access_token": "CfDJ8KY8RKaifcBKtfToeM97XZLtLCUsBCgrYX0mToXnq8AnNVvBAy7HhbYphzyrK32+bOVrsBbsD7qwOmAjym6MVUA1w3vuc0qAVQQ1iIDIlU7EwveVbyXx5BTJwo2Q3U+bVrVWKDs/GTI+P2KbFpVTRyuOtJCAOAgj1Pw6vArFaOe/CzSp8DTM4S64ZWLBjQH1fYQOhwGTP3+jFrSnOpW8brNNYZQjIwJ+zp/dZ39LydORDgwpewSRm77hZjhbSJASeSctrO3Cfx3XKq4+h3hPYEg6Km5FiXCLic7DmIevEcjrMLkYF29SCynJ/5XWXHyy9A==", "expires_in": 3600, "token_type": "Bearer","Number": "1234125","AssignmentID": -21474836233, "ParentAssignmentID": 0, "Name": "Textile Restoration", "FriendlyName": "Clothing or Electronic Restoration", "AssignmentTypeCode": "mrn","InsuredContact": { "Company": { "CompanyType": "InsuranceCompany", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Swyfft", "ContactFirstName": "John", "ContactLastName": "Langowski", "Phone": "(877) 799-3389 x0280", "MobilePhone": "", "Fax": "", "Email": "john.langowski@swyfft.com", "Address": { "Line1": "7411 Fullerton St.", "Line2": "Suite 201", "City": "Jacksonville", "State": "Florida", "Country": "UnitedStates", "ZipCode": "32256", "Latitude": 30.1888573, "Longitude": -81.5499766 }, "Users": null }, "User": { "LoginName": "preston.kuhn@swyfft.com", "Title": "", "FirstName": "Preston ", "LastName": "Kuhn", "Email": "preston.kuhn@swyfft.com", "UserGroup": "Standard", "Role": "Assignee", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Swyfft", "UserRole": "", "Phone": "(877) 799-3389 x0649", "AssigneeStatus": "AcceptingAssignments" }, "DisplayName": "Preston  Kuhn", "Phone": "(877) 799-3389 x0649", "Email": "preston.kuhn@swyfft.com" }, "LossAddress": { "Line1": "1707 B West Dennis Drive", "Line2": "", "City": "Mount Prospect", "State": "Illinois", "Country": "UnitedStates", "ZipCode": "60056", "Latitude": 42.030786, "Longitude": -87.962268 }, "Type": ["Residential"], "Status": "AssignmentReceived", "Notes": "", "AssignedBy": { "CompanyType": "InsuranceCompany", "HeadOfficeCompanyID": "185-027-921", "CompanyID": "185-027-921", "ExternalSystemCompanyCode": "", "CompanyName": "Preferred Repair Network, LLC", "ContactFirstName": "John", "ContactLastName": "Langowski", "Phone": "(877) 799-3389 x0280", "MobilePhone": "", "Fax": "", "Email": "john.langowski@swyfft.com", "Address": { "Line1": "7411 Fullerton St.", "Line2": "Suite 201", "City": "Jacksonville", "State": "Florida", "Country": "UnitedStates", "ZipCode": "32256", "Latitude": 30.1888573, "Longitude": -81.5499766 } },';
                response = response + '",Assignee": { "CompanyType": "IntermediaryContractorNetwork", "HeadOfficeCompanyID": "981-320-277", "CompanyID": "981-320-277", "ExternalSystemCompanyCode": "", "CompanyName": "Preferred Repair Network, LLC", "ContactFirstName": "Don Crouch", "ContactLastName": "Care", "Phone": "(800) 649-7552", "MobilePhone": "", "Fax": "", "Email": "customercare@hancockclaims.com", "Address": { "Line1": "14502 N. Dale Mabry Hwy", "Line2": "#301", "City": "Tampa", "State": "Florida", "Country": "UnitedStates", "ZipCode": "33618", "Latitude": 28.0803334, "Longitude": -82.5078344 } }, "InternalAssignee": null, "AssignmentSentDate": "2021-04-26T16:41:00.563", "AssignmentReceivedDate": "2021-04-26T16:42:50.177", "InsuredContactedDate": "2021-04-26T16:41:00.56", "InsuredContactedUserDate": "2021-04-26T16:41:00.56", "InspectionScheduledDate": "2021-04-26T16:41:00.56", "InspectionScheduledUserDate": "2021-04-26T16:41:00.56", "InspectionAppointmentDate":null, "InspectionPerformedDate": "2021-04-26T16:41:00.56", "InspectionPerformedUserDate": "2021-04-26T16:41:00.56",';
                response = response + '"MitigationWorkStartedDate": null,"InsuredAddress": { "Line1": "7915 Crystal Moon Dr", "Line2": "", "City": "Houston", "State": "Texas", "Country": "UnitedStates", "ZipCode": "77040", "Latitude": 29.8941553, "Longitude": -95.5185712 }, "MitigationWorkStartedUserDate": "2021-04-26T16:41:00.56", "MitigationWorkCompletedDate": "2021-04-26T16:41:00.56", "MitigationWorkCompletedUserDate": "2021-04-26T16:41:00.56", "EstimateReadyForReviewDate": "2021-04-26T16:41:00.56", "EstimateCompletedDate": "2021-04-26T16:41:00.56", "EstimateApprovedDate": "2021-04-26T16:41:00.56", "JobScheduledDate": "2021-04-26T16:41:00.56", "JobScheduledUserDate": "2021-04-26T16:41:00.56", "JobNotSoldDate": "2021-04-26T16:41:00.56", "JobStartedDate": "2021-04-26T16:41:00.56", "JobStartedUserDate": "2021-04-26T16:41:00.56", "JobCompletedDate": "2021-04-26T16:41:00.56", "JobCompletedUserDate": "2021-04-26T16:41:00.56", "JobScheduledJobStartDate": "2021-04-26T16:41:00.56", "JobScheduledJobCompleteDate": "2021-04-26T16:41:00.56", "AssignmentCompletedDate": "2021-04-26T16:41:00.56", "AssignmentCancelledDate":"2021-04-26T16:41:00.563", "AssignmentReopenedDate":"2021-04-26T16:41:00.563", "CustomFields": [] }';
                
            }
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(response);
            res.setStatusCode(201);
            return res;
        }
    }
    
    
}