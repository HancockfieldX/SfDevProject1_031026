@isTest
public class DuplicateInvoiceControllerTest {
    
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
        cs.Claim_Number__c = 'qwe23456';
        cs.Claim__c = 'qwe23456';
        cs.AccountId = a.Id;
        cs.Policyholder_Owner_Name__c = 'test test';
        cs.Vendor_Invoice_Number__c = 'test';
        insert cs;
        
        
        Engineering__c eng = new Engineering__c();
        eng.Claim_Number__c = '12321';
        eng.City__c = 'Test City';
        eng.Vendor_Invoice_Number__c = 'test';
        insert eng;
        
        Engineering__c enggtest = [SELECT Id,Claim_number__c FROM Engineering__c WHERE Case__c=:cs.Id ];
        
        
        DuplicateInvoiceController.getCaseDuplicateRecord(cs.Id);
        DuplicateInvoiceController.setDuplicateTrue(enggtest.Id);
        DuplicateInvoiceController.setDuplicateTrue(cs.Id);
        
    }
    
}