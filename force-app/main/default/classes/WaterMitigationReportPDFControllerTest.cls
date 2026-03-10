@isTest
public class WaterMitigationReportPDFControllerTest {
    // @testSetup to create common test data
    @testSetup
    static void setupTestData() {
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        a.Account_Type__c= 'Carrier';
        insert a;
        
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996';
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
        
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        // Create a Case record
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.AccountId = a.Id;
        caseRec.MFN__c = '41564-56';
        caseRec.Claim__c = 'CC12345';
        caseRec.Subject = 'New Claim';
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
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.AccountId = a.Id;
        caseRec.claim_job_type__c = 'General Contractor'; // 
        insert caseRec;
        
        // Create a WaterMitigationAuditData__c record related to case
        WaterMitigationAuditData__c wa = new WaterMitigationAuditData__c(
            Name = 'WATest1',
            Case__c = caseRec.Id,
            Source_of_Intrusion__c = 'Plumbing',
            IICRC_Water_Category__c = 'Cat 1',
            IICRC_Water_Class__c = 'Class 2',
            Project_Address__c = '123 Test St',
            Claim_Job__c = 'Job123',
            Date_of_Loss__c = Date.today(),
            Date_of_Report__c = Date.today(),
            Client_Name__c = 'Client1',
            Visible_Contamination__c = 'Yes',
            Speciality__c = 'None',
            Containment__c = 'Yes',
            Psychrometric_Conditions__c = 'PC1',
            Structure_at_below_dry_standard__c = 'Yes',
            Conclusions__c = 'Yes',
            Further_recommendations__c = 'Recommend area wipe-down'
        );
        insert wa;
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-0009692822';
        mrpRec.MFN__c = '043I123';
        mrpRec.Claim__c = 'CDP-0009692822';
        mrpRec.Accounts__c = a.Id;
        insert mrpRec;
    }
    
    static testMethod void testGetVfPdfBase64_whenValidId() {
        WaterMitigationAuditData__c wa = [SELECT Id FROM WaterMitigationAuditData__c LIMIT 1];
        
        ApexPages.currentPage().getParameters().put('id',wa.Id);
        WaterMitigationReportPDFController objcontroller = new WaterMitigationReportPDFController();
        Test.startTest();
        String base64 = WaterMitigationReportPDFController.getVfPdfBase64(wa.Id);
        Test.stopTest();
    }
    
    static testMethod void testCreateWaterMitigationAuditData_insertNewRecord() {
        WaterMitigationAuditData__c newWa = new WaterMitigationAuditData__c(
            Name = 'WATest2',
            Case__c = [SELECT Id FROM Case LIMIT 1].Id
        );
        
        Test.startTest();
        String newId = WaterMitigationReportPDFController.createWaterMitigationAuditData(newWa);
        Test.stopTest();
    }
    
    static testMethod void testGetCaseRecord_withMRN() {
        Managed_Repair_Network__c mrn = [SELECT Id, Case__c FROM Managed_Repair_Network__c LIMIT 1];
        
        Test.startTest();
        WaterMitigationAuditData__c wa = WaterMitigationReportPDFController.getCaseRecord(mrn.Id);
        Test.stopTest();
    }
    
    static testMethod void testGetFilesAndGetFilesBase64_flow() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        ContentVersion cv = new ContentVersion(
            Title = 'TestReport',
            PathOnClient = 'TestReport.pdf',
            VersionData = Blob.valueOf('PDF-dummy-content'),
            IsMajorVersion = true
        );
        insert cv;
        ContentDocumentLink link = new ContentDocumentLink(
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId,
            LinkedEntityId = c.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert link;
        
        Test.startTest();
        List<ContentVersion> versions = WaterMitigationReportPDFController.getFiles(c.Id);
        
        List<Id> versionIds = new List<Id>();
        for (ContentVersion v : versions) {
            versionIds.add(v.Id);
        }
        
        List<String> base64List = WaterMitigationReportPDFController.getFilesBase64(versionIds);
        Test.stopTest();
    }
    
    static testMethod void testSaveReport_insertAndUpdateVersion() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        String fileName = 'MyReport';
        String base64Content = EncodingUtil.base64Encode(Blob.valueOf('DummyPDFcontent'));
        
        Test.startTest();
        WaterMitigationReportPDFController.saveReport(c.Id, base64Content, fileName);
        List<ContentDocumentLink> linksAfterInsert = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :c.Id];

        WaterMitigationReportPDFController.saveReport(c.Id, base64Content, fileName);
        Test.stopTest();
    }
}