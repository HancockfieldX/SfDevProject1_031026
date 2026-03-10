global class HancockEmailHandler  implements Messaging.InboundEmailHandler {
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();

        String Hancock_Service_Provider = label.Hancock_Service_Provider;
        String Hancock_Engineering_Firm = label.Hancock_Engineering_Firm; 

        if (Test.isRunningTest()) {
            Service_Provider_Questionnaire__c service  = [SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1]; 
            Hancock_Service_Provider = service.Id;
        }
    
        String emailSubject = email.subject;
        
        list<String> subList = emailSubject.split(' ');
        if (subList != null && subList.size() > 0) {
            String claimNumber  = subList[0];
            if(emailSubject.startsWithIgnoreCase('FW') || emailSubject.startsWithIgnoreCase('RE:')) {
                claimNumber  = subList[1];
            }
            
            list<Case> cases = [SELECT Id,AccountId, CaseNumber, Selected_Engineering_Firm__c, Service_Provider__c, Claim__c, Claim_Number__c, CreatedDate,RecordTypeId,
                                Date_and_Time_Report_Received__c FROM Case 
                                WHERE (Claim_Number__c=:claimNumber AND  Selected_Engineering_Firm__c=:Hancock_Engineering_Firm) OR
                                	  ( Claim__c = :claimNumber AND  Service_Provider__c=:Hancock_Service_Provider) ORDER BY CreatedDate DESC ];            
                        
            if (cases == null || cases.size() == 0) {
                return null;
            }

            Case cs = cases[0];
            Messaging.Inboundemail.BinaryAttachment emailAttachement = new Messaging.Inboundemail.BinaryAttachment();
            
            for (Messaging.Inboundemail.BinaryAttachment bAttachment : email.binaryAttachments) {
                // Only fetching the latest attachment
                emailAttachement = bAttachment;
            }

            ContentVersion file = new ContentVersion();
            file.Title = emailAttachement.fileName;
            file.PathOnClient = emailAttachement.fileName;
            file.VersionData = emailAttachement.body; 
            file.FirstPublishLocationId = cs.Id;   
            insert file;
            
            if( cs.RecordTypeId == mrnRecordTypeId ) {
                cs.PRN_Claim_Status__c = 'Estimate in QA';
            } else {   
                cs.Status = 'Submitted';
            }
            
            if (cs.Date_and_Time_Report_Received__c == null && cs.AccountId != null){
                cs.Date_and_Time_Report_Received__c = Datetime.now();
            }

            update cs;
            
        }

        return result;        
    }
}