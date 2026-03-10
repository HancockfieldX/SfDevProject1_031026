@isTest
private class MRPEmailHandlerTest {
    static void setup(){
        addUtilityClass.addAccountTest();
        Managed_Repair_Network__c mrpCase = new Managed_Repair_Network__c();
        mrpCase.Workflow_Status__c = 'New';
        mrpCase.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpCase.Claim_Number__c = 'CDP-00096928';
        mrpCase.MFN__c = '043W70H';
        mrpCase.Claim__c = 'CDP-00096928';
        mrpCase.Subject_Line__c = 'New Claim';
        //Create MRP Test Case
        insert mrpCase;
    }
    
    static testMethod void jobStartedTest() { 
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        // Job Started
        email.subject = 'Claim# CDP-00096928 - The Job Started checkpoint';
        email.plainTextBody = 'claim# CDP-00096928, estimate amount: $ 10,221.16,'+ '\n' + 
            'with insured name of Vinayak Investments LLC, '+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                          
    }
    
    static testMethod void noteAssignmentTest() { 
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Claim# CDP-00096928 - The Note Added to Assignment';
        email.plainTextBody = 'A Personal Rule for claim # CHO-00100581...'+ '\n' 
            + 'note: Spoke with HO he stated he did not need want services right now' + '\n'
            + 'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'
            + 'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                          
    }
    
    static testMethod void customerContactedTest() {
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Claim# CDP-00096928 - The Customer Contacted checkpoint';
        email.plainTextBody = 'for claim # CDP-00096928, with insured name of Katherine Sonderman,'+'/n'+
            '(&lt;this,is,not,a...real.....addressssss@@.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                            
    }
    
    static testMethod void assignmentRejectedTest() {
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Claim# CDP-00096928 - The Assignment Rejected checkpoint';
        email.plainTextBody = 'claim # CDP-00096928, with insured name of Elizabeth Godwin,'+'/n'+
            '(willsmith@@@outlook.com<mailto:)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                            
    }
    
    static testMethod void assignmentCancelledTest() {
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Claim# CDP-00096928 - The Assignment Cancelled checkpoint';
        email.plainTextBody = 'claim # CDP-00096928, with insured name of OLIVIER FLAMENT,'+'/n'+
            '(<httpanthony.....edwards@hotmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                              
    }
    
    static testMethod void anElapsedTimeTest() {
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        //Create Date header
        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='Date'; 
        hditem.value='Tue, 28 Apr 2009 14:08:37 -0700'; 
        email.headers[0]=hditem;
        
        email.subject = 'An Elapsed Time Personal Rule Has Been';
        email.plainTextBody = 'An elapsed time personal rule has been triggered for claim # CDP-00096928.'+'/n'+
            '(john.smith@gmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                              
    }
    /**
    static testMethod void assignmentInQueueTwo() {
        // Create a new email and envelope object.
        addUtilityClass.addAccountTest();
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        //Create Date header
        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='Date'; 
        hditem.value='Tue, 28 Apr 2009 14:08:37 -0700'; 
        email.headers[0]=hditem;
        
        email.subject = 'Claim# OIC20200500642 - The New Assignment in Queue checkpoint';
        email.plainTextBody = 'claim # OIC20200500642, with insured name of Scott Grffin,'+'/n'+
            '(john.smith@gmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                              
    }
	*/
    
    static testMethod void EstimateUploadedTest() {
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Claim# CDP-00096928 - The Corrected Estimate Uploaded checkpoint';
        email.plainTextBody = 'claim # CDP-00096928, with insured name of OLIVIER FLAMENT,'+'/n'+
            '(<httpanthony.....edwards@hotmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);                              
    }
    
    static testMethod void sendEmailNoteToProgramManagerTest(){
        addUtilityClass.addAccountTest();
        
        Case c = new Case();
        c.MFN__c = '12345';
        c.Claim__c = '12345';
        c.Program_Manager__c = 'Donald Crouch';
        Id mrpRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        c.RecordTypeId = mrpRecordTypeId; 
        insert c;
        
        ContentNote cn = new ContentNote();
        cn.Title = 'Test';
        cn.Content = Blob.valueOf('Testing');
        insert cn;
        
        MRPEmailHandler mrpEmailHandler = new MRPEmailHandler();
        mrpEmailHandler.sendEmailNoteToProgramManager(c, cn);        
    }
    
    static testMethod void reassginedTest(){
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Claim# CDP-00096928 - Reassigned checkpoint';
        email.plainTextBody = 'claim # CDP-00096928, with insured name of OLIVIER FLAMENT,'+'/n'+
            '(<httpanthony.....edwards@hotmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=REASSIGN&detail_tab=d_assignment';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);        
    }
    
    static testMethod void newNote() {
        // Create a new email and envelope object.
        addUtilityClass.addAccountTest();
        setup();
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        //Create Date header
        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='Date'; 
        hditem.value='Tue, 28 Apr 2009 14:08:37 -0700'; 
        email.headers[0]=hditem;
        
        email.subject = 'Claim# OIC20200500642 - Note Added';
        email.plainTextBody = 'claim # OIC20200500642, with insured name of Scott Grffin,'+'/n'+
            '(john.smith@gmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=043W70H&detail_tab=d_assignment' + '/n' + 
            'note: Test, To view';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);     
    }
    
    static testMethod void newNoteNoExistingCase() {
        // Create a new email and envelope object.
        addUtilityClass.addAccountTest();
        setup();
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        //Create Date header
        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='Date'; 
        hditem.value='Tue, 28 Apr 2009 14:08:37 -0700'; 
        email.headers[0]=hditem;
        
        email.subject = 'Claim# OIC20200500642 - Note Added';
        email.plainTextBody = 'claim # OIC20200500642, with insured name of Scott Grffin,'+'/n'+
            '(john.smith@gmail.com)'+'/n'+
            'To view the detailed information for this assignment in XactAnalysis, click on the following link:' +'/n'+
            'https://xactanalysis.com/apps/xnportal/welcome.jsp?detail_mfn=DOESNTEXIST&detail_tab=d_assignment' + '/n' + 
            'note: Test, To view';
        
        // Call the class and test it with the data in the testMethod.
        MRPEmailHandler createMrpCaseByInboundEmail = new MRPEmailHandler();
        Messaging.InboundEmailResult result = createMrpCaseByInboundEmail.handleInboundEmail(email, env);     
    }
}