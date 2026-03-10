@isTest
public class MRNQboHandlerTest {
    
    @isTest
    public static void testMRNQbo() 
    {
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c'; 
        conList.add(conObj);
        insert conList;
        
        
    	Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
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
        caseObj.RecordTypeId = mrnRecordTypeId;
        caseObj.Bill_Expense_Category__c = '51000-Cost of Services';
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Peer_Comp__c = true;
        caseObj.service_date__c = Date.today();
        caseObj.Peer_Comp_Amount__c = 500;
        caseObj.PRN_Program_Fee__c = 10;
        caseObj.AccountId = acc.id;
        caseObj.State__c = 'FL';
        caseObj.Vendor_Pay_To__c = acc.id;
        insert caseObj;
        
        MockQBObjects fakeObjectResp = new MockQBObjects();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('object',fakeObjectResp);
        HttpCalloutMock multiCalloutMock = new MultiMockRequestObjects(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        test.startTest();
        
        caseObj.Sent_to_QBO__c = true;
        caseObj.Service_Provider_Billing__c = acc.Id;
        caseObj.Send_Invoice_Bill_to_Quickbooks__c = true;
        caseObj.Corrected_Estimate_Amount__c = 101;
        update caseObj;
        test.stopTest();
       
        
    }
}