@isTest
public class DuplicateCaseControllerTest {

     @isTest
    public static void m1()
    {
         addUtilityClass.addAccountTest();
             account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
        account a2 = new account();
        a2.name = 'Maison Insurance';
        insert a2;
        account a3 = new account();
        a3.name = 'Swyfft';
        insert a3;
        account a4 = new account();
        a4.name = 'Olympus Insurance';
        insert a4;
        
        contact con = new contact();
        con.lastname = 'dev';
        con.AccountId = a.id;
        insert con;
        
        Service_Provider_Questionnaire__c  service = new Service_Provider_Questionnaire__c();
        service.Name = 'test test';
        insert service;
        
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Symbility_Assignment_Id__c = '-2147483647';
        cs.Claim_Number__c = 'qwe23456';
        cs.Claim__c = 'qwe23456';
        cs.red_flag_automation_check__c = true;
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        cs.AccountId = a3.Id;
        cs.Service_Provider__c = service.id;
        cs.Policyholder_Owner_Name__c = 'test test';
        insert cs;
         Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Subject_Line__c = 'New Claim';
        insert mrpRec;
        
        Engineering__c eng = new Engineering__c();
        eng.Claim_Number__c = '12321';
        eng.City__c = 'Test City';
        insert eng;
    DuplicateCaseController.getCaseDuplicateRecord(cs.Id);
    DuplicateCaseController.setDuplicateTrue(cs.Id);
        DuplicateCaseController.getMRNDuplicateRecord(mrpRec.Id);
        DuplicateCaseController.getEnggDuplicateRecord(eng.Id);
    DuplicateCaseController.setDuplicateTrue(mrpRec.Id);
    DuplicateCaseController.setDuplicateTrue(eng.Id);
    
    }
     
}