@isTest
public class InvoiceNumBatchTest {

    @isTest
    public static void m1()
    {
       case c = new case();
        c.claim__c = 'test';
        c.claim_number__c = 'testEngineering';
        insert c;
        
                
        invoices__c inv = new invoices__c();
        inv.Name = 'Inv 123';
        inv.Amount__c = 5000;
        inv.Invoice_Status__c = 'unpaid';
        inv.Invoice_Date__c = date.today();
        inv.Last_Payment_Date__c = date.today() + 5;
        inv.Temp_Invoice_Name__c = '5123';
        inv.QB_Invoice_Id__c = '212';
        inv.Case__c = c.id;
        insert inv;
        inv.Invoice_Status__c = 'paid';
        inv.Amount__c = 5000;
        inv.Last_Payment_Date__c = date.today();
        update inv;
        invoices__c inv2 = new invoices__c();
        inv2.Name = 'Inv 1223';
        inv2.Amount__c = 50020;
        inv2.Invoice_Status__c = 'unpaid';
        inv2.Invoice_Date__c = date.today();
        inv2.Last_Payment_Date__c = date.today() + 5;
        inv2.Temp_Invoice_Name__c = '51223';
        inv2.Case__c = c.id;
        inv2.QB_Invoice_Id__c = '212';
        insert inv2;
        
        list<String> caseIds = new list<String>();
        caseIds.add( c.Id );
        
        InvoiceNumBatch tObj = new InvoiceNumBatch(caseIds);
        
        Database.executeBatch(tObj);
    }
}