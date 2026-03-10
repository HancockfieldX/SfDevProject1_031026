@istest
public class TestBillPaymentBatchScript {
    
    @istest
    public static void testBillPaymentScript() {
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c';
        conList.add(conObj);
        insert conList;
        
        Account acc = new Account();
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        insert acc;
        
        Case caseObj = new Case();
        caseObj.subject = 'CHO-00104996';
        caseObj.Claim__c = '123';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.accountId= acc.id;
        caseObj.Depreciation__c = 1;
        caseObj.Supplement__c = true;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Invoice_Number_MFN__c = '20638';
        caseObj.Invoice_Execute_Batch__c = true;
        caseObj.Service_Provider_Billing__c = acc.id;
        caseObj.Claim_Number__c = '123';   
        insert caseObj;
        
        Invoices__c invoice = new Invoices__c();
        invoice.Name = 'Invoice Test';
        invoice.Account__c = acc.id;
        invoice.Case__c = caseObj.id;
        
        QBO_Bill__c bill = new QBO_Bill__c();
        bill.QB_Bill_ID__c = '888';
        bill.Case__c = caseObj.id;
        bill.Invoice__c = invoice.id;
        bill.run_script__c = True;
        insert bill;
        
        BillBatchMock fakeBillResp = new BillBatchMock();
        MockQbBillPayment fakeBillPaymentResp = new MockQbBillPayment();
        
        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('bill',fakeBillResp);
        endpointTest.put('billpayment',fakeBillPaymentResp);
 
        HttpCalloutMock multiCalloutMock = new MultiMockRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        
        BillPaymentBatchScript bpbs = new BillPaymentBatchScript();
        Database.executeBatch(bpbs);
    }
    
}