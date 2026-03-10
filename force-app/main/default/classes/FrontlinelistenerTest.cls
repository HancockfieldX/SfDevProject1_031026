@isTest
public class FrontlinelistenerTest {
    
    @isTest
    public static void m1()
    {
        Account acc = new Account();
        acc.Name = 'qwerty';
        acc.Primary_Email_Address__c = 'test@gmail.com,test1@gmail.com';
        acc.Pause_Invoice_Emails__c = false;
		insert acc;
        
         Account acc1 = new Account();
        acc1.Name = 'Frontline Insurance';
		insert acc1;
        
        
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
        
        email.subject = 'Engineering Service- Webform Information Needed';
        email.plainTextBody =    'You have a new Frontline service request: [603] Electrical - PRN 22 for new Claim 01000000122.\n Please login to the Vendor Portal<https://vendor.frontlineinsurance.com> to access this service request.\n Additional Instructions for the assignment include: Please Outline questions you would like answered during the inspection\n Claim Number - 01000000122\n Claim Reported Date - Sun Dec 25 07:39:51 EST 2022\n Date of Loss - Tue Apr 26 00:01:00 EDT 2022\n Type of Loss - All Other Losses\n Services Requested - Inspection/Investigation - Electrical\n Please outline questions you would like answered during the inspection - Please Outline questions you would like answered during the inspection\n Description of Loss/Areas Impacted - Please Outline questions you would like answered during the inspection \n Supporting Service - Plumbing\n Adjuster Full Name - Greg Rosado\n Insurance Carrier - Frontline Insurance\n Adjuster Email - grosado@flhi.com<mailto:grosado@flhi.com>\n Adjuster Phone Number -\n Requestor Detail - Adjuster\n Is there Pre-Approved Budget? -\n Output Desired - After inspection verbal phone call\n Urgent? - Yes\nPolicyholder Name - JMS james\n Point of Contact\'s Name - JMS james\n Policyholder/POC Phone Number - 787-585-9595\n Policyholder/POC EMail - test@test.com<mailto:test@test.com>\n Policyholder/POC Secondary Phone Number -\n Address - 11154 SPINNING WHEEL DR\n City - APOPKA\n State - Florida\n Zip - 32712-5746\n If Represented, By Which Party - Santiago\n Representatives Name - Santiago\n Representative Email - hdsd@ga.com<mailto:hdsd@ga.com>\n Representative Phone Number - 767-555-5566';
       
        Frontlinelistener listener = new Frontlinelistener();
        Messaging.InboundEmailResult result = listener.handleInboundEmail(email, env); 
    }
}