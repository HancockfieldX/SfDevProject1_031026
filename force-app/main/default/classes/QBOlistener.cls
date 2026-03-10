Global class QBOlistener implements Messaging.InboundEmailHandler{
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        String emailBody = email.plainTextBody; 
        String emailSubject = email.subject;
        
        
        // Get Invoice Number
        if( emailSubject.contains(' ') )
        {
            list<String>  subs = emailSubject.split(' ');
            if(subs.size()>0)
            {
                String invoiceNumber = 'Invoice '+subs[subs.size()-1];
                list<Invoices__c> invoices = [SELECT Id, Name, Invoice_Status__c, QB_Invoice_Id__c,case__c,Account_Name__c,Case_Record_Type__c,
                                                Case__r.Claim_Subcategory_Job_Type__c     FROM Invoices__c
                                              WHERE Name =:invoiceNumber];
                System.debug('invoices'+invoices);
                if(invoices.size()>0)
                {
                    Invoices__c invoice =  invoices[0];
                    Messaging.Inboundemail.BinaryAttachment  emailAttachement = new Messaging.Inboundemail.BinaryAttachment  ();
                    //Only handles one attachement for now
                    for (Messaging.Inboundemail.BinaryAttachment  bAttachment : email.binaryAttachments) {
                        emailAttachement = bAttachment;
                    }
                    String attName = emailAttachement.fileName;
                    ContentVersion contVersion = new ContentVersion();
                    contVersion.Title = attName;
                    contVersion.VersionData = emailAttachement.body;
                    contVersion.PathOnClient = attName;
                    contVersion.FirstPublishLocationId = invoice.case__c;
                    insert contVersion;
                    
                    invoice.Email_File_Id__c = contVersion.Id;
                    update invoice;
                    if( invoice.Invoice_Status__c != null && (! invoice.Invoice_Status__c.equalsIgnoreCase('Paid')) &&
                       !(invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Southern Fidelity Insurance') 
                         && invoice.Case__r.Claim_Subcategory_Job_Type__c != null  && invoice.Case__r.Claim_Subcategory_Job_Type__c.equalsIgnoreCase('Invoke')  ) 
                      && !( invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Swyfft')  && invoice.Case_Record_Type__c.equalsIgnoreCase('Engineering') )) {
                       QBOlistener.sendEmail(attName,emailAttachement.body,invoice.case__c,invoice.Id); 
                    }
                    
                }
            }
        }
        
        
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
        if( cs.Service_Provider_Billing__c != null && cs.Service_Provider_Billing__r.Pause_Invoice_Emails__c != true ) {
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
            list<EmailTemplate> templates = [SELECT Id, Name, DeveloperName FROM EmailTemplate where name='Send Invoice Template'];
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
                emailToSend.setTargetObjectId(recipient); 
                emailToSend.setFileAttachments( attachments );
                
                
                Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {emailToSend});   
            }
        }
        
        
    }
    
    
}