@isTest
public class HancockEmailHandlerTest {
    
        
    static testMethod void noteAssignmentTest() { 
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996';
        service.Unverified_Zip_Codes_1__c = '34996'; 
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
        
        Account acc = new Account();
        acc.Name = 'qwerty';
        acc.Primary_Email_Address__c = 'test@gmail.com,test1@gmail.com';
		insert acc;
        
        Case caseObj = new Case();
        caseObj.AccountId = acc.id;
        caseObj.Claim__c = 'CHO-12345622';
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provider__c = service.Id;
        caseObj.RecordTypeId = mrnRecordTypeId;
        insert caseObj;
        
        Invoices__c invObj = new Invoices__c(); 
        invObj.name = 'Invoice 1647';
        invObj.QB_Invoice_Id__c = '100';
        invObj.Temp_Invoice_Name__c ='1647';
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
         
        email.subject = 'CHO-12345622 PRN Invoice needs your attention';
        email.plainTextBody =    'test';
        email.htmlBody = '<html> <body> test </body> </html>';
        Messaging.Inboundemail.BinaryAttachment  attach = new Messaging.Inboundemail.BinaryAttachment();
        attach.fileName  = 'Hurricane Report.pdf'; 
        attach.body = Blob.valueOf('qwertyuio');
        email.binaryAttachments = new list<Messaging.Inboundemail.BinaryAttachment>{attach};
        HancockEmailHandler listener = new HancockEmailHandler();
        Messaging.InboundEmailResult result = listener.handleInboundEmail(email, env);                      
    }
    
    
}