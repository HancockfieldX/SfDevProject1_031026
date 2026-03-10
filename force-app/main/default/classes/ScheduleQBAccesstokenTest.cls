@isTest
public class ScheduleQBAccesstokenTest {

    @isTest
    public static void m1()
    {
        Test.startTest();
       // System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        //Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        Test.setMock(HttpCalloutMock.class, new MockQbConnection());     
        //Test.setMock(HttpCalloutMock.class, new MockQbConnectionError());
        
        Quickbooks_Connect__c  quickbook = new Quickbooks_Connect__c();
        quickbook.Name = 'QuickBooks Setting Info';
        quickbook.Access_Token__c = '';
        quickbook.Refresh_Token__c = '';
        quickbook.AT_Expire_Time__c = 8700200;
        insert quickbook;
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleQBAccesstoken',  CRON_EXP, new ScheduleQBAccesstoken());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}