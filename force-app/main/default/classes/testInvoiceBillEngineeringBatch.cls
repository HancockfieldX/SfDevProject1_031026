@istest
public class testInvoiceBillEngineeringBatch {
    @istest
    public static void testInvoiceMethod() {
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        insert acc;
        
        Account accV = new Account();
        accV.name='Test Vendor';
        accV.qb_vendor_id__c = '56';
        insert accV;
        
        Case caseObj = new Case();
        caseObj.subject = 'CHO-00104996';
        caseObj.Claim__c = '123';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Supplement__c = true;
        caseObj.Vendor_Pay_To__c = accV.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Invoice_Number_MFN__c = '20638';
        caseObj.Invoice_Execute_Batch__c = true;
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Claim_Number__c = '123';
        
        insert caseObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        Test.setMock(HttpCalloutMock.class, new InvoiceBatchMock());
        
        InvoiceEngineeringBatchClass tObj = new InvoiceEngineeringBatchClass();
        Database.executeBatch(tObj);
    }
    
    /**
    @istest
    public static void testBillMethodWithCommas() {
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        insert acc;
        
        Account accV = new Account();
        accV.name='Test Vendor';
        accV.qb_vendor_id__c = '56';
        insert accV;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Supplement__c = true;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Invoice_Number_MFN__c = 'test, test2';
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Bill_Execute_batch__c = true;
        caseObj.Claim_Number__c = '123';
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice';
        invObj.QB_Invoice_Id__c = '123';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        invObj.temp_invoice_name__c = 'test';
        insert invObj;
        
        Invoices__c invObj2 = new Invoices__c();
        invObj2.name = 'QB Invoice';
        invObj2.QB_Invoice_Id__c = '123';
        invObj2.Invoice_Status__c = 'UnPaid';
        invObj2.case__c = caseObj.id;
        invObj2.account__c = caseObj.accountid;
        invObj2.temp_invoice_name__c = 'test2';
        insert invObj2;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        Test.setMock(HttpCalloutMock.class, new BillBatchMock());
        
        BillBatchClass tObj = new BillBatchClass();
        Database.executeBatch(tObj);
    }
**/
    
    @istest
    public static void testBillMethod() {
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        insert acc;
        
        Account accV = new Account();
        accV.name='Test Vendor';
        accV.qb_vendor_id__c = '56';
        insert accV;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Supplement__c = true;
        caseObj.Vendor_Pay_To__c = accV.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Invoice_Number_MFN__c = 'test';
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Bill_Execute_batch__c = true;
        caseObj.Claim_Number__c = '123';
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice';
        invObj.QB_Invoice_Id__c = '123';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        invObj.temp_invoice_name__c = 'test';
        insert invObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        Test.setMock(HttpCalloutMock.class, new BillBatchMock());
        
        BillEngineeringBatchClass tObj = new BillEngineeringBatchClass();
        Database.executeBatch(tObj);
    }
}