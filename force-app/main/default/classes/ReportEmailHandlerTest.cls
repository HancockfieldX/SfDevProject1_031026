@isTest
public class ReportEmailHandlerTest {
    
    @isTest
    public static void m1()
    {
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        //Create Date header
        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='Date'; 
        hditem.value='Tue, 28 Apr 2009 14:08:37 -0700'; 
        email.headers[0]=hditem;
        
        email.subject = 'Report results (SFIC Invoke)';
        email.plainTextBody =    'test';
        Messaging.Inboundemail.BinaryAttachment  attach = new Messaging.Inboundemail.BinaryAttachment();
        attach.fileName  = 'Hurricane Report.xlsx';
        attach.body = Blob.valueOf('qwertyuio');
        email.binaryAttachments = new list<Messaging.Inboundemail.BinaryAttachment>{attach};
        ReportEmailHandler reportInboundEmail = new ReportEmailHandler();
        Messaging.InboundEmailResult result = reportInboundEmail.handleInboundEmail(email, env);  
    }
}