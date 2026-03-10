@isTest
public class billInvoiceTriggerHandlerTest {
    @isTest
    public static void testInvoiceCaseUpdate() {
        
        Account acc = new Account();
        acc.Name = 'Test';
        acc.Pause_Invoice_Emails__c = true;
        insert acc;
        
        case c = new case();
        c.claim__c = 'test';
        c.Service_Provider_Billing__c = acc.Id;
        c.claim_number__c = 'testEngineering';
        insert c;
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Test Content Note';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('This is Test Content Note');
        insert objCntNote;
        
        invoices__c inv = new invoices__c();
        inv.Name = 'Inv 123';
        inv.Amount__c = 5000;
        inv.Invoice_Status__c = 'unpaid';
        inv.Invoice_Date__c = date.today();
        inv.Last_Payment_Date__c = date.today() + 5;
        inv.Temp_Invoice_Name__c = '5123';
        inv.QB_Invoice_Id__c = '212';
        inv.Case__c = c.id;
        inv.Email_File_Id__c = objCntNote.Id;
        insert inv;
        inv.Amount__c = 5000;
        inv.Last_Payment_Date__c = date.today();
        inv.PRN_Job_Completed__c = true;
        update inv;
        inv.Invoice_Status__c = 'paid';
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
        
        
        
        
        
        qbo_bill__c bil = new qbo_bill__c();
        bil.name = 'bil 1234';
        bil.Total_Amount__c = 5000;
        bil.Invoice__c = inv.id;
        bil.case__c = c.id;
        bil.Last_Bill_Payment_Date__c = date.today();
        bil.Bill_Status__c = 'paid';
        insert bil;
        bil.Bill_Status__c = 'unpaid';
        update bil;
        qbo_bill__c bil2 = new qbo_bill__c();
        bil2.name = 'bil 12234';
        bil2.Total_Amount__c = 50020;
        bil2.Invoice__c = inv2.id;
        bil2.case__c = c.id;
        bil2.Last_Bill_Payment_Date__c = date.today();
        bil2.Bill_Status__c = 'paid';
        insert bil2;
        List<String> caseIds = New List<String>();
        caseIds.add(c.Id);
        Database.executeBatch( new RollupBatchHelper(caseIds), 20);
    }
    @isTest
    public static void testInvoiceDelete() {
        
        Account acc = new Account();
        acc.Name = 'Test';
        acc.Pause_Invoice_Emails__c = true;
        insert acc;
        
        case c = new case();
        c.claim__c = 'test';
        c.Service_Provider_Billing__c = acc.Id;
        c.claim_number__c = 'testEngineering';
        insert c;
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Test Content Note';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('This is Test Content Note');
        insert objCntNote;
        
        invoices__c inv = new invoices__c();
        inv.Name = 'Inv 123';
        inv.Amount__c = 5000;
        inv.Invoice_Status__c = 'unpaid';
        inv.Invoice_Date__c = date.today();
        inv.Last_Payment_Date__c = date.today() + 5;
        inv.Temp_Invoice_Name__c = '5123';
        inv.QB_Invoice_Id__c = '212';
        inv.Case__c = c.id;
        inv.Email_File_Id__c = objCntNote.Id;
        insert inv;
        inv.Amount__c = 5000;
        inv.Last_Payment_Date__c = date.today();
        inv.PRN_Job_Completed__c = true;
        update inv;
        inv.Invoice_Status__c = 'paid';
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
        
        
        
        
        
        qbo_bill__c bil = new qbo_bill__c();
        bil.name = 'bil 1234';
        bil.Total_Amount__c = 5000;
        bil.Invoice__c = inv.id;
        bil.case__c = c.id;
        bil.Last_Bill_Payment_Date__c = date.today();
        bil.Bill_Status__c = 'paid';
        insert bil;
        bil.Bill_Status__c = 'unpaid';
        update bil;
        qbo_bill__c bil2 = new qbo_bill__c();
        bil2.name = 'bil 12234';
        bil2.Total_Amount__c = 50020;
        bil2.Invoice__c = inv2.id;
        bil2.case__c = c.id;
        bil2.Last_Bill_Payment_Date__c = date.today();
        bil2.Bill_Status__c = 'paid';
        insert bil2;
        
        Test.StartTest();
        delete inv2;
        delete bil2;
        Test.StopTest();
    }
        
}