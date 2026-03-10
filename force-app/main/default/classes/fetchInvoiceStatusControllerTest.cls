@isTest
public class fetchInvoiceStatusControllerTest {
    public class MockHttpResponseGeneratorInvoice implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"QueryResponse":{"Invoice":[{"AllowIPNPayment":false,"AllowOnlinePayment":false,"AllowOnlineCreditCardPayment":false,"AllowOnlineACHPayment":true,"EInvoiceStatus":"Viewed","domain":"QBO","sparse":false,"Id":"266298","SyncToken":"4","MetaData":{"CreateTime":"2024-09-10T11:52:35-07:00","LastUpdatedTime":"2024-09-26T10:00:23-07:00"},"CustomField":[{"DefinitionId":"1","Name":"Insured Name","Type":"StringType","StringValue":"Patricia Julien"},{"DefinitionId":"2","Name":"Claim Number","Type":"StringType","StringValue":"1H9802485498-1225444"},{"DefinitionId":"3","Name":"PRN CASE NUM / ASSIGNMENT TYPE","Type":"StringType","StringValue":"00133497 / MRP-EMS"}],"DocNumber":"85952","TxnDate":"2024-09-10","DepartmentRef":{"value":"9","name":"Massachusetts"},"CurrencyRef":{"value":"USD","name":"United States Dollar"},"LinkedTxn":[],"Line":[{"Id":"1","LineNum":1,"Description":"EMS Water Mitigation","Amount":1133.03,"DetailType":"SalesItemLineDetail","SalesItemLineDetail":{"ServiceDate":"2024-09-10","ItemRef":{"value":"124","name":"MRP Program:EMS Water Mitigation"},"UnitPrice":1133.03,"Qty":1,"TaxCodeRef":{"value":"NON"}}},{"Amount":1133.03,"DetailType":"SubTotalLineDetail","SubTotalLineDetail":{}}],"CustomerRef":{"value":"2238","name":"Ryan Bartolotta"},"BillAddr":{"Id":"32879","Line1":"PO Box 902","City":"Lincroft","CountrySubDivisionCode":"NJ","PostalCode":"07738"},"ShipAddr":{"Id":"32879","Line1":"PO Box 902","City":"Lincroft","CountrySubDivisionCode":"NJ","PostalCode":"07738"},"DueDate":"2024-10-10","TotalAmt":1133.03,"ApplyTaxAfterDiscount":false,"PrintStatus":"NeedToPrint","EmailStatus":"EmailSent","BillEmail":{"Address":"automation@hancockclaims.com"},"Balance":1133.03,"DeliveryInfo":{"DeliveryType":"Email","DeliveryTime":"2024-09-10T11:52:36-07:00"}}],"startPosition":1,"maxResults":1,"totalCount":1},"time":"2024-09-26T11:20:59.241-07:00"}');
            res.setStatusCode(200);
            return res;
        }
    }
    public class MockHttpResponseGeneratorBill implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"QueryResponse":{"Bill":[{"DueDate":"2024-10-10","Balance":1065.05,"domain":"QBO","sparse":false,"Id":"266299","SyncToken":"3","MetaData":{"CreateTime":"2024-09-10T11:52:39-07:00","LastUpdatedTime":"2024-09-26T10:01:10-07:00"},"DocNumber":"85952-1H9802485498-1","TxnDate":"2024-09-10","DepartmentRef":{"value":"9","name":"Massachusetts"},"CurrencyRef":{"value":"USD","name":"United States Dollar"},"PrivateNote":"Claim Number : 1H9802485498-1225444   Estimate Amount: 1,133.03   Deductible Amount: $1000.00","Line":[{"Id":"1","LineNum":1,"Description":"Emergency Services","Amount":1133.03,"DetailType":"AccountBasedExpenseLineDetail","AccountBasedExpenseLineDetail":{"CustomerRef":{"value":"2238","name":"Plymouth Rock:Ryan Bartolotta"},"AccountRef":{"value":"51","name":"51000-Cost of Services:50200-Managed Repair Services:50210-Emergency Services"},"BillableStatus":"NotBillable","TaxCodeRef":{"value":"NON"}}},{"Id":"2","LineNum":2,"Amount":-67.98,"DetailType":"AccountBasedExpenseLineDetail","AccountBasedExpenseLineDetail":{"CustomerRef":{"value":"2238","name":"Plymouth Rock:Ryan Bartolotta"},"AccountRef":{"value":"114","name":"40200-Revenue from Managed Repair Program:40250-Fee Revenue (MRP)"},"BillableStatus":"NotBillable","TaxCodeRef":{"value":"NON"}}}],"VendorRef":{"value":"3095","name":"Paul Davis Restoration - Newton, MA"},"APAccountRef":{"value":"39","name":"20000-Accounts Payable"},"TotalAmt":1065.05}],"startPosition":1,"maxResults":1,"totalCount":1},"time":"2024-09-26T11:20:59.585-07:00"}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    @isTest
    static void testFetchStatus_Success() {
        Quickbooks_Connect__c connection = new Quickbooks_Connect__c(Name='QuickBooks Setting Info',Access_token__c = 'mock_access_token');
        insert connection;
        
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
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
        
        Invoices__c invoice = new Invoices__c( QB_Invoice_Id__c = '', Amount__c = 100,Case__c=caseRec.Id);
        insert invoice;
        
        QBO_Bill__c bill = new QBO_Bill__c(QB_Bill_ID__c = '12527',Invoice__c=invoice.Id,Case__c=caseRec.Id);
        insert bill;
        String result = fetchInvoiceStatusController.fetchstatus(invoice.Id);
        invoice.Invoice_Status__c = 'Paid';
        Update invoice;
        String result1 = fetchInvoiceStatusController.fetchstatus(invoice.Id);
        Test.stopTest();
        
    }
     @isTest
    static void testFetchStatus_Success1() {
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
        
        Invoices__c invoice = new Invoices__c(QB_Invoice_Id__c = '672378', Amount__c = 100,Case__c=caseRec.Id);
        insert invoice;
        
        QBO_Bill__c bill = new QBO_Bill__c(QB_Bill_ID__c = '12527',Invoice__c=invoice.Id,Case__c=caseRec.Id);
        insert bill;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGeneratorInvoice());
        
        test.startTest();
        try{
            String result = fetchInvoiceStatusController.fetchstatus(invoice.Id);
            
        } catch(Exception e){
            
        }
        Test.stopTest();
        
    }
    /*
    @isTest
    static void ApiInvoice() {
        Quickbooks_Connect__c connection = new Quickbooks_Connect__c(Name='QuickBooks Setting Info',Access_token__c = 'mock_access_token');
        insert connection;
        
        List<Quickbooks_Connect__c> QCList = New List<Quickbooks_Connect__c>();
        QCList.add(connection);
        
        Invoices__c InvObj = New Invoices__c();
        InvObj.QB_Invoice_Id__c = '14354';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGeneratorInvoice());
        Test.startTest();
        Invoices__c Inv = fetchInvoiceStatusController.getQboInfo('673809', 'Invoice', QCList, InvObj);
        Test.stopTest();
    }*/
    @isTest
    static void ApiBill() {
        Quickbooks_Connect__c connection = new Quickbooks_Connect__c(Name='QuickBooks Setting Info',Access_token__c = 'mock_access_token');
        insert connection;
        
        List<Quickbooks_Connect__c> QCList = New List<Quickbooks_Connect__c>();
        QCList.add(connection);
        
        QBO_Bill__c BillObj = New QBO_Bill__c();
        BillObj.QB_Bill_ID__c = '14354';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGeneratorBill());
        Test.startTest();
        QBO_Bill__c QBBill = fetchInvoiceStatusController.getQboBillInfo('673809', 'Bill', QCList, BillObj);
        Test.stopTest();
    }
    @isTest
    static void ApiBillPayment() {
        Quickbooks_Connect__c connection = new Quickbooks_Connect__c(Name='QuickBooks Setting Info',Access_token__c = 'mock_access_token');
        insert connection;
        
        List<Quickbooks_Connect__c> QCList = New List<Quickbooks_Connect__c>();
        QCList.add(connection);
        
        Test.setMock(HttpCalloutMock.class, new MockQbBillPayment());
        Test.startTest();
        String QBBill = fetchInvoiceStatusController.getQboBillPaymentInfo('673809', 'BillPayment', QCList);
        Test.stopTest();
    }
}