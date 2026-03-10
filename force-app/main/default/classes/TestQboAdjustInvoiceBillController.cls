@istest
public class TestQboAdjustInvoiceBillController {
    @istest static void adjustInvoiceTest() {
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test'; 
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.Service_Provider_Billing__c= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Insurrance_Carried_Already_Paid__c=1;
        caseObj.AccountId = acc.id;
        //caseObj.Adjust_Invoice__c = '123';
        //caseObj.Adjust_Invoice_amount__c = 10;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '123';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id; 
        invObj.account__c = caseObj.accountid;
        insert invObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        QboAdjustInvoiceController obj = new QboAdjustInvoiceController(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        //obj.adjustInvoice();  
        test.stopTest();
    }
    
     @istest static void adjustBillTest() {
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
         caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.Service_Provider_Billing__c= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Insurrance_Carried_Already_Paid__c=1;
        caseObj.AccountId = acc.id;
        //caseObj.Adjust_Bill__c = '1234';
        //caseObj.Adjust_Bill_amount__c = 10;
        caseObj.vendor_pay_to__c = acc.id;
        caseObj.PRN_Program_Fee__c = 10;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '123';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        insert invObj;
         
        qbo_bill__c billObj = new qbo_bill__c(
             qb_bill_id__c = '1234',
             Name = 'Bill 123',
             Bill_Status__c = 'UnPaid',
             invoice__c = invObj.id,
             Case__c = caseObj.Id,
             Total_Amount__c = 100,
             Bill_Total__c = 80,
             Fee__c = 20,
             Type__c = 'Regular'
         );
         insert billObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        QboAdjustBillController obj = new QboAdjustBillController(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        //obj.adjustBill();  
        test.stopTest();
    }
}