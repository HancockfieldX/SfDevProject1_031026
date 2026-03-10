global class SymbilityEmailHandler implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        String emailBody = email.plainTextBody; 
        String emailSubject = email.subject;
        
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
        
        String claimNumber = parseClaimNumber(emailSubject);
        String claimJobType = getClaimJobType(emailBody); 
        String symbilityWorkType = parseSymbilityClaimJobType(emailBody);
        String insuredName = parseInsuredName(emailSubject);        
        String contractor = parseContractor(emailBody);        
        String journalNote = parseNote(emailBody);   
        String mfnNumber = claimNumber + claimJobType + contractor;
        
        //Parse claim link for reference
        String claimLink = parseClaimLink(emailBody);
        /**
if(!claimJobType.contains('Field Adjuster') && !claimJobType.equals('') && !contractor.equals('') && !mfnNumber.contains('null')){
//Check if case exists based on MFN Number (claim number + claimJobType + contractor)
system.debug('case created');

Case[] existingCase = [SELECT 
Id,
Claim__c,
type_of_loss__c,
Insured__c,
Policyholder_Owner_Name__c,
Link_to_Claim_System__c,
Created_Date__c,
File_Status__c,
Claim_Job_type__c,
MFN__c,
Contractor__c,
PRN_Claim_Status__c, 
Date_Received_From_Carrier__c
FROM Case
WHERE MFN__c = :mfnNumber];
//New Case
if(existingCase.size() < 1){

System.debug('New Case');
Case c = new Case();
c.Subject = emailSubject;
c.Claim__c = claimNumber;
c.Claim_Job_type__c = claimJobType;
c.Link_to_Claim_System__c = claimLink;
c.type_of_loss__c = symbilityWorkType;
c.Insured__c = insuredName;
c.Policyholder_Owner_Name__c = insuredName;
c.Date_Received_From_Carrier__c = emailDateTime;
c.Created_Date__c = emailDateTime;
c.Assignment_Entered_Queue__c = emailDateTime;
c.Contractor__c = contractor;
c.PRN_Claim_Status__c = 'Contractor Accepted';
c.MFN__c = mfnNumber;

Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
c.RecordTypeId = devRecordTypeId;
insert c;

}else{
System.debug('Case updated');
}
}else
**/    
        if(claimNumber != null && !journalNote.equals('')){
            Case[] existingCases = [SELECT 
                                    Id,
                                    Claim__c,
                                    MFN__c,
                                    PRN_Claim_Status__c,
                                    Program_Manager__c,
                                    Link_to_Claim_System__c
                                    FROM Case
                                    WHERE Claim__c = :claimNumber];
            
            if(existingCases.size() > 0){
                List<ContentNote> nte = new List<ContentNote>();
                List<ContentDocumentLink> lnk = new List<ContentDocumentLink>();
                List<Case> casesToUpdate = new List<Case>();
                
                sendEmailNoteToProgramManager(existingCases[0],journalNote);
                
                for(Case c : existingCases){
                    ContentNote cnt = new ContentNote();
                    cnt.Content = Blob.valueof(journalNote);
                    cnt.Title = 'Journal Entry';
                    nte.add(cnt);
                }
                if(nte.size()>0){
                    insert nte;
                }
                for(Case c : existingCases){
                    ContentDocumentLink clnk = new ContentDocumentLink();
                    clnk.LinkedEntityId = c.Id;
                    clnk.ContentDocumentId = nte[0].Id;
                    clnk.ShareType = 'V';
                    lnk.add(clnk);
                    
                    c.Link_to_Claim_System__c = claimLink;
                    casesToUpdate.add(c);
                }
                
                if(nte.size()>0){
                    insert lnk;
                }
                
                update casesToUpdate;
            }
        }      
        
        return result;
    }
    
    public String parseClaimNumber(String emailsubject){
        return emailsubject.substringBetween('claim #', ' (');
    }
    
    private String getClaimJobType(String emailBody){
        String claimJobType = parseSymbilityClaimJobType(emailBody);
        if(!claimJobType.equals('')){
            if(claimJobType.contains('Water Mitigation')){claimJobType = 'EMS Water';}
            else if(claimJobType.contains('Fire Mitigation') || claimJobType.contains('Fire Clean-Up')){claimJobType = 'EMS Fire';}
            else if(claimJobType.contains('Roof Response')){claimJobType = 'EMS Board/Tarp';}
            else if(claimJobType.contains('Tree Removal')){claimJobType = 'Tree Removal';}
            else if(claimJobType.contains('Tarping/Board Up')){claimJobType = 'EMS Board/Tarp';}
            else if(claimJobType.contains('Tarping')){claimJobType = 'EMS Board/Tarp';}
            else if(claimJobType.contains('Rebuild Estimate')){claimJobType = 'Default';}
            else if(claimJobType.contains('Fire Restoration')){claimJobType = 'EMS Fire';}       
            else if(claimJobType.contains('Temporary Hotel')){claimJobType = 'ALE';}
            else if(claimJobType.contains('HVAC Inspection')){claimJobType = 'HVAC';}
            else if(claimJobType.contains('Mold Remediation')){claimJobType = 'Mold Remediation';}
            else if(claimJobType.contains('Restoration')){claimJobType = 'Default';} //General Contractor
            else{claimJobType = 'Default';}
        }
        
        return claimJobType;
    }
    
    private String parseSymbilityClaimJobType(String emailBody){
        String claimJobType = '';
        if(emailBody.substringBetween('assignment "','"') != null){
            claimJobType = emailBody.substringBetween('assignment "','"');
        }
        return claimJobType;
    }
    
    private String parseInsuredName(String emailSubject){
        String name = '';
        if(emailSubject.substringBetween('(',')') != null){
            name = emailSubject.substringBetween('(',')');
        } 
        if(name.contains('(')){
            name = name + ')';
        }
        
        return name;
    }
    
    private String parseContractor(String emailBody){
        String contractor = '';
        if(emailBody.substringBetween('received by ', '.') != null){
            contractor = emailBody.substringBetween('received by ', '.');
        }
        
        return contractor;
    }
    
    private String parseNote(String emailBody){
        String note ='';
        if(emailBody.contains('journal entry')){
            if(emailBody.substringBetween('): ', 'Click here') != null){
                note = emailBody.substringBetween('): ', 'Click here');
                note = note.replaceAll('\n', '');
                System.debug('Note: ' + note);  
            }  
        }
        return note;
    }
    
    private String parseClaimLink(String emailBody){
        String claimLink = emailBody.substringBetween('activity: ', 'Please');
        claimLink = claimLink.replaceAll('\n', '');
        
        return claimLink;
    }
    
    private DateTime convertDateHeader(String dateStr){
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
    
    public void sendEmailNoteToProgramManager(Case c, String noteContent){
        System.debug('Program Manager Assigned: ' + c.Program_Manager__c);
        if(c.Program_Manager__c != null){
            String pm = c.Program_Manager__c;
            System.debug(pm);
            User u = [SELECT Name, Email, isActive from User where Name = :pm LIMIT 1];
            System.debug(u.email);
            
            if(u.Email != null){
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.toAddresses = new String[] { u.Email };
                    if(u.IsActive == False || c.PRN_Claim_Status__c == 'Closed'){
                        message.toaddresses = new String[] { u.Email, 'newassignments@hancockclaims.com' };        
                            }
                message.setSenderDisplayName('Note Automation'); 
                message.optOutPolicy = 'FILTER';
                message.subject = 'Note Added to Claim ' + c.Claim__c;
                message.plainTextBody = 'Program Manager: ' + u.Name + '\n' + noteContent + '\n\n' + 'MFN: ' + c.MFN__c ;
                Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {message};
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                
                if (results[0].success) {
                    System.debug('The email was sent successfully.');
                } else {
                    System.debug('The email failed to send: ' + results[0].errors[0].message);
                }  
            }    
        }
    }
}