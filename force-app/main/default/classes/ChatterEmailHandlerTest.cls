@isTest
private class ChatterEmailHandlerTest {
    
    static void setup(){
        addUtilityClass.addAccountTest();
        
        Case c = new Case();
        c.claim_number__c = 'FakeCase';
        insert c;    
    }
    
    static testMethod void AddFeedToCaseTest(){
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'PRN Claim FakeCase';
        email.plainTextBody = 'Adding Feed to Case and Engineering object: SUCCESS';
        
        // Call the class and test it with the data in the testMethod.
        ChatterEmailHandler chatterEmailHandler = new ChatterEmailHandler();
        Messaging.InboundEmailResult result = chatterEmailHandler.handleInboundEmail(email, env);    
    }
    
    static testMethod void ClaimNumberWithSpacesTest(){
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'PRN: Claim 123 Case';
        email.plainTextBody = 'Adding Feed to Case and Engineering object: SUCCESS';
        
        // Call the class and test it with the data in the testMethod.
        ChatterEmailHandler chatterEmailHandler = new ChatterEmailHandler();
        Messaging.InboundEmailResult result = chatterEmailHandler.handleInboundEmail(email, env);    
    }
    
    static testMethod void AIClaimFirstTestCase(){
        setup();
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'FakeCase PRN Testing Case';
        email.plainTextBody = 'Adding Feed to Case and Engineering object: SUCCESS';
        
        // Call the class and test it with the data in the testMethod.
        ChatterEmailHandler chatterEmailHandler = new ChatterEmailHandler();
        Messaging.InboundEmailResult result = chatterEmailHandler.handleInboundEmail(email, env);    
    }
    
    static testMethod void testALECase(){
        setup();
        
        Managed_Repair_Network__c mrn = new Managed_Repair_Network__c();
        mrn.Claim_Number__c = 'FakeCase2';
        mrn.Claim__c = 'FakeCase2';
        insert mrn;
        
        Case c = new Case();
        c.Claim__c = 'FakeCase2';
        c.Claim_Number__c ='FakeCase2';
        c.Managed_Repair_Network__c = mrn.id;
        c.Claim_Job_type__c = 'ALE';
        insert c;  
        
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'Additional Living Testing ALE FakeCase2';
        email.plainTextBody = 'Adding Feed to Case and Engineering object: SUCCESS';
        
        // Call the class and test it with the data in the testMethod.
        ChatterEmailHandler chatterEmailHandler = new ChatterEmailHandler();
        Messaging.InboundEmailResult result = chatterEmailHandler.handleInboundEmail(email, env);    
    }
    
    static testMethod void testMultipleClaimNumberCases(){
        setup();
        
        Case c2 = new Case();
        c2.Claim_Number__c = 'FakeCase';
        insert c2;  
        
        Case qCase = [SELECT Id, CaseNumber FROM Case WHERE Id = :c2.Id];
        String caseNumber = qCase.CaseNumber;
        System.debug('kol: ' + caseNumber);
        
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'FW: RE: Fwd: PRN Claim FakeCase';
        email.plainTextBody = 'Adding Feed to Case and Engineering object: SUCCESS ----- CaseNo: '+ caseNumber + '.';
        
        // Call the class and test it with the data in the testMethod.
        ChatterEmailHandler chatterEmailHandler = new ChatterEmailHandler();
        Messaging.InboundEmailResult result = chatterEmailHandler.handleInboundEmail(email, env);    
    }
    
    static testMethod void testMRPChatter(){
        Engineering__c eng = new Engineering__c();
        eng.Claim_Number__c = 'IgnoreThis';
        insert eng;
        
        Case c2 = new Case();
        c2.Claim_Number__c = 'IgnoreThis';
        c2.claim__c = 'FakeMRP';
        c2.Engineering_Id__c = eng.id;
        insert c2;  
        
        Case qCase = [SELECT Id, CaseNumber FROM Case WHERE Id = :c2.Id];
        String caseNumber = qCase.CaseNumber;
        System.debug('kol: ' + caseNumber);
        
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'PRN Claim fakeMRP';
        email.plainTextBody = 'Adding Feed to Case and MRP object: SUCCESS ----- CaseNo: '+ caseNumber + '.';
        
        // Call the class and test it with the data in the testMethod.
        ChatterEmailHandler chatterEmailHandler = new ChatterEmailHandler();
        Messaging.InboundEmailResult result = chatterEmailHandler.handleInboundEmail(email, env);    
    }
}