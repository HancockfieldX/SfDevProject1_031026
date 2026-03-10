@isTest
private class EngineeringEmailHandlerTest {
    
    static void setup(){
        addUtilityClass.addAccountTest();     
    }
    
    static testMethod void testSendEmailToProgramManager(){
        setup();
        //engineering record type id
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();

        // Create the case
        Case c = new Case();
        c.claim_number__c = 'FakeCase';
        c.Program_Manager__c = 'Walid Safieh';
        c.RecordTypeId = engRecordTypeId;
        insert c;
        
        Case qCase = [SELECT Id, CaseNumber FROM Case WHERE Id = :c.Id];
        String caseNumber = qCase.CaseNumber;
        
        // Create a new email and envelope object.
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        email.subject = 'FW: Fwd: PRN Claim FakeCase';
        email.plainTextBody = 'Adding Feed to Case and Engineering object: SUCCESS ----- CaseNo: '+ caseNumber + '.';
        
        // Call the class and test it with the data in the testMethod.
        EngineeringEmailHandler engineeringEmailHandler = new EngineeringEmailHandler();
        Messaging.InboundEmailResult result = engineeringEmailHandler.handleInboundEmail(email, env);    
    }
}