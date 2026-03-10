@istest
public class TestQboBillHelper {
    
       @istest 
    static void testSendToQboModifyCase2(){
        Account acc = new Account(); 
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '56';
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
        caseObj.Corrected_Estimate_Amount__c = 13;
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Service_Provider_Billing__c =  acc.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
       // caseObj.Revised_Amount__c = 456;
        caseObj.State__c = 'FL';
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
        str = qboExtension.getMemoDescription(caseObj);
        str = qboExtension.getStateName('FL'); 
        
        //obj.sendToQbo(); 
        List<Decimal> listOfAmounts = new  List<Decimal>();
        listOfAmounts.add(1000);listOfAmounts.add(1000);
        // QboBillHelper.updateBillObject(billObj, listOfAmounts);
        //String Bill = QboBillHelper.getUpdateBody(billObj.Id, billObj.Bill_Number__c, 'vendorId', 'vendorId', 'vendorId' , listOfAmounts, new list<String>{'accountData'} );
        QboBillHelper.updateBillInQbo(invObj.Id, invObj.Name, connectSettingInfos, caseObj, listOfAmounts,  new list<String>{'accountData'});
        QboExtentionHelper.getModifyTypeAmt(caseObj); 
        QboExtentionHelper.updateInvAmt(invObj, 321, 'emailTime'); 
        QboExtentionHelper.getThirdTypeAmt(caseObj);
        QboExtentionHelper.getFifthTypeAmt(caseObj);
        test.stopTest();
    }
    
       
	@istest
    static void testSendToQboModifyCase1(){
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
        caseObj.Bill_Expense_Category__c = 'Test Vendor';
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Create_New_Supplement_Invoice__c = false;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Service_Provider_Billing__c =  acc.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Sent_to_QBO__c = true;
        caseObj.State__c = 'FL';
        insert caseObj;
        
       
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        PageReference pageRef = Page.sendToQBO;
        test.startTest();
       QboBillHelper.getAmount(caseObj, 1000);
        QboBillHelper.getSyncToken('{"Bill":{ "Id" : "wewrer" },"SyncToken":"SyncToken"}');
        test.stopTest();
    }
    
    @istest
    static void testSendToQboModifyCase(){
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = accV.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.Service_Provider_Billing__c =  acc.id;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.State__c = 'FL';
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
        List<Decimal> listOfAmounts = new  List<Decimal>();
        listOfAmounts.add(1000);listOfAmounts.add(1000);
        QboBillHelper.updateBillObject(billObj, listOfAmounts);
        String Bill = QboBillHelper.getUpdateBody(billObj.Id, billObj.Bill_Number__c, 'vendorId', 'vendorId', 'vendorId' , listOfAmounts, new list<String>{'accountData'},'tyvbj','tyun','rdtfyg' );
      	test.stopTest();
    }
    
    
    @istest
    static void testSendToQboPeerComp(){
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
        caseObj.Claim_Number__c = 'test';
        caseObj.Estimate_Amount__c = '12';
        caseObj.Corrected_Estimate_Amount__c = 13;
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Peer_Comp__c = true;
        caseObj.Peer_Comp_Reopened__c = true;
        caseObj.Peer_Comp_Amount__c = 1;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Service_Provider_Billing__c =  acc.id;
        caseObj.Sent_to_QBO__c = true;
        caseObj.Bill_Expense_Category__c = 'Test Vendor';
        caseObj.State__c = 'FL';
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
    static void testSendToQboPeerCompReOpen(){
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Peer_Comp__c = true;
        caseObj.Peer_Comp_Amount__c = 1;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Service_Provider_Billing__c =  acc.id;
        caseObj.Sent_to_QBO__c = true;
        caseObj.Bill_Expense_Category__c = 'Test Vendor';
        caseObj.State__c = 'FL';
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
    static void testSendToQboMissingVendor(){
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Peer_Comp__c = true;
        caseObj.Peer_Comp_Reopened__c = true;
        caseObj.Peer_Comp_Amount__c = 1;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Sent_to_QBO__c = true;
        caseObj.Bill_Expense_Category__c = 'Test Vendor';
        caseObj.State__c = 'FL';
        caseObj.Service_Provider_Billing__c =  acc.id;
        caseObj.Vendor_Pay_To__c = accV.id;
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
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.PRN_Program_Fee__c = 5;
        //caseObj.Old_Revised_Amount__c = 100;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Service_Provider_Billing__c =  acc.id;
        caseObj.Sent_to_QBO__c = true;
        caseObj.Bill_Expense_Category__c = 'Test Vendor';
        caseObj.State__c = 'FL';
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
        qboExtension.getSyncToken('{ "Invoice" : { "SyncToken" : "test" } }');
        test.stopTest();
        
        
        Decimal invAmount = 123; 
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        QboBillHelper.processBillInQBONonFuture(caseObj.Id, connectSettingInfos[0].id, invObj.Id, invObj.Name, QboExtentionHelper.getInvoiceType(caseObj), invAmount);
        
    }
}