@istest
public class TestQBWebService {
    @isTest
    static void testPayment(){
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.Sent_to_QBO__c = true;
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Vendor_Pay_To__c = acc.id;
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.PRN_Program_Fee__c = 10;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.QB_Invoice_Id__c = '234';
        invObj.Amount__c = 100;
        invObj.case__c = caseObj.id;
        invObj.Account__c = acc.id;
        insert invObj;
        
        Quickbooks_Connect__c obj = new Quickbooks_Connect__c();
        obj.Name='QuickBooks Setting Info';
        obj.access_token__c = 'test_access_token__c';
        obj.refresh_token__c = 'test_refresh_token__c';
        insert obj;
        
        String reqBody = '{'+
            '"eventNotifications": [{'+
            '"realmId": "123146096275644",'+
            '"dataChangeEvent": {'+
            '"entities": [{'+
            '"name": "Payment",'+
            '"id": "234",'+
            '"operation": "Create"'+
            '}]'+
            '}'+
            '}]'+
            '}';
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();  
        request.requestUri ='https://cs69.salesforce.com/services/apexrest/QBWebService';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(reqBody);
        RestContext.request = request;
        RestContext.response= res;
        //Test.setMock(HttpCalloutMock.class,  new MockQbObject());
        
        MockQbPayment fakePaymentResp = new MockQbPayment();
        MockQbInvoice fakeInvoiceResp = new MockQbInvoice();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('payment',fakePaymentResp);
        endpointTest.put('invoice',fakeInvoiceResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        test.startTest();
        QBWebService.doPost();
        test.stopTest();
    }
    
    @isTest
    static void testBillPayment(){
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.PRN_Program_Fee__c = 10;
        insert caseObj;
        
        QBO_Bill__c billObj = new QBO_Bill__c();
        billObj.QB_Bill_ID__c = '500';
        billObj.case__c = caseObj.id;
        insert billObj;
        
        Quickbooks_Connect__c obj = new Quickbooks_Connect__c();
        obj.Name='QuickBooks Setting Info';
        obj.access_token__c = 'test_access_token__c';
        obj.refresh_token__c = 'test_refresh_token__c';
        insert obj;
        
        String reqBody = '{'+
            '"eventNotifications": [{'+
            '"realmId": "123146096275644",'+
            '"dataChangeEvent": {'+
            '"entities": [{'+
            '"name": "BillPayment",'+
            '"id": "500",'+
            '"operation": "Create"'+
            '}]'+
            '}'+
            '}]'+
            '}';
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();  
        request.requestUri ='https://cs69.salesforce.com/services/apexrest/QBWebService';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(reqBody);
        RestContext.request = request;
        RestContext.response= res;
        
        MockQbBillPayment fakePaymentResp = new MockQbBillPayment();
        MockQbBill fakeInvoiceResp = new MockQbBill();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('billpayment',fakePaymentResp);
        endpointTest.put('bill',fakeInvoiceResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        test.startTest();
        QBWebService.doPost();
         QBPaymentBatch b = new QBPaymentBatch('236','billpayment');
        Database.executeBatch(b);
        
        test.stopTest();
    }
    
    @isTest
    static void testPaymentScenario(){
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim_Number__c = 'test';
        caseObj.Claim__c = '123';
        caseObj.PRN_Program_Fee__c = 10;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.QB_Invoice_Id__c = '123';
        invObj.Amount__c = 100;
        invObj.case__c = caseObj.id;
        invObj.Account__c = acc.id;
        insert invObj;
        
        Quickbooks_Connect__c obj = new Quickbooks_Connect__c();
        obj.Name='QuickBooks Setting Info';
        obj.access_token__c = 'test_access_token__c';
        obj.refresh_token__c = 'test_refresh_token__c';
        insert obj;
        String reqBody = '{'+
            '"eventNotifications": [{'+
            '"realmId": "123146096275644",'+
            '"dataChangeEvent": {'+
            '"entities": [{'+
            '"name": "Payment",'+
            '"id": "234",'+
            '"operation": "Create"'+
            '}]'+
            '}'+
            '}]'+
            '}';
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();  
        request.requestUri ='https://cs69.salesforce.com/services/apexrest/QBWebService';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(reqBody);
        RestContext.request = request;
        RestContext.response= res;
        //Test.setMock(HttpCalloutMock.class,  new MockQbObject());
        
        MockQbPaymentScenario2 fakePaymentResp = new MockQbPaymentScenario2();
        MockQbInvoiceScenrio2 fakeInvoiceResp = new MockQbInvoiceScenrio2();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('payment',fakePaymentResp);
        endpointTest.put('invoice',fakeInvoiceResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        test.startTest();
        QBWebService.doPost();
        
       
        
        
        test.stopTest();
    }
    
    @isTest
    static void testInvoice(){
        Quickbooks_Connect__c obj = new Quickbooks_Connect__c();
        obj.Name='QuickBooks Setting Info';
        obj.access_token__c = 'test_access_token__c';
        obj.refresh_token__c = 'test_refresh_token__c';
        insert obj;
        
        String reqBody = '{'+
            '"eventNotifications": [{'+
            '"realmId": "123146096275644",'+
            '"dataChangeEvent": {'+
            '"entities": [{'+
            '"name": "Invoice",'+
            '"id": "234",'+
            '"operation": "Void"'+
            '}]'+
            '}'+
            '}]'+
            '}';
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();  
        request.requestUri ='https://cs69.salesforce.com/services/apexrest/QBWebService';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(reqBody);
        RestContext.request = request;
        RestContext.response= res;
        //Test.setMock(HttpCalloutMock.class,  new MockQbObject());
        
        MockQbPayment fakePaymentResp = new MockQbPayment();
        MockQbInvoice fakeInvoiceResp = new MockQbInvoice();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('payment',fakePaymentResp);
        endpointTest.put('invoice',fakeInvoiceResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        test.startTest();
        QBWebService.doPost(); 
        QBPaymentBatch b1 = new QBPaymentBatch('123','payment');
        Database.executeBatch(b1);
        test.stopTest();
    }
    
    @isTest
    static void testInvoiceNullScenario(){
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.PRN_Program_Fee__c = 10;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.QB_Invoice_Id__c = '123';
        invObj.case__c = caseObj.id;
        invObj.Account__c = acc.id;
        insert invObj;
        
        Quickbooks_Connect__c obj = new Quickbooks_Connect__c();
        obj.Name='QuickBooks Setting Info';
        obj.access_token__c = 'test_access_token__c';
        obj.refresh_token__c = 'test_refresh_token__c';
        insert obj;
        
        String reqBody = '{'+
            '"eventNotifications": [{'+
            '"realmId": "123146096275644",'+
            '"dataChangeEvent": {'+
            '"entities": [{'+
            '"name": "Payment",'+
            '"id": "234",'+
            '"operation": "Create"'+
            '}]'+
            '}'+
            '}]'+
            '}';
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();  
        request.requestUri ='https://cs69.salesforce.com/services/apexrest/QBWebService';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(reqBody);
        RestContext.request = request;
        RestContext.response= res;
        //Change the mocks here
        MockQbInvoiceNullScenrio fakeInvoiceResp = new MockQbInvoiceNullScenrio();        
        MockQbPayment401 fakePaymentResp = new MockQbPayment401();
        MockQbConnection fakeTokenResp= new MockQbConnection();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('payment',fakePaymentResp);
        endpointTest.put('invoice',fakeInvoiceResp);
        endpointTest.put('token',fakeTokenResp);
        
        Test.setMock(HttpCalloutMock.class, new MockQbConnection());
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        test.startTest();
        QBWebService.doPost();
        
        test.stopTest();
    }
    @istest
    public static void finaltest()
    {
        Quickbooks_Connect__c obj = new Quickbooks_Connect__c();
        obj.Name='QuickBooks Setting Info';
        obj.access_token__c = 'test_access_token__c';
        obj.refresh_token__c = 'test_refresh_token__c';
        List<Quickbooks_Connect__c> tokenInfo = new List<Quickbooks_Connect__c>();
        tokenInfo.add(obj);
        MockQbInvoiceNullScenrio fakeInvoiceResp = new MockQbInvoiceNullScenrio();        
        MockQbPayment401 fakePaymentResp = new MockQbPayment401();
        MockQbConnection fakeTokenResp= new MockQbConnection();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('payment',fakePaymentResp);
        endpointTest.put('invoice',fakeInvoiceResp);
        endpointTest.put('token',fakeTokenResp);
        
        Test.setMock(HttpCalloutMock.class, new MockQbConnection());
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        QBWebService.getQBOdata('invId', 'invoice', tokenInfo);
        
        
        
    }
    
}