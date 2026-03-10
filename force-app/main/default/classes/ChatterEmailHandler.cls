global class ChatterEmailHandler implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        String emailBody = email.plainTextBody;
        String emailSubject = email.subject;
        if(emailSubject.contains('FW: ')){
            emailSubject = emailSubject.replaceAll('FW: ', '');
        }
        if(emailSubject.contains('Fwd: ')){
            emailSubject = emailSubject.replaceAll('Fwd: ', '');
        }
        
        //Split each word in the subject into an element in an array
        String[] words = emailSubject.split(' ');
        String claimNumber;
        String lastWord = words[words.size() - 1]; //get the last word in the array
        String secondLastWord = words[words.size() - 2];
        Boolean isALE = false;
        
        //Check if the email subject contains the word 'ALE' that would mean it is an ALE claim
        if(emailSubject.contains('Additional Living')){
            isALE = true;
        }
        
        //Change Request from American Integrity to have the claim number at the beginning of the subject
        //Checking if the first word in the subject is PRN; if not; then the claim number is at the beginning
        if(words[0] != 'PRN' && words[0] != 'PRN:' && words[0] != 'Additional'){
            claimNumber = words[0];
        }else{
            if(secondLastWord.isNumeric()){
                claimNumber = secondLastWord + ' ' + lastWord;
            }else{
                claimNumber = lastWord;
            }
        }
        System.debug('Claim Number: ' + claimNumber);
        
        Case c;
        if(isALE == false && claimNumber != null && !claimNumber.equals('')){
            Case[] existingCase = [Select Id, claim__c, claim_number__c, Managed_Repair_Network__c, engineering_id__c from Case where claim__c = :claimNumber];
            if(existingCase.size() == 0){
               existingCase = [Select Id, claim__c, claim_number__c, Managed_Repair_Network__c, engineering_id__c from Case where claim_number__c = :claimNumber];
            } 
            
            if(existingCase.size() > 0){
                c = existingCase[0];
                if(existingCase.size() > 1){
                    if(emailBody.contains('CaseNo:')){
                        String caseNumber = emailBody.substringBetween('CaseNo: ', '.');
                        Case[] casesByCaseNumber  = [Select Id, claim__c, claim_number__c, Managed_Repair_Network__c, engineering_id__c, CaseNumber from Case where CaseNumber = :caseNumber limit 1];
                        if(casesByCaseNumber.size() > 0){
                            c = casesByCaseNumber[0];
                        }
                    }              
                }
            }
        }
        else if(isALE == true){
            Case[] existingCase = [Select Id, Claim__c, Managed_Repair_Network__c, engineering_id__c, Claim_Job_type__c, Reassigned_Date__c from Case WHERE claim__c = :claimNumber AND Claim_Job_type__C = 'ALE' AND Reassigned_Date__c = null limit 1];
            if(existingCase.size() > 0){
                c = existingCase[0];
            }
        }
        
        if(c != null){
            String sb = 'From: ' + email.fromName + ' <' + email.fromAddress + '>'
                + '\n' + 'To: ' + email.toAddresses +
                + '\n' + 'Subject: ' + email.subject + '\n\n'; 
            
            String parsedEmailBody = emailBody;
            if(emailBody.contains('wrote:')){
                String dayOfWeek = DateTime.now().format('E');
                System.debug('Day of week: ' + dayOfWeek);
                parsedEmailBody = parsedEmailBody.substringBefore('On ' + dayOfWeek);
                System.debug(parsedEmailBody);
            }else if(parsedEmailBody.length() > 9500){
                parsedEmailBody = parsedEmailBody.substring(0, 9500);
            }
            
            //Insert chatter to case
            FeedItem cpost = new FeedItem();
            cpost.ParentId = c.Id;
            cpost.Body = sb + parsedEmailBody;
            cpost.visibility = 'allusers';
            insert cpost;
            
            if(c.Managed_Repair_Network__c != null){
                //Insert chatter to managed repair network object
                FeedItem epost = new FeedItem();
                epost.ParentId = c.Managed_Repair_Network__c;
                epost.Body = sb + parsedEmailBody;
                epost.Visibility = 'allusers';
                insert epost; 
            }
            
            if(c.engineering_id__c != null){
                //Insert chatter to managed repair network object
                FeedItem epost = new FeedItem();
                epost.ParentId = c.engineering_id__c;
                epost.Body = sb + parsedEmailBody;
                epost.Visibility = 'allusers';
                insert epost; 
            }
        }        
        return result;
    }
}