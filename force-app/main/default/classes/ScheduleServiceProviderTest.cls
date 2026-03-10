@istest
public class ScheduleServiceProviderTest {

     @istest
    public static void m1()
    {
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996';
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
         String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleServiceProviderUpdate',  CRON_EXP, new ScheduleServiceProviderUpdate());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
    }
}