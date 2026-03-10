global class EngineeringEmailHandler implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        String emailBody = email.plainTextBody;
        String emailSubject = email.subject;
        
        //Clear out forward prefix in the subject
        if(emailSubject.contains('FW: ')){
            emailSubject = emailSubject.replaceAll('FW: ', '');
        }
        if(emailSubject.contains('Fwd: ')){
            emailSubject = emailSubject.replaceAll('Fwd: ', '');
        }
        
        
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        Case c;
        if(emailBody.contains('CaseNo:')){
            String caseNumber = emailBody.substringBetween('CaseNo: ', '.');
            Case[] casesByCaseNumber  = [SELECT 
                                         Id, 
                                         claim__c, 
                                         claim_number__c, 
                                         engineering_id__c, 
                                         CaseNumber,
                                         RecordTypeId, 
                                         Program_Manager__c 
                                         FROM 
                                         Case 
                                         WHERE 
                                         CaseNumber = :caseNumber limit 1];
            
            if(!casesByCaseNumber.isEmpty()){
                c = casesByCaseNumber[0];
            }
        } 

        String programManager = '';
        if(c != null) {
            if(c.RecordTypeId == engRecordTypeId){
                if(c.Program_Manager__c != null){
                    programManager = c.Program_Manager__c;
                }
            }
        }
        emailBody = emailBody + '\n' + '**##-'+programManager+ '-##**';
        //Send email to the program manager if the program manger exists otherwise redirect back to customercare mailbox
        sendEmailToProgramManager(programManager, emailSubject, emailBody, email.textAttachments, email.binaryAttachments);

        return result; 
    }
    
    //Send email to program manager assigned to engineering case
    public void sendEmailToProgramManager(String programManager, String emailSubject, String emailBody, List<Messaging.Inboundemail.TextAttachment> tAttachments, List<Messaging.Inboundemail.BinaryAttachment> bAttachments){
        
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.toAddresses = new String[] {'customercare@hancockclaims.com' };
        //message.ccaddresses = new String[] {'automation@preferredrepairnetwork.com'}; 

        /**
        if(programManager != ''){                                                  
            User[] userList = [SELECT Name, isActive, Email from User where Name = :programManager LIMIT 1];
            
            if(!userList.isEmpty()){
                User u = userList[0];
                
                if(u.Email != null){
                    //Address to the program manager email address
                    message.toAddresses = new String[] { u.Email };
                    message.ccaddresses = new String[] {'automation@preferredrepairnetwork.com'}; 
                 }
            }
        }
		**/
        message.setSenderDisplayName('Salesforce Automation');
        message.optOutPolicy = 'FILTER';
        message.subject = emailSubject;
        message.plainTextBody = emailBody;
        
        
        List<Messaging.EmailFileAttachment> efaList = new List<Messaging.EmailFileAttachment>();
        if (tAttachments != null) {
            for(Messaging.Inboundemail.TextAttachment tAttachment : tAttachments){                            
                Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                efa.setFileName(tAttachment.filename);
                efa.setBody(Blob.valueOf(tAttachment.body));
                efaList.add(efa);
            }     
        }
        if (bAttachments != null) {
            for(Messaging.Inboundemail.BinaryAttachment bAttachment : bAttachments){                            
                Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                efa.setFileName(bAttachment.filename);
                efa.setBody(bAttachment.body);
                efaList.add(efa);
            }     
        }
        message.setFileAttachments(efaList);
        
        //Send the email    
        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (results[0].success) {
            //Nothing here
        } else {
            System.debug('The email failed to send: ' + results[0].errors[0].message);
        }
    }
}