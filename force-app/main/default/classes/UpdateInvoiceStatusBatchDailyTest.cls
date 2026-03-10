@isTest
public class UpdateInvoiceStatusBatchDailyTest {
    @isTest
    static void testFetchStatus_Success() {
        Quickbooks_Connect__c connection = new Quickbooks_Connect__c(Name='QuickBooks Setting Info',Access_token__c = 'mock_access_token');
        insert connection;
        
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        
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
        caseRec.Case_Origins__c = 'CDS API';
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
        caseRec.claim_job_type__c = 'General Contractor'; // 
        insert caseRec;
        
        Invoices__c invoice = new Invoices__c( QB_Invoice_Id__c = '14215', Amount__c = 100,Case__c=caseRec.Id);
        insert invoice;
        
        QBO_Bill__c bill = new QBO_Bill__c(QB_Bill_ID__c = '26943',Invoice__c=invoice.Id,Case__c=caseRec.Id);
        insert bill;
        
        Bill_Payment__c billPayment = new Bill_Payment__c(QBO_Bill__c = bill.Id,Bill_Payment_ID__c = '72362');
        insert billPayment;
        
        MockQbInvoice fakeInvoiceResp = new MockQbInvoice();
        MockQbBill fakeBillResp = new MockQbBill();
        MockQbBillPayment fakePaymentResp = new MockQbBillPayment();
        
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('invoice',fakeInvoiceResp);
        endpointTest.put('bill',fakeBillResp);
        endpointTest.put('billpayment',fakePaymentResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        Test.startTest();
        UpdateInvoiceStatusBatchDaily sch = New UpdateInvoiceStatusBatchDaily();
        System.Schedule('Test Job Schedule','0 30 5 * * ?',sch);
        Test.stopTest();
        
    }
}