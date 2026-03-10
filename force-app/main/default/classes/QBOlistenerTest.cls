@isTest
public class QBOlistenerTest {

    @isTest
    public static void m1()
    {
        Account acc = new Account();
        acc.Name = 'qwerty';
        acc.Primary_Email_Address__c = 'test@gmail.com,test1@gmail.com';
        acc.Pause_Invoice_Emails__c = false;
		insert acc;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.Deductible_Amount__c = 12;
        caseObj.Invoice_Amount__c = '123';
        caseObj.Depreciation__c = 1;
        caseObj.Supplement__c = true;
        //caseObj.Old_Revised_Amount__c = 300;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Insurance_Carrier_Already_Paid__c = 123;
        caseObj.Service_Date__c = Date.today();
        caseObj.Service_Provider_Billing__c = acc.Id;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'Invoice 123';
        invObj.QB_Invoice_Id__c = '100';
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.accountid;
        insert invObj;
        
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        //Create Date header
        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='Date'; 
        hditem.value='Tue, 28 Apr 2009 14:08:37 -0700'; 
        email.headers[0]=hditem;
        
        email.subject = 'Report results (Hurricane Ida Report - ACR Commercial) 123';
        email.plainTextBody =    'test';
        Messaging.Inboundemail.BinaryAttachment  attach = new Messaging.Inboundemail.BinaryAttachment();
        attach.fileName  = 'Hurricane Report.xlsx'; 
        attach.body = Blob.valueOf('qwertyuio');
        email.binaryAttachments = new list<Messaging.Inboundemail.BinaryAttachment>{attach};
        QBOlistener listener = new QBOlistener();
        Messaging.InboundEmailResult result = listener.handleInboundEmail(email, env);  
    }
}