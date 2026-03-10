@isTest
public class CaseComponentTest {
    
    @isTest
    public static void m1()
    {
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
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Symbility_Assignment_Id__c = '-2147483647';
        cs.Claim_Number__c = 'qwe23456';
        cs.red_flag_automation_check__c = true;
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        cs.AccountId = a3.Id;
        insert cs;
        CaseComponentController.getAccountName(cs.Id);
    }
}