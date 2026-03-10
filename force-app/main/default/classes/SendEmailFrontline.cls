global class SendEmailFrontline {
    
    @InvocableMethod(label='Send Email Frontline' description='Pass param and send email using apex' )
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
                String toAddresses = request.toAddresses;
                String ccAddresses = request.ccAddresses;
                
                if(  WhoID != null && WhoID != '' )
                {
                    
                    String templateId = null;
                    list<EmailTemplate> templates = [SELECT Id, Name, DeveloperName FROM EmailTemplate where name=:Email_Template_Unique_Name];
                    if(templates.size()>0)
                    {
                        templateId = templates[0].Id;
                    }
                    
                    
                    Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage(); 
                    // Create the email attachment   
                    list<Messaging.EmailFileAttachment> attachments = new list<Messaging.EmailFileAttachment>();
                    
                    Set<String> emailTemplateids = new Set<String>();
                    Set<String> caseIds = new Set<String>();
                    Map<String,String> mapOfCases = new Map<String,String>();
                    emailTemplateids.add(templateId);
                    caseIds.add(RelatedToID);
                    mapOfCases.put( RelatedToID , templateId ); 
                    Map<String,FlowEmailHelper.Results> mapOfResults = FlowEmailHelper.getEmailBody1(emailTemplateids,caseIds,mapOfCases);
                    FlowEmailHelper.Results response =  mapOfResults.get(RelatedToID);
                    String html = response.emailBody;
                    html = html.replaceAll('style="font-size:medium"', 'style="font-size:14px;"');
                    html = html.replaceAll('style="max-width: 1644.4499999999998px"', 'style="style="max-width: 500px"');
                    
                    System.debug('html=>'+html);
                    //Blob body = Blob.toPdf(html);
                    
                    if( AttachmentIds != null && AttachmentIds!='' ) {
                        list<String> fileIds = AttachmentIds.split(',');
                        list<ContentVersion> files = [SELECT Id, Title,PathOnClient, VersionData,ContentDocumentId FROM ContentVersion
                                                      WHERE ContentDocumentId  in :fileIds];
                        
                        for(ContentVersion file:files)
                        {
                            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                            efa.setFileName(file.PathOnClient );
                            efa.setBody( file.VersionData );
                            attachments.add(efa);
                        }
                    }
                    
                    
                    /*Messaging.EmailFileAttachment efa1 = new Messaging.EmailFileAttachment();
                    efa1.setFileName('Email Body.pdf' );
                    efa1.setBody( body );
                    attachments.add(efa1);
                    */
                    
                    if( ccAddresses!= null && ccAddresses!= '' && ccAddresses.length() > 4){
                        ccAddresses = ccAddresses.replaceAll(',,,',',');
                        ccAddresses = ccAddresses.replaceAll(',,',',');
                        ccAddresses = ccAddresses.removeStart(',');
                        ccAddresses = ccAddresses.removeEnd(',');
                        ccAddresses = ccAddresses.replaceAll(' ','');
                        emailToSend.setCcAddresses(ccAddresses.split(',')); 
                    }
                    
                    if( toAddresses!= null && toAddresses!= '' && toAddresses.length() > 4){
                        toAddresses = toAddresses.replaceAll(',,,',',');
                        toAddresses = toAddresses.replaceAll(',,',',');
                        toAddresses = toAddresses.removeStart(',');
                        toAddresses = toAddresses.removeEnd(',');
                        toAddresses = toAddresses.replaceAll(' ','');
                        emailToSend.setToAddresses(toAddresses.split(',')); 
                    }
                    
                    List<OrgWideEmailAddress> lstEmailAddress=[select Id from OrgWideEmailAddress WHERE Address=:OrgEmailAddress];
                    emailToSend.setOrgWideEmailAddressId(lstEmailAddress[0].Id);
                    
                    emailToSend.setTemplateId(templateId);
                    emailToSend.setWhatId(RelatedToID);
                    emailToSend.setTargetObjectId(WhoID); 
                    if(attachments.size() > 0){
                    	emailToSend.setFileAttachments( attachments );
                    }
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
        
        @InvocableVariable( label='Contact/Lead ID')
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