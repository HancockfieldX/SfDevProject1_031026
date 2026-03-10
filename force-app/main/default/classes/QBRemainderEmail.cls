global class QBRemainderEmail implements Messaging.InboundEmailHandler{
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        
        Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'QBRemainderEmail';
        history.API_Request__c = '';
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try{
        String emailBody = email.plainTextBody;
        String htmlBody = email.htmlBody;
        String emailSubject = email.subject;
        history.API_Request__c = htmlBody;
        String invoicelink = '';
        System.debug('htmlBody=>'+htmlBody);
        if( htmlBody != null && htmlBody.containsIgnoreCase('Review' )) {
            list<String> tags = htmlBody.split('Review');
            String firstpart = tags[0];
            System.debug('firstpart=>'+firstpart);
            if( firstpart!= null  ) {
                tags = firstpart.split('"');
                if(tags!=null && tags.size()>4) {
                    System.debug('tags[last]=>'+tags[tags.size()-4]);
                    invoicelink = tags[tags.size()-4];
                }
                
            }
            
        }
        if( emailSubject!= null && emailSubject.containsIgnoreCase('Past Due') ) {
            
            String subStr =  emailSubject.substringAfter('- ');
            String dueDays = subStr.substringBefore(' Invoice');
            String invoiceNumber = subStr.substringAfter('Invoice #');
            invoiceNumber = invoiceNumber.replaceAll(' ', '');
            list<Invoices__c> invoices = [SELECT Id, Name, Account__c, Amount__c, Case__c, Invoice_Status__c, Temp_Invoice_Name__c, QB_Invoice_Id__c,
                                          Account_Name__c,Case_Record_Type__c,Case__r.Claim_Subcategory_Job_Type__c 
                                          FROM Invoices__c WHERE Temp_Invoice_Name__c=:invoiceNumber];
            if(invoices.size()>0) {
                Invoices__c invoice = invoices[0];
                invoice.Invoice_Reminder_Emails__c = dueDays;
                invoice.Invoice_Payment_link__c = invoicelink;
                update invoice;
                
                reqId = invoice.Case__c;
                    
                    Messaging.Inboundemail.BinaryAttachment  emailAttachement = new Messaging.Inboundemail.BinaryAttachment  ();
                    //Only handles one attachement for now
                    for (Messaging.Inboundemail.BinaryAttachment  bAttachment : email.binaryAttachments) {
                        emailAttachement = bAttachment;
                    }
                    String attName = emailAttachement.fileName;
                    blob filedata = emailAttachement.body;
                if( !( invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Swyfft')  && invoice.Case_Record_Type__c.equalsIgnoreCase('Engineering') )   &&
                       !( invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Southern Fidelity Insurance') 
                         && invoice.Case__r.Claim_Subcategory_Job_Type__c != null  && invoice.Case__r.Claim_Subcategory_Job_Type__c.equalsIgnoreCase('Invoke')  )  ) {
                    if( !( invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Olympus'))  ) {
                        sendEmail(attName,filedata,invoice.Case__c , invoice.Id  ); 
                    }
                    
                }
                    
                }
                
                
            
            
            
        }
        }
        catch( Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            ReqStatus = 'Error';      
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
        }
		history.Request_Id__c = reqId;
        history.Status__c = ReqStatus;
        history.API_Response__c = historyResponse;
        insert history;
        
        return result;
    }
    
    
    
    @future
    public static void sendEmail(String fileName, blob filedata, String caseId,String invoiceId )
    {
        // Define the email
        Id whatId = invoiceId;
        String recipient = null;
        String AccountPrimaryEmail = null;
        Case cs = [SELECT Id, CaseNumber,  AccountId,Service_Provider_Billing__r.Primary_Email_Address__c,Service_Provider_Billing__c,
                   Service_Provider_Billing__r.Pause_Invoice_Emails__c
                   FROM Case
                   WHERE id=:caseId]; 
        if( cs.Service_Provider_Billing__c != null ) {
            if( cs.Service_Provider_Billing__r.Primary_Email_Address__c != null)
            {
                AccountPrimaryEmail = cs.Service_Provider_Billing__r.Primary_Email_Address__c;
            }
            
            Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage(); 
            // Create the email attachment   
            list<Messaging.EmailFileAttachment> attachments = new list<Messaging.EmailFileAttachment>();
            
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName(fileName );
            efa.setBody( filedata );
            attachments.add(efa);
            
            
            // Here I am accessing current user email id to whom we are sending email
            String templateId = null;
            list<EmailTemplate> templates = [SELECT Id, Name, DeveloperName FROM EmailTemplate where name='Send Invoice Reminder Template'];
            if(templates.size()>0)
            {
                templateId = templates[0].Id;
            }
            List<OrgWideEmailAddress> lstEmailAddress=[select Id from OrgWideEmailAddress WHERE Address='invoices@hancockclaims.com'];
            emailToSend.setOrgWideEmailAddressId(lstEmailAddress[0].Id);
            recipient = label.PRN_FIle_listener; 
            if( recipient != null && recipient != ''  && templateId!= null)
            {
                if(AccountPrimaryEmail!= null && AccountPrimaryEmail != '')
                {
                    list<String> recipientList =  new list<String>();
                    if( AccountPrimaryEmail.contains(',') )
                    {
                        recipientList = AccountPrimaryEmail.split(',');
                    }else
                    {
                        recipientList.add(AccountPrimaryEmail);
                    }
                    emailToSend.setToAddresses(recipientList); 
                    System.debug('recipientList'+recipientList);
                }
                System.debug('recipient'+recipient);
                emailToSend.setTemplateId(templateId);
                emailToSend.setWhatId(whatId);
                emailToSend.setSaveAsActivity(false);
                emailToSend.setTargetObjectId(recipient); 
                emailToSend.setFileAttachments( attachments );
                
                
                Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {emailToSend});   
            }
        }
        
        
    }
    
    
}