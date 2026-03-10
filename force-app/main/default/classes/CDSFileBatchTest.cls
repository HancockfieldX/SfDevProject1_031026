@isTest
public class CDSFileBatchTest {

    @isTest
    public static void testCDSInvoice()
    {
          addUtilityClass.addAccountTest();
        account m = new account();
        m.name = 'Southern Fidelity Insurance';
        insert m;
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'test';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'test 123';
        mrpRec.Subject_Line__c = 'New Claim';
        mrpRec.PRN_Claim_Status__c = 'Job Start Pending';
        mrpRec.Accounts__c = m.Id;
        insert mrpRec; 
        
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        
        
        
        
        
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'test';
        caseRec.AccountId = a.Id;
        caseRec.MFN__c = '41564-56';
        caseRec.Claim__c = 'test5';
        caseRec.Subject = 'New Claim';
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.PRN_Claim_Status__c = 'Job Start Pending';
        caseRec.claim_job_type__c = 'General Contractor'; 
        caseRec.Underwriting_Company__c = 'Southern Fidelity Insurance Company'; 
        insert caseRec;
        
        
        
        invoices__c inv = new invoices__c();
        inv.Name = 'Inv 123';
        inv.Amount__c = 5000;
        inv.Invoice_Status__c = 'unpaid';
        inv.Invoice_Date__c = date.today();
        inv.Last_Payment_Date__c = date.today() + 5;
        inv.Temp_Invoice_Name__c = '5123';
        inv.QB_Invoice_Id__c = '212';
        inv.Case__c = caseRec.id;
        insert inv;
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Invoice Note';
        objCntNote.PathOnClient = objCntNote.Title + '.pdf';
        objCntNote.VersionData = Blob.toPdf('This is Test Content Note');
        //objCntNote.FirstPublishLocationId = caseRec.Id;
        insert objCntNote;
        
        System.debug('filetye  :: '+ objCntNote.FileType);
        
        ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :objCntNote.Id];
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId = caseRec.Id; 
        contentlink.ContentDocumentId=testcontent.ContentDocumentId;
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        
        Database.executeBatch( new CDSFileBatch() );
    }
}