@isTest
public class ScheduleCasesVendorsTest {

     @istest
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
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Symbility_Assignment_Id__c = '-2147483647';
        cs.Claim__c = 'qwe23456';
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        cs.Vendor_Assignment_File_Issue_Refresh__c=true;
        cs.RecordTypeId = mrnRecordTypeId;
        insert cs;
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('Schedule Update Case Vendors',  CRON_EXP, new ScheduleCasesVendors());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        
    }
}