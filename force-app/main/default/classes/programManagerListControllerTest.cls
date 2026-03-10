@IsTest
public class programManagerListControllerTest {

    @TestSetup
    public static void testSetup(){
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
        mrpRec.Program_Manager__c = 'April Cheek';
        mrpRec.Zip_Code__c = '12345';
        mrpRec.PRN_Job_Completed__c = true;
        insert mrpRec;
       
        Engineering__c engineeringRec = new Engineering__c();
        engineeringRec.Status__c = 'New';
        engineeringRec.PRN_Claim_Status__c = 'New';
        engineeringRec.Claim_Number__c = 'CDP-00096928';
        engineeringRec.Claim__c = 'CDP-00096928';
        engineeringRec.Program_Manager__c = 'April Cheek';
        engineeringRec.Zip_Code__c = '12345';
        engineeringRec.Case__c =c.Id;
        insert engineeringRec;
        
        engineeringRec = new Engineering__c();
        engineeringRec.Status__c = 'New';
        engineeringRec.PRN_Claim_Status__c = 'Job Start Pending';
        engineeringRec.Claim_Number__c = 'CDP-00096928';
        engineeringRec.Claim__c = 'CDP-00096928';
        engineeringRec.Program_Manager__c = 'Abraham Buckner';
        engineeringRec.Zip_Code__c = '12345';
        engineeringRec.Case__c =c.Id;
        insert engineeringRec;
    }
    
    @IsTest
    public static void testGetProgramManagerData(){
        programManagerListController.getProgramManagerData();
    }
    
    @IsTest
    public static void testsetProgramManagerData(){
        Managed_Repair_Network__c  record= [SELECT Id,Program_Manager__c FROM Managed_Repair_Network__c];
        programManagerListController.setProgramManager(record.Id,record.Program_Manager__c);
    }
    
}