@isTest
public class QBOBillCreationBatchTest {

    @isTest
    static void testQBOBillCreationBatch(){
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
        invObj.CreatedDate = System.Now().addHours(-2);
        insert invObj;
        
        List<Quickbooks_Connect__c> conList = new List<Quickbooks_Connect__c>();        
        Quickbooks_Connect__c conObj = new Quickbooks_Connect__c();
        conObj.Name='QuickBooks Setting Info';
        conObj.access_token__c = 'test_access_token__c';
        conObj.refresh_token__c = 'test_refresh_token__c'; 
        conList.add(conObj);
        insert conList;
        
        Decimal invAmount = 123; 
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        QboBillHelper.processBillInQBONonFuture(caseObj.Id, connectSettingInfos[0].id, invObj.Id, invObj.Name, QboExtentionHelper.getInvoiceType(caseObj), invAmount);
        
        QBOBillCreationBatch b = new QBOBillCreationBatch();
        Database.executeBatch(b);
    }
}