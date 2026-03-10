global class SendEmailCustom {
    
    @InvocableMethod(label='Send Email Custom' description='Pass param and send email using apex' )
    global static void invokeService(List<ActionRequest> requests)
    {
        if (requests.size()>0)
        {
            
            System.debug('requests'+requests);
            list<Messaging.SingleEmailMessage> emailsList = new list<Messaging.SingleEmailMessage>();
            for(ActionRequest request : requests )
            {
                System.debug('request'+request);
                String AttachmentIds = request.AttachmentIds;
                String OrgEmailAddress = request.OrgWideEmailAddress;
                String WhoID = request.WhoID;
                String RelatedToID = request.RelatedToID;
                String Email_Template_Unique_Name = request.Email_Template_Unique_Name;
                String ccAddresses = request.ccAddresses;
                String toAddresses = request.toAddresses;
                
                if(  WhoID != null && WhoID != '' )
                {
                    
                    
                    String templateId = null;
                    list<EmailTemplate> templates = [SELECT Id, Name, DeveloperName FROM EmailTemplate where name=:Email_Template_Unique_Name];
                    if(templates.size()>0)
                    {
                        templateId = templates[0].Id;
                    }
                    Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage(); 
                    if( AttachmentIds != null && AttachmentIds != '' )
                    {
                        list<String> fileIds = AttachmentIds.split(',');
                        list<ContentVersion> files = [SELECT Id, Title,PathOnClient, VersionData,ContentDocumentId FROM ContentVersion
                                                      WHERE ContentDocumentId  in :fileIds];
                        list<Messaging.EmailFileAttachment> attachments = new list<Messaging.EmailFileAttachment>();
                        for(ContentVersion file:files)
                        {
                            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                            efa.setFileName(file.PathOnClient );
                            efa.setBody( file.VersionData );
                            attachments.add(efa);
                            
                        }
                        
                        emailToSend.setFileAttachments( attachments );
                    }
                    
                    
                    
                    
                    // Create the email attachment   
                    
                    
                    
                    if( toAddresses!= null && toAddresses!= '' && toAddresses.length() > 4){
                        toAddresses = toAddresses.replaceAll(',,,',',');
                        toAddresses = toAddresses.replaceAll(',,',',');
                        toAddresses = toAddresses.removeStart(',');
                        toAddresses = toAddresses.removeEnd(',');
                        toAddresses = toAddresses.replaceAll(' ','');
                        emailToSend.setToAddresses(toAddresses.split(','));  
                    }
                    
                    
                    if( ccAddresses!= null && ccAddresses!= '' && ccAddresses.length() > 4){
                        ccAddresses = ccAddresses.replaceAll(',,,',',');
                        ccAddresses = ccAddresses.replaceAll(',,',',');
                        ccAddresses = ccAddresses.removeStart(',');
                        ccAddresses = ccAddresses.removeEnd(',');
                        ccAddresses = ccAddresses.replaceAll(' ','');
                        emailToSend.setCcAddresses(ccAddresses.split(',')); 
                    }
                    
                    
                    List<OrgWideEmailAddress> lstEmailAddress=[select Id from OrgWideEmailAddress WHERE Address=:OrgEmailAddress];
                    emailToSend.setOrgWideEmailAddressId(lstEmailAddress[0].Id);
                    
                    emailToSend.setTemplateId(templateId);
                    emailToSend.setWhatId(RelatedToID);
                    emailToSend.setTargetObjectId(WhoID); 
                    emailToSend.setSaveAsActivity(true);
                    
                    emailsList.add(emailToSend);
                    
                }
                Messaging.SendEmailResult [] r = Messaging.sendEmail(emailsList); 
            }
            
            
            
            
        }
    }
    global class ActionRequest
    {
        @InvocableVariable( label='Attachment Ids (if multiple use , to saperate) ' )
        public String AttachmentIds;
        
        @InvocableVariable(required = true label='OrgWideEmailAddress')
        public String OrgWideEmailAddress;
        
        @InvocableVariable(required = true label='Contact/Lead ID')
        public String WhoID;
        
        @InvocableVariable(required = true label='Related To ID')
        public String RelatedToID;
        
        @InvocableVariable(required = true label='Email Template Unique Name')
        public String Email_Template_Unique_Name;
        
        @InvocableVariable( label='ccAddresses')
        public String ccAddresses;
        
        @InvocableVariable( label='toAddresses')
        public String toAddresses;
        
        
    }
}