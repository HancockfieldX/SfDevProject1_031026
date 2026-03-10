@istest
public class CDSAdjusterScriptTest {

    @istest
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
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        cs.Case_Origins__c = 'CDS API';
        cs.Run_Texting_Scheduler__c=true;
        insert cs;
        
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new ScheduleCDSAdjusterScript());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
    
    
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            String body = '{"$id":"1","Claim_ID":86494,"AssignmentID":83,"Company":"CPIC","ClaimNum":"550100018408","Specialty":"Air Quality Testing","Comment":"test Air QT","AdjCode":"ABC","ExaminerName":"ABC","ExaminerEmail":"dsun@pmains.com","ExaminerPhone":"(850)521-0742"}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(200);
            return res;
        }
    }
}