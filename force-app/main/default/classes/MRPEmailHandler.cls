global class MRPEmailHandler implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        String emailBody = email.plainTextBody; 
        String emailSubject = email.subject;
        
        //Get the claim number from the email subject
        String claimNumber = '';
            claimNumber = emailsubject.substringBetween('Claim# ', ' -');
        System.debug('Claim Number: ' + claimNumber);
        
        //Get the claim number from elapsed time email
        String elapsedClaimNumber = '';
        if(emailSubject.contains('Elapsed Time')){
            elapsedClaimNumber = emailBody.substringBetween('claim # ', '.');
            claimNumber = elapsedClaimNumber;
            System.debug('Elapsed Claim Number: ' + claimNumber);    
        }
        
        //Get the link to claim system
        String linkToClaimSystem = '';
        if(emailBody.contains('following link:')){
            String filteredEmailBody = emailBody.replaceAll('\n','');
            linkToClaimSystem = filteredEmailBody.substringBetween('following link:','This rule');
            System.debug('Link To Claim System: ' + linkToClaimSystem);
        }
        
        //Get the email subject line
        String subjectLine = '';
        if(emailSubject.contains('The Assignment Cancelled')){
            subjectLine = claimNumber + ' Job has been cancelled';
        }else if(emailSubject.contains('Assignment Rejected')){
            subjectLine = claimNumber + ' Job has been rejected review necessary';
        }else{
            subjectLine = claimNumber;
        }
        
        //Get the mfn number
        String mfnNumber = '';
        if(emailBody.contains('following link:')){
            String filteredEmailBody = emailBody.replaceAll('\n','');
            mfnNumber = filteredEmailBody.substringBetween('mfn=', '&detail');
            System.debug('MFN NUMBER =' + mfnNumber);
        }
        
        
        //Insured name
        String insuredName = '';
        if(emailBody.contains('insured name')){
            insuredName = emailBody.substringBetween('name of ',', assigned to');
            system.debug('Insured Name: ' + insuredName);
        }
        
        //Finding Email
        String emailAddress = '';
        if(emailBody.contains('@')){
            emailAddress = emailBody.substringBetween('(','@') + '@' + emailBody.substringBetween('@',')');
            emailAddress = parseOutMailToString(emailAddress);
            system.debug('Email Address: ' + emailAddress);
            //validate email address
            if(!validateEmail(emailAddress)){emailAddress = '';}  
        }
        
        //Find the estimate amount
        String estimateAmount = '';
        if(emailBody.contains('estimate amount')){
            estimateAmount = emailBody.substringBetween('estimate amount: ',', with');
            System.debug('Estimate Amount: ' + estimateAmount);    
        } 
        
        //Grab date and time from email header            
        DateTime emailDateTime = null;
        if(email.headers != null){
            for (Messaging.InboundEmail.Header header : email.headers) {
                if (header.name == 'Date') {
                    emailDateTime = convertDateHeader(header.value);
                    System.debug('emailDateTime: ' + emailDateTime);
                }
            }       
        }
        
        //Get Service Provider
        String serviceProvider = '';
        if(emailBody.contains('), has')){
            String filteredEmailBody = emailBody.replaceAll('\n','');
            serviceProvider = filteredEmailBody.substringBetween('(','), has');
            System.debug('Service Provider: ' + serviceProvider);
        }
        
        //Assign Service Provider
        Service_Provider_Questionnaire__c sp;
        if(serviceProvider != ''){
            Service_Provider_Questionnaire__c[] spList = [SELECT Id, Name, Xactnet_Address__c FROM Service_Provider_Questionnaire__c WHERE Xactnet_Address__c = :serviceProvider];
            if(spList.size()>0){
                sp = spList[0];
            }  
        }
        
        //Action Name
        String identifyEmailAction = '';
        if(emailSubject.contains('Claim#')){
            identifyEmailAction = emailSubject.substringBetween(' - ', ' checkpoint');
            System.debug(identifyEmailAction);
        }
        else if(emailSubject.contains('Elapsed Time')){
            identifyEmailAction = 'An Elapsed Time';
        }
        /**
        //Create a new case when there is a new assignment in queue
        if(emailSubject.contains('New Assignment in Queue') && claimNumber != ''){ //New case created
            
            //Check if there is an existing case already with same claim number,
            //if there is then close the existing case and add a reassigned date
            Case[] eCase = [SELECT 
                            Claim_Number__c, 
                            Id, 
                            PRN_Claim_Status__c,
                            Reassigned_Date__c
                            FROM Case 
                            WHERE Claim_Number__c = :claimNumber AND Reassigned_Date__c = null];
            if(eCase.size() > 0){
                System.debug('Closing old case');
                Case c = eCase[0];
                c.PRN_Claim_Status__c = 'Closed';
                c.Subject = 'Reassigned Claim: ' + claimNumber;
                c.Reassigned_Date__c = emailDateTime; 
                update c;
            }
                        
            //create a new case
            Case c = new Case();
            c.Subject = 'New Claim ' + claimNumber + ': Ready for Assignment';
            c.PRN_Claim_Status__c = 'New';
            c.MFN__c = mfnNumber;
            c.Claim__c = claimNumber;
            c.Insured__c = insuredName;
            c.Link_to_Claim_System__c = parseOutMailToString(linkToClaimSystem);
            c.Date_Received_From_Carrier__c = emailDateTime;
            c.Assignment_Entered_Queue__c = emailDateTime;
            c.Created_Date__c = emailDateTime; 
            
            if(sp != null){
                System.debug('Service Provider Name: ' + sp.Name);
                c.Service_Provider__c = sp.id;
            }
            
            Id mrpRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
            c.RecordTypeId = mrpRecordTypeId;
            
            insert c;
            
        }else */
        if(emailSubject.contains('Reassigned')){  //Case Reassigned
            Case[] existingCases = [SELECT 
                                    Id,
                                    MFN__c,
                                    PRN_Claim_Status__c,
                                    Reassigned_Date__c       
                                    FROM Case
                                    WHERE MFN__c = :mfnNumber];
            
            if(existingCases.size() > 0){
                Case c = existingCases[0];
                c.PRN_Claim_Status__c = 'Closed';
                c.Subject = 'Reassigned Claim: ' + claimNumber;  
                c.Reassigned_Date__c = emailDateTime;
                update c;
            }
            
        }else if(emailSubject.contains('Note Added')){ //Note Added to Case
            System.debug('Case MFN number: ' + mfnNumber);
            Case eCase;
            Case[] existingCases = [SELECT 
                                    Id,
                                    Claim__c,
                                    PRN_Claim_Status__c,
                                    Program_Manager__c
                                    FROM Case
                                    WHERE MFN__c = :mfnNumber];
            //No existing cases were found so create a new one
            if(existingCases.size() == 0){
                //create the case
                Case c = new Case();
                c.Subject = 'New Claim ' + claimNumber + ': Ready for Assignment';
                c.PRN_Claim_Status__c = 'New';
				c.MFN__c = mfnNumber;
                c.Claim__c = claimNumber;
                c.Insured__c = insuredName;
                c.Link_to_Claim_System__c = parseOutMailToString(linkToClaimSystem);
                c.Date_Received_From_Carrier__c = emailDateTime;
                c.Assignment_Entered_Queue__c = emailDateTime;
                c.Created_Date__c = emailDateTime;
                c.Estimate_Amount__c = estimateAmount;
                //if the service provider field is not null then set the service provider in the update
                if(sp != null){
                    System.debug('Service Provider Name: ' + sp.Name);
                    c.Service_Provider__c = sp.id;
                }
                
                Id mrpRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
                c.RecordTypeId = mrpRecordTypeId; 
				insert c; //create the case
                
                eCase = c;
            }else{
                //if the case already exists and a note is added then also update the service provider field and link to claim system
                eCase = existingCases[0];
                //if the service provider field is not null then set the service provider in the update
                if(sp != null){
                    eCase.Service_Provider__c = sp.id;
					//TODO: update the contractor field as well Contractor__c (service provider first and last name)
                }
                if(linkToClaimSystem != null){
                    eCase.Link_to_Claim_System__c = linkToClaimSystem;
                }
                update eCase; //update the case that was found
            }
            //Create the note
            String emailBodyNoteContent = emailBody.substringBetween('note: ','To view');
            emailBodyNoteContent =  parseOutMailToString(emailBodyNoteContent);
            if(emailBodyNoteContent == null){
                emailBodyNoteContent = '';
            }
            
            ContentNote contentNote = new ContentNote();
            contentNote.Title = 'Note Added to Claim ' + eCase.Claim__c;
            contentNote.Content = Blob.valueOf(emailBodyNoteContent);
            insert contentNote;
            
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = eCase.Id;
            cdl.ContentDocumentId = contentNote.Id;
            cdl.ShareType = 'V';
            insert cdl;
            
            //Send the note to the program manager
            sendEmailNoteToProgramManager(eCase, contentNote);
        }else{
            //Case already exists find and update it
            //Set the value of the MRP Case
            Managed_Repair_Network__c existingMRPCase;
            existingMRPCase = [SELECT 
                               Id, 
                               Estimate_Amount__c, 
                               Policyholder_Owner_Name__c,
                               Link_to_Claim_System__c,
                               Email_Address__c, 
                               Claim_Number__c,
                               Subject_Line__c,
                               Case__c
                               FROM Managed_Repair_Network__c
                               WHERE MFN__c = :mfnNumber LIMIT 1];
            if(existingMRPCase != null){
                existingMRPCase.Email_Address__c = emailAddress;
                existingMRPCase.Policyholder_Owner_Name__c = insuredName;
                existingMRPCase.Link_to_Claim_System__c = linkToClaimSystem;
                existingMRPCase.Subject_Line__c = subjectLine;
                
                if(estimateAmount != null && !estimateAmount.equals('')){existingMRPCase.Estimate_Amount__c = estimateAmount;}            
                
                String workflowStatus = getWorkflowStatus(identifyEmailAction);            
                existingMRPCase.Workflow_Status__c = workflowStatus;
                if(workflowStatus.equals('Job Started')){
                    existingMRPCase.Job_Started_Date__c = emailDateTime;
                    existingMRPCase.PRN_Claim_Status__c = 'Job in Progress';
                }            
                else if(workflowStatus.equals('Customer Contacted')){
                    existingMRPCase.Initial_Contact_Date__c = emailDateTime;
                    existingMRPCase.PRN_Claim_Status__c = 'Customer Contacted';
                }
                
                else if(workflowStatus.equals('Assignment Cancelled')){
                    existingMRPCase.date_and_time_cancelled__c = emailDateTime;
                    existingMRPCase.PRN_Claim_Status__c = 'Closed';
                }
                else if(workflowStatus.equals('Assignment Rejected')){
                    existingMRPCase.Date_and_Time_Rejected__c = emailDateTime;
                }
                else if(workflowStatus.equals('Original Estimate Uploaded') || workflowStatus.equals('Corrected Estimate Uploaded')){
                    existingMRPCase.PRN_Claim_Status__c = 'Estimate in QA';
                }
                
                if(sp != null){
                    existingMRPCase.Service_Provider__c = sp.id;
                }
                
                update existingMRPCase;
                
                //Add note to MRP Case
                Note newNote = new Note();
                newNote.Title = getWorkflowStatus(identifyEmailAction);
                newNote.Body = emailBody;
                newNote.ParentId = existingMRPCase.Id;
                insert newNote;                
            }
        }
        return result;
    }
    
    public String getWorkflowStatus(String str){
        String caseStatus = '';
        if(str.equals('The New Assignment in Queue')){caseStatus = 'New Assignment in Queue';}
        else if(str.equals('The Job Started')){caseStatus = 'Job Started';}
        else if(str.equals('The Customer Contacted')){caseStatus = 'Customer Contacted';}
        else if(str.equals('The Assignment Cancelled')){caseStatus = 'Assignment Cancelled';}
        else if(str.equals('The Assignment Rejected')){caseStatus = 'Assignment Rejected';}
        else if(str.equals('The Original Estimate Uploaded')){caseStatus = 'Original Estimate Uploaded';}
        else if(str.equals('The Corrected Estimate Uploaded')){caseStatus = 'Corrected Estimate Uploaded';}
        else if(str.equals('An Elapsed Time')){caseStatus = 'Elapsed Time';}
        return caseStatus;
    }
    
    //email to string    
    public String parseOutMailToString(String str){
        if (str != null && !String.isBlank(str)){
            if(str.contains('<mailto:') || str.contains('<http')){
                String parsed = str.substringBefore('<');
                str = parsed;
            }
            if(str.contains('&lt;')){
                String gmailParse = str.substringBefore(' &lt;');
                str = gmailParse;  
            }
        }
        return str; 
    }
    public Boolean validateEmail(String email) {
        Boolean res = true;
        
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher MyMatcher = MyPattern.matcher(email);
        
        if (!MyMatcher.matches()) 
            res = false;
        return res;	
    }
    
    public DateTime convertDateHeader(String dateStr){
        Map<String, Integer> shortMonthNames = new Map<String, Integer>();
        for(Integer i=1; i <=12; i++){
            shortMonthNames.put(DateTime.newInstanceGmt(1970, i+1, 1).format('MMM'), i);
        }
        if (dateStr == null && String.isBlank(dateStr)){return null;} 
        List<String> splitParts = dateStr.split(', | ');
        List<String> timeParts = splitParts[4].split(':');
        DateTime after = DateTime.newInstanceGmt(
            Integer.valueOf(splitParts[3]),
            shortMonthNames.get(splitParts[2]),
            Integer.valueOf(splitParts[1]),
            Integer.valueOf(timeParts[0]),
            Integer.valueOf(timeParts[1]),
            Integer.valueOf(timeParts[2])
        );
        return after;
    }
    
    public void sendEmailNoteToProgramManager(Case c, ContentNote cn){
        System.debug('Program Manager Assigned: ' + c.Program_Manager__c);
        if(c.Program_Manager__c != null){
            String pm = c.Program_Manager__c;
            System.debug(pm);
            User u = [SELECT Name, isActive, Email from User where Name = :pm LIMIT 1];
            
            if(u.Email != null){
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.toAddresses = new String[] { u.Email };
                    message.setSenderDisplayName('Note Automation');
                if(u.IsActive == False || c.PRN_Claim_Status__c == 'Closed'){
                    message.toaddresses = new String[] { u.Email, 'newassignments@hancockclaims.com' };        
                }
                message.optOutPolicy = 'FILTER';
                message.subject = cn.Title;
                message.plainTextBody = cn.Content.ToString();
                Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                
                if (results[0].success) {
                    System.debug('The email was sent successfully.');
                    cn.Title = cn.Title + ' (Sent)';
                    update cn;
                } else {
                    System.debug('The email failed to send: ' + results[0].errors[0].message);
                }  
            }    
        }
    }
    
}