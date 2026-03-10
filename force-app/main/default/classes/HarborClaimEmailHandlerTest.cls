@isTest
public class HarborClaimEmailHandlerTest {
    
    @isTest
    public static void m1()
    {
        Account acc = new Account();
        acc.Name='Harbor Claims Insurance';
        insert acc;
        
        
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        // Job Started
        email.subject = 'Fwd: Harbor Claims - Tech Requirements - Action ASAP';
        email.htmlBody = 'CAUTION: This is an EXTERNAL EMAIL. STOP. THINK before you CLICK links or OPEN attachments!Subject: 202100000 - Mitigation Assignment from Harbor ClaimsYou have been assigned a mitigation assignment for the following:Insured:MICHAEL PIWOWARSKIClaim:2021000000Policy:SHC0027400Address:33 HARBOUR LANE, CHEEKTOWAGA, NY 14225Phone:716-000-0000Email:Hello@gmail.com<mailto:Hello@gmail.com>Loss Type:WaterLoss Description:Insured reported second claim for water damage from main supply line that has been leaking behind the wall for some time (unknown timeframe DOL is approximate)Carrier:SAFE HARBOR INSURANCE COMPANY';
        
        // Call the class and test it with the data in the testMethod.
        HarborClaimEmailHandler listener = new HarborClaimEmailHandler();
        Messaging.InboundEmailResult result = listener.handleInboundEmail(email, env);
    }
}