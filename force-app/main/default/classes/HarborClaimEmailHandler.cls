global class HarborClaimEmailHandler implements Messaging.InboundEmailHandler  {

    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();

        String htmlBody = email.htmlBody;
        String emailBody = htmlBody.stripHtmlTags();
        
       String Insured = emailBody.substringBetween('Insured:', 'Claim:').trim();
        String Claim = emailBody.substringBetween('Claim:', 'Policy:').trim();
        String Policy = emailBody.substringBetween('Policy:', 'Address:').trim();
        String Address = emailBody.substringBetween('Address:', 'Phone:').trim();
        String Phone = emailBody.substringBetween('Phone:', 'Email:').trim();
        String customerEmail = emailBody.substringBetween('Email:', 'Loss Type:').trim();
        String LossType = emailBody.substringBetween('Loss Type:', 'Loss Description:').trim();
        String LossDescription = emailBody.substringBetween('Loss Description:', 'Carrier:').trim();
        String Carrier = emailBody.substringAfter('Carrier:').trim();       
        
        Id mrpRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        
        Case cs = new Case();
        cs.RecordTypeId = mrpRecordTypeId;
        cs.Insured__c = Insured;
        cs.Policyholder_Owner_Name__c = Insured;
        cs.Claim__c = Claim;
        cs.Policy_Number__c = Policy;
        cs.Policyholder_Phone__c = Phone;
        cs.Policyholder_Point_of_Contact_Email__c = customerEmail;
        cs.Type_of_Loss__c = LossType;
        cs.Description_of_Loss_Area_s_Impacted__c = LossDescription;
        cs.Underwriting_Company__c = Carrier;
        
        list<Account> accs = [SELECT id,Name FROM Account WHERE Name='Harbor Claims Insurance'];
        if( accs.size()>0 ) {
           cs.AccountId = accs[0].Id; 
        }
        list<String> parsedAddress = Address.split(', ');
        if (parsedAddress.size() == 3){
            cs.Street_Address__c = parsedAddress[0];
            cs.City__c = parsedAddress[1];
            cs.State__c = parsedAddress[2].substring(0,2);
            cs.Zip_code__c = parsedAddress[2].substring(3,8);
        } else{
            cs.Street_Address__c = Address;
        }
        
        cs.Adjuster_Name__c = 'Not Assigned';
        cs.Adjuster_Email__c = 'claims@harborclaims.com';
        cs.Requestor_Detail__c = 'FNOL Chat Bot';
        
        insert cs;
        return result;
    }
}