@IsTest
public class MRNStatusBatchTest {

    @TestSetup
    public static void setupData(){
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
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.PRN_Claim_Status__c = 'Ready To Pay';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Subject_Line__c = 'New Claim';
        mrpRec.Program_Manager__c = 'Greg Nelsen';
        mrpRec.Zip_Code__c = '12345';
        mrpRec.PRN_Job_Completed__c = true;
        insert mrpRec;
        
        Managed_Repair_Network__c mrpRec2 = new Managed_Repair_Network__c();
        mrpRec2.Workflow_Status__c = 'New';
        mrpRec2.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec2.Claim_Number__c = 'CDP-00096900';
        mrpRec2.MFN__c = '043W712';
        mrpRec2.Claim__c = 'CDP-00096023';
        mrpRec2.Subject_Line__c = 'New Claim';
        mrpRec2.Program_Manager__c = 'Greg Nelsen';
        mrpRec2.Zip_Code__c = '12345';
        mrpRec2.PRN_Job_Completed__c = true;
        insert mrpRec2;
        
        invoices__c inv = new invoices__c();
        inv.Name = 'Inv 123';
        inv.Amount__c = 5000;
        inv.Invoice_Status__c = 'Paid';
        inv.Invoice_Date__c = date.today();
        inv.Last_Payment_Date__c = date.today() + 5;
        inv.Temp_Invoice_Name__c = '5123';
        inv.QB_Invoice_Id__c = '212';
        inv.Case__c = c.id;
        inv.Managed_Repair_Network__c = mrpRec.Id; 
        inv.Email_File_Id__c = objCntNote.Id;
        inv.PRN_Job_Completed__c = true;
        insert inv;
        
        invoices__c inv2 = new invoices__c();
        inv2.Name = 'Inv 1223';
        inv2.Amount__c = 50020;
        inv2.Invoice_Status__c = 'Unpaid';
        inv2.Invoice_Date__c = date.today();
        inv2.Last_Payment_Date__c = date.today() + 5;
        inv2.Temp_Invoice_Name__c = '51223';
        inv2.Managed_Repair_Network__c = mrpRec.Id;
        inv2.Case__c = c.id;
        inv2.QB_Invoice_Id__c = '212';
        insert inv2;
        
        invoices__c inv3 = new invoices__c();
        inv3.Name = 'Inv 1223';
        inv3.Amount__c = 50020;
        inv3.Invoice_Status__c = 'Unpaid';
        inv3.Invoice_Date__c = date.today();
        inv3.Last_Payment_Date__c = date.today() + 5;
        inv3.Temp_Invoice_Name__c = '51223';
        inv3.Managed_Repair_Network__c = mrpRec.Id;
        inv3.Case__c = c.id;
        inv3.QB_Invoice_Id__c = '212';
        insert inv3;
        
        invoices__c inv4 = new invoices__c();
        inv4.Name = 'Inv 1223';
        inv4.Amount__c = 50020;
        inv4.Invoice_Status__c = 'Paid';
        inv4.Invoice_Date__c = date.today();
        inv4.Last_Payment_Date__c = date.today() + 5;
        inv4.Temp_Invoice_Name__c = '51223';
        inv4.Managed_Repair_Network__c = mrpRec.Id;
        inv4.Case__c = c.id;
        inv4.QB_Invoice_Id__c = '212';
        insert inv4;
        
        
        qbo_bill__c bil = new qbo_bill__c();
        bil.name = 'bil 1234';
        bil.Total_Amount__c = 5000;
        bil.Invoice__c = inv.id;
        bil.case__c = c.id;
        bil.Last_Bill_Payment_Date__c = date.today();
        bil.Bill_Status__c = 'Unpaid';
        bil.Managed_Repair_Network__c = mrpRec.Id;
        insert bil;

        qbo_bill__c bil2 = new qbo_bill__c();
        bil2.name = 'bil 12234';
        bil2.Total_Amount__c = 50020;
        bil2.Invoice__c = inv2.id;
        bil2.case__c = c.id;
        bil2.Last_Bill_Payment_Date__c = date.today();
        bil2.Bill_Status__c = 'Unpaid';
        bil.Managed_Repair_Network__c = mrpRec.Id;
        insert bil2;
    }
    
    @IsTest
    public static void testBatch(){
        List<QBO_Bill__c> bill = [select invoice__r.Managed_Repair_Network__c,invoice__r.Managed_Repair_Network__r.PRN_Claim_Status__c
                            ,invoice__r.Managed_Repair_Network__r.Id,invoice__r.Managed_Repair_Network__r.PRN_Job_Completed__c
                            FROM QBO_Bill__c ];
        //system.debug('bill details'+ bill.invoice__r.Managed_Repair_Network__r.PRN_Job_Completed__c);
        //System.debug(bill.invoice__r.Managed_Repair_Network__r.PRN_Claim_Status__c);
        //System.debug(bill.invoice__r.Managed_Repair_Network__r.Id);
        //System.debug(bill.invoice__r.Managed_Repair_Network__r.PRN_Job_Completed__c);
        
        
        Test.startTest();
        MRNStatusBatch ba= new MRNStatusBatch();
        Id jobid= Database.executeBatch(ba,5);
        Test.stopTest();
    }
}