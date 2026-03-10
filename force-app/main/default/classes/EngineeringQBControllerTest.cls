@isTest
public class EngineeringQBControllerTest {

    @testSetup
    public static void createData()
    {
        Account acc = new Account(); 
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        acc.qb_vendor_id__c = '56';
        insert acc; 
        
        Account accV = new Account();
        accV.name='Test Vendor';
        accV.qb_vendor_id__c = '56';
        insert accV;
        
         Engineering_Firms__c engfirm = new Engineering_Firms__c();
        engfirm.name = 'engfirm';
        engfirm.Engineering_Specialty_Fee__c = 10;
        insert engfirm;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.Service_Provider_Billing__c =  acc.id;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        //caseObj.Revised_Amount__c = 456;
        caseObj.State__c = 'FL';
        caseObj.Engineering_Specialty_Fee__c = 10;
        caseObj.Bill_Expense_Category__c = 'Mo Test2';
        caseObj.Selected_Engineering_Firm__c = engfirm.id;
        insert caseObj;
        
         List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
    }
    
    @isTest
    public static void m1()
    {
        
       Case caseObj = [SELECT Id, CaseNumber, Engineering_Quickbook_Product_Details__c, Engineering_Quickbook_last_Sent_Data__c,Engineering_Specialty_Fee__c FROM Case];
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        EngineeringQBController.getInvoiceDetails(caseObj.Id);
        String productJSON = '[{"service":"Electronics","Quantity":"2","Rate":"150","amount":300,"Id":0},{"service":"Electronics","Quantity":"1","Rate":"500","amount":500,"Id":1},{"service":"Electronics","Quantity":"2","Rate":"400","amount":800,"Id":2},{"service":"Electronics","Quantity":"1","Rate":"120","amount":120,"Id":3},{"service":"Electronics","Quantity":"2","Rate":"200","amount":400,"Id":4},{"service":"Electronics","Quantity":"1","Rate":"220","amount":220,"Id":5},{"service":"Electronics","Quantity":"6","Rate":"160","amount":960,"Id":6},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":7},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":8},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":9},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":10},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":11},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":12},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":13},{"service":"Electronics","Quantity":"1","Rate":"100","amount":100,"Id":14}]';
    	
        Test.startTest();
        EngineeringQBController.validateCase(caseObj.Id, productJSON, true);
        EngineeringQBController.sendInvoicetoQB(caseObj.Id, productJSON, true);
        EngineeringQBController.saveCase(caseObj.Id, productJSON, true);
        EngineeringQBController.getPicklistValues();
        Test.stopTest();
    
    
    
    }
}