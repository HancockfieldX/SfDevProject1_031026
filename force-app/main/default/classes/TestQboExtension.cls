@istest
public class TestQboExtension {
    @istest 
    static void testSendToQbo(){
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
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.Deductible_Amount__c = 12;
        caseObj.Invoice_Amount__c = '123';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Corrected_Estimate_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Insurance_Carrier_Already_Paid__c = 123;
        caseObj.Service_Date__c = Date.today();
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '100';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        insert invObj;
        
        qbo_bill__c billObj = new qbo_bill__c(
                qb_bill_id__c = '123',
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
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c];
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        qboExtension.updateInvoiceAmountInQbo(caseObj, '1311', invObj, connectSettingInfos);
       
        obj.sendToQbo(); 
        //qboExtension.getProduct('account', connectSettingInfos);
        Map<String, String> mapOfReq = new Map<String,String>();
        mapOfReq.put('productDescription','productDescription');
        mapOfReq.put('Amount','Amount');
        mapOfReq.put('Qty','Qty');
        mapOfReq.put('UnitPrice','UnitPrice');
        mapOfReq.put('ServiceDate','ServiceDate');
        mapOfReq.put('productName','productName');
        mapOfReq.put('productId','productId');
        mapOfReq.put('Surcharge','Surcharge');
        mapOfReq.put('CustomerID','CustomerID');
        mapOfReq.put('primaryEmail','primaryEmail');
        mapOfReq.put('ClaimNumber','ClaimNumber');
        mapOfReq.put('InsuredName','InsuredName');
        mapOfReq.put('AdjusterName','AdjusterName');
        Map<String, String> mapOfReq1 = new Map<String,String>();
        mapOfReq1.put('productDescription','productDescription');
        mapOfReq1.put('Amount','Amount');
        mapOfReq1.put('Qty','Qty');
        mapOfReq1.put('ServiceDate','ServiceDate');
        mapOfReq1.put('Amount','Amount');
        mapOfReq1.put('productName','productName');
        mapOfReq1.put('productId','productId');
        String str = qboExtension.getInvoiceBodyWithSurcharge(mapOfReq);
        str = qboExtension.getInvLine(mapOfReq1,'syncToken','syncToken');
        qboExtension.getSyncToken( '{"Invoice" : {"SyncToken":"SyncToken"}}');
        qboExtension.getInvoiceDocNumber( '{"Invoice" : {"DocNumber":"DocNumber"}}');
       
        str = qboExtension.getInvoiceId( '{"Invoice" : {"Id":"DocNumber"}}');
        qboExtension.processResponse('{"QueryResponse" : {"Account":[{ "Id" : "IdId", "Description" : "Description" }]}}', 'account');
        qboExtension.processResponse('{ "QueryResponse": { "Item": [{ "Id": "123", "name": "Electornics" }] }}', 'product');
        qboExtension.processResponse('{"Customer" : {"PrimaryEmailAddr": { "Address" : "Address@gmail.com" }}}', 'customer');
        qboExtension.processResponse('{"Invoice" : {"DeliveryInfo":{"DeliveryTime":"SyncToken"}}}', 'send');
        qboExtension.getInvoiceStatus(caseObj);
        qboExtension.updateSentToQboStatus(caseObj);
        qboExtension.updateInvoiceWithBillId(invObj.Id,billObj.Id);
        qboExtension.createInvoice(caseObj, 'qbInvoiceId', 'qbInvoiceDocNumber', 'qbEmailTime');
        Map<String, String> mapOfReq2 = new Map<String,String>();
        mapOfReq2.put('access_token','access_token');
        mapOfReq2.put('refresh_token','refresh_token');
        //qboExtension.saveToken(connectSettingInfos[0].Id,connectSettingInfos[0].Access_Token__c,connectSettingInfos[0].Refresh_token__c); 
        qboExtension.getInvoiceAmount(caseObj);
        qboExtension.compileInvoice('123');
        Map<String, String> mapOfReq3 = new Map<String,String>();
        mapOfReq3.put('productDescription','productDescription');
        mapOfReq3.put('Qty','4');
        mapOfReq3.put('UnitPrice','4');
        mapOfReq3.put('ServiceDate','4');
        mapOfReq3.put('productName','4productName');
        mapOfReq3.put('productId','productId');
        mapOfReq3.put('Amount','456');
        mapOfReq3.put('CustomerID','CustomerID');
        mapOfReq3.put('primaryEmail','primaryEmail@gmail.com');
        mapOfReq3.put('CustomerID','CustomerID');
        mapOfReq3.put('ClaimNumber','ClaimNumber');
        mapOfReq3.put('InsuredName','InsuredName');
        mapOfReq3.put('AdjusterName','AdjusterName');
        qboExtension.getInvoiceBody(mapOfReq3);
        qboExtension.getMemoDescription(caseObj);
        qboExtension.updateSupplementInvoice(invObj,1234);
        qboExtension.validateInvoiceAmount(1234);
        Map<String, String> mapOfReq4 = new Map<String,String>();
        mapOfReq4.put('productDescription','productDescription');
        mapOfReq4.put('Qty','4');
        //qboExtension.sendEmail('invoiceId', connectSettingInfos);
        
       //qboExtension.sendInvoiceToCustomer(caseObj, 'qbInvoiceId', connectSettingInfos);
        test.stopTest();
    }
     
    @istest
    static void testSendToQboError(){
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
        caseObj.Apply_Deductible__c = true;
        caseObj.Deductible_Amount__c = 1;
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.AccountId = acc.id;
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        insert conObj;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjectsError fakeObjectErrorResp = new MockQBObjectsError();
        MockQbConnection fakeTokenResp= new MockQbConnection();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
  		endpointTest.put('object',fakeObjectErrorResp);
        endpointTest.put('token',fakeTokenResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboAdjust(){
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim_Number__c = 'test';
        caseObj.Claim__c = '123';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '100';
        caseObj.Invoice_Amount__c = '100';
        //caseObj.Revised_Amount__c = 100;
        //caseObj.Adjust_Invoice__c = '100';
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Peer_Comp__c = true;
        caseObj.Peer_Comp_Amount__c = 500;
        caseObj.PRN_Program_Fee__c = 10;
        caseObj.AccountId = acc.id;
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboAdjustPaid(){
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '100';
        caseObj.Invoice_Amount__c = '100';
        //caseObj.Revised_Amount__c = 100;
        //caseObj.Adjust_Invoice__c = '100';
        caseObj.Service_Provider_Billing__c = acc.id;
        //caseObj.Old_Revised_Amount__c = 150;
        caseObj.AccountId = acc.id;
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboModifyCase(){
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = acc.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '100';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        insert invObj;
        
        qbo_bill__c billObj = new qbo_bill__c(
                qb_bill_id__c = '123',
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
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboModifyTypeCase(){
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = acc.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Service_Provider_Billing__c = acc.id;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '100';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        insert invObj;
        
        qbo_bill__c billObj = new qbo_bill__c(
                qb_bill_id__c = '123',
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
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboPRN(){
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
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Apply_Invoice_Fee__c = true;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.AccountId = acc.id;
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '100';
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
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboPeerComp(){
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
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Peer_Comp__c = true;
        caseObj.Peer_Comp_Reopened__c = true;
        caseObj.AccountId = acc.id;
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '100';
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
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    
    @istest
    static void testSendToQboPaid(){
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.PRN_Program_Fee__c = 5;
        //caseObj.Old_Revised_Amount__c = 100;
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'QB Invoice ';
        invObj.QB_Invoice_Id__c = '100';
        invObj.Invoice_Status__c = 'Paid';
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
        qboExtension obj = new qboExtension(sc);
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    /**
    @istest
    static void testSendToQboEmptyProd(){
        Case caseObj = new Case();
        caseObj.Claim_Number__c = 'test';
        caseObj.Claim__c = '123';
        insert caseObj;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        qboExtension obj = new qboExtension(sc);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
    */
    
    @istest
    static void testSendToQboNoNumericAmt(){
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.Estimate_Amount__c = 'test';
        insert caseObj;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(caseObj);
        qboExtension obj = new qboExtension(sc);
        
        PageReference pageRef = Page.sendToQBO;
        Test.setCurrentPage(pageRef);
        test.startTest();
        obj.sendToQbo();  
        test.stopTest();
    }
}