@isTest
private class InboundEmailCreateCaseHandlerTest {  
    static void setup(){
         Case c = new case();
        //Metadata      
    	c.Status = 'New';
		c.Origin = 'Email';     
    	//Parsed Data      
		c.claim_number__c = 'CHO12345';
        c.Does_this_request_require_expedited_serv__c = True;
		insert c;
    }
    
    static testMethod void createCase() {
       // Create a new email and envelope object.
       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
                 
       // Test with the subject that matches the unsubscribe statement.
       email.subject = 'Automated Test Create Case';
       env.fromAddress = 'fake@fake.com';
       email.plainTextBody = 
           'Claim Number: CHO12345'+ '\n' +
		   'Requestor Name: i:0#.w|aiiggreen' + '\n' +
		   'Manager Name: Paul Knowles'+ '\n' +
           'Manager Authorization: Approved' + '\n' +
           'Vendor Type: Engineer'+ '\n' +
           'Vendor Services Requested: Determine origin & cause of loss,Photos/Measurements,Roof access'+ '\n' +
           'Questions Needed Answered: Please do not assign Forte to any of my assignments.'+ '\n' +
		   'Output Desired: Long Form'+ '\n' +
           'Expedited  Service Needed: No'+ '\n' +
           'Pre-Approved Budget: 2500'+ '\n' +
           'Request Rationale: PRN Engineering Engagement'+ '\n' +
           'Representative Information (PA/Roofer/Etc): Roofer is Apex Roofing and Restoration (phone number n/a)'+ '\n' +
           'Claimant Name: VERONICA REED' + '\n' +
           'Loss Date: 2/25/2020'+ '\n' +
           'Claim Reported Date: 6/1/2020 12:00:00 AM'+ '\n' +
           'Cause of Loss: Hail'+ '\n' +
           'Claimant Contact Number: 850-934-7583'+ '\n' +
           'Claimant Email: mrappold21@gmail.com'+ '\n' +
           'Risk City: Dade City'+ '\n' +
           'Street Address: 2500 Abbie Elizabeth CT'+ '\n' +
           'Risk Zip: 33523'+ '\n' +
           'County: Sumter'+ '\n' +
           'Trenching Related: No'+ '\n' +
           'Additional Comments: Hail damage to roof'+ '\n' +
           'Risk in Territory?: No'+ '\n' +
           'Separate Out PA/Attorney/AOB: PA'+ '\n' +
           'Age of Home: 20'+ '\n' +
           'Roof Age: 20'+ '\n' +
           'Roof Type: 30-year architectural shingles'+ '\n' +
           'Plumbing Last Updated:'+ '\n' +
           'Reported after 90 Days: No'+ '\n' +
           'Applicable Endorsements: Provisions for Florida - DP 00 03 - Special Form'
           ;
       
       // Call the class and test it with the data in the testMethod.
       InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
       Messaging.InboundEmailResult result = createCaseByInboundEmail.handleInboundEmail(email, env);                          
    }
    
   static testMethod void testCreateAlternativeForm() {
       // Create a new email and envelope object.
       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
                 
       // Test with the subject that matches the unsubscribe statement.
       email.subject = 'Automated Test Create Case';
       env.fromAddress = 'fake@fake.com';
       email.plainTextBody = 
           'Claim Number: CHO12345'+ '\n' +
		   'Requestor Name: i:0#.w|aiiggreen' + '\n' +
		   'Manager Name: Mohamad Knowles'+ '\n' +
           'Manager Authorization: Approved' + '\n' +
           'Vendor Type: Engineer'+ '\n' +
           'Vendor Services Requested: Determine origin & cause of loss,Photos/Measurements,Roof access'+ '\n' +
           'Questions Needed Answered: Please do not assign Forte to any of my assignments.'+ '\n' +
		   'Output Desired: Long Form'+ '\n' +
           'Expedited  Service Needed: No'+ '\n' +
           'Pre-Approved Budget: 2500'+ '\n' +
           'Request Rationale: PRN Engineering Engagement'+ '\n' +
           'Representative Information (PA/Roofer/Etc): Roofer is Apex Roofing and Restoration (phone number n/a)'+ '\n' +
           'Claimant Name: VERONICA REED' + '\n' +
           'Loss Date: 2/25/2020'+ '\n' +
           'Claim Reported Date: 6/1/2020 12:00:00 AM'+ '\n' +
           'Cause of Loss: Hail'+ '\n' +
           'Claimant Contact Number: 850-934-7583'+ '\n' +
           'Claimant Email: mrappold21@gmail.com'+ '\n' +
           'Risk City: Dade City'+ '\n' +
           'Street Address: 2500 Abbie Elizabeth CT'+ '\n' +
           'Risk Zip: 33523'+ '\n' +
           'County: Sumter'+ '\n' +
           'Trenching Related: No'+ '\n' +
           'Additional Comments: Hail damage to roof'+ '\n' +
           'Risk in Territory?: No'+ '\n' +
           'Separate Out PA/Attorney/AOB: PA'+ '\n' +
           'Age of Home: 20'+ '\n' +
           'Roof Age: 20'+ '\n' +
           'Roof Type: 30-year architectural shingles'+ '\n' +
           'Plumbing Last Updated:'+ '\n' +
           'Reported after 90 Days: No'+ '\n' +
           'Applicable Endorsements: Provisions for Florida - DP 00 03 - Special Form'
           ;
       
       // Call the class and test it with the data in the testMethod.
       InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
       Messaging.InboundEmailResult result = createCaseByInboundEmail.handleInboundEmail(email, env);                          
    }
    
    static testMethod void updateCase() {
    	setup();
       // Create a new email and envelope object.
       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
         
       // Test with the subject that matches the unsubscribe statement.
       email.subject = 'Automated Test Create Case';
       env.fromAddress = 'fake@fake.com';
       email.plainTextBody = 
           'Claim Number: CHO12345'+ '\n' +
		   'Requestor Name: i:0#.w|aiiggreen' + '\n' +
		   'Manager Name: Mohamad Knowles'+ '\n' +
           'Manager Authorization: Approved' + '\n' +
           'Vendor Type: Engineer'+ '\n' +
           'Vendor Services Requested: Determine origin & cause of loss,Photos/Measurements,Roof access'+ '\n' +
           'Questions Needed Answered: Please do not assign Forte to any of my assignments.'+ '\n' +
		   'Output Desired: Long Form'+ '\n' +
           'Expedited  Service Needed: No'+ '\n' +
           'Pre-Approved Budget: 2500'+ '\n' +
           'Request Rationale: PRN Engineering Engagement'+ '\n' +
           'Representative Information (PA/Roofer/Etc): Roofer is Apex Roofing and Restoration (phone number n/a)'+ '\n' +
           'Claimant Name: VERONICA REED' + '\n' +
           'Loss Date: 2/25/2020'+ '\n' +
           'Claim Reported Date: 6/1/2020 12:00:00 AM'+ '\n' +
           'Cause of Loss: Hail'+ '\n' +
           'Claimant Contact Number: 850-934-7583'+ '\n' +
           'Claimant Email: mrappold21@gmail.com'+ '\n' +
           'Risk City: Dade City'+ '\n' +
           'Street Address: 2500 Abbie Elizabeth CT'+ '\n' +
           'Risk Zip: 33523'+ '\n' +
           'County: Sumter'+ '\n' +
           'Trenching Related: No'+ '\n' +
           'Additional Comments: Hail damage to roof'+ '\n' +
           'Risk in Territory?: No'+ '\n' +
           'Separate Out PA/Attorney/AOB: PA'+ '\n' +
           'Age of Home: 20'+ '\n' +
           'Roof Age: 20'+ '\n' +
           'Roof Type: 30-year architectural shingles'+ '\n' +
           'Plumbing Last Updated:'+ '\n' +
           'Reported after 90 Days: No'+ '\n' +
           'Applicable Endorsements: Provisions for Florida - DP 00 03 - Special Form'
           ;
       
       // Call the class and test it with the data in the testMethod.
       InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
       Messaging.InboundEmailResult result = createCaseByInboundEmail.handleInboundEmail(email, env);                          
    }
    static testMethod void claimNumberParse() {
    	setup();
       // Create a new email and envelope object.
       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
         
       // Test with the subject that matches the unsubscribe statement.
       email.subject = 'Automated Test Create Case';
       env.fromAddress = 'fake@fake.com';
       email.plainTextBody = 
           'Claim Number: CHO-00012345'+ '\n' +
		   'Requestor Name: i:0#.w|aiiggreen' + '\n' +
		   'Manager Name: Mohamad Knowles'+ '\n' +
           'Manager Authorization: Approved' + '\n' +
           'Vendor Type: Engineer'+ '\n' +
           'Vendor Services Requested: Determine origin & cause of loss,Photos/Measurements,Roof access'+ '\n' +
           'Questions Needed Answered: Please do not assign Forte to any of my assignments.'+ '\n' +
		   'Output Desired: Long Form'+ '\n' +
           'Expedited  Service Needed: No'+ '\n' +
           'Pre-Approved Budget: 2500'+ '\n' +
           'Request Rationale: PRN Engineering Engagement'+ '\n' +
           'Representative Information (PA/Roofer/Etc): Roofer is Apex Roofing and Restoration (phone number n/a)'+ '\n' +
           'Claimant Name: VERONICA REED' + '\n' +
           'Loss Date: 2/25/2020'+ '\n' +
           'Claim Reported Date: 6/1/2020 12:00:00 AM'+ '\n' +
           'Cause of Loss: Hail'+ '\n' +
           'Claimant Contact Number: 850-934-7583'+ '\n' +
           'Claimant Email: mrappold21@gmail.com'+ '\n' +
           'Risk City: Dade City'+ '\n' +
           'Street Address: 2500 Abbie Elizabeth CT'+ '\n' +
           'Risk Zip: 33523'+ '\n' +
           'County: Sumter'+ '\n' +
           'Trenching Related: No'+ '\n' +
           'Additional Comments: Hail damage to roof'+ '\n' +
           'Risk in Territory?: No'+ '\n' +
           'Separate Out PA/Attorney/AOB: PA'+ '\n' +
           'Age of Home: 20'+ '\n' +
           'Roof Age: 20'+ '\n' +
           'Roof Type: 30-year architectural shingles'+ '\n' +
           'Plumbing Last Updated:'+ '\n' +
           'Reported after 90 Days: No'+ '\n' +
           'Applicable Endorsements: Provisions for Florida - DP 00 03 - Special Form'
           ;
       
       // Call the class and test it with the data in the testMethod.
       InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
       Messaging.InboundEmailResult result = createCaseByInboundEmail.handleInboundEmail(email, env);                          
    }
    
    static testMethod void getDecimalValueTest() {
        String str = '100.00';
        String str2 = 'fail';
        InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
        Decimal d = CreateCaseByInboundEmail.getDecimalValue(str);
        CreateCaseByInboundEmail.getDecimalValue(str2);
        System.assertEquals(100.00, d);
    }
    
    static testMethod void testConvertDateHeader() {
        String dateStr = 'Wed, 25 Mar 2020 15:30:10'; //15 since its EST time
        String emptyStr = '';
        InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
        DateTime d = CreateCaseByInboundEmail.convertDateHeader(dateStr);
        CreateCaseByInboundEmail.getDecimalValue(emptyStr);
        
        DateTime expected = DateTime.newInstanceGmt(2020, 03, 25, 15, 30, 10);
        System.assertEquals(expected, d);
    }
    
    static testMethod void testValidateEmail(){
        String fakeEmail ='none';
        String wrongEmail = 'testing@te';
        String correctEmail = 'test@test.com';
        
        InboundEmailCreateCaseHandler obj = new InboundEmailCreateCaseHandler();
        System.assertEquals(false, obj.validateEmail(fakeEmail)); 
		System.assertEquals(false, obj.validateEmail(wrongEmail));
        System.assertEquals(True, obj.validateEmail(correctEmail)); 
    }
    
    static testMethod void testCommentBodyOverLimit(){
        // Create a new email and envelope object.
       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
                 
       // Test with the subject that matches the unsubscribe statement.
       email.subject = 'Automated Test Create Case';
       env.fromAddress = 'fake@fake.com';
       email.plainTextBody = 
           'Claim Number: CHO12345'+ '\n' +
		   'Requestor Name: i:0#.w|aiiggreen' + '\n' +
		   'Manager Name: Paul Knowles'+ '\n' +
           'Manager Authorization: Approved' + '\n' +
           'Vendor Type: Engineer'+ '\n' +
           'Vendor Services Requested: Determine origin & cause of loss,Photos/Measurements,Roof access'+ '\n' +
           'Questions Needed Answered: Please do not assign Forte to any of my assignments.'+ '\n' +
		   'Output Desired: Long Form'+ '\n' +
           'Expedited  Service Needed: No'+ '\n' +
           'Pre-Approved Budget: 2500'+ '\n' +
           'Request Rationale: PRN Engineering Engagement'+ '\n' +
           'Representative Information (PA/Roofer/Etc): Roofer is Apex Roofing and Restoration (phone number n/a)'+ '\n' +
           'Claimant Name: VERONICA REED' + '\n' +
           'Loss Date: 2/25/2020'+ '\n' +
           'Claim Reported Date: 6/1/2020 12:00:00 AM'+ '\n' +
           'Cause of Loss: Hail'+ '\n' +
           'Claimant Contact Number: 850-934-7583'+ '\n' +
           'Claimant Email: mrappold21@gmail.com'+ '\n' +
           'Risk City: Dade City'+ '\n' +
           'Street Address: 2500 Abbie Elizabeth CT'+ '\n' +
           'Risk Zip: 33523'+ '\n' +
           'County: Sumter'+ '\n' +
           'Trenching Related: No'+ '\n' +
           'Additional Comments: Hail damage to roof'+ '\n' +
           'Risk in Territory?: No'+ '\n' +
           'Separate Out PA/Attorney/AOB: PA'+ '\n' +
           'Age of Home: 20'+ '\n' +
           'Roof Age: 20'+ '\n' +
           'Roof Type: 30-year architectural shingles'+ '\n' +
           'Plumbing Last Updated:'+ '\n' +
           'Reported after 90 Days: No'+ '\n' +
           'Applicable Endorsements: Provisions'
           ;
        
        for (Integer i=0; i<4000; i++) {
            email.plainTextBody += 'a';
        }   
       // Call the class and test it with the data in the testMethod.
       InboundEmailCreateCaseHandler createCaseByInboundEmail = new InboundEmailCreateCaseHandler();
       Messaging.InboundEmailResult result = createCaseByInboundEmail.handleInboundEmail(email, env);  
    }
}