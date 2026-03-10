public class CDSFileController {
    
    static string AuthenticationAddress = Label.CDSAuthenticationAddress;
    static string ApplicationName = 'ClaimsDistributionSystem';
    static string serviceAddress = Label.CDSServiceAddress;
    
    @AuraEnabled(cacheable=true)
    public static String getFiles(String  recordId)
    {
        System.debug('recordId'+recordId);
        String response = '';
        list<ContentDocumentLink> cdoclinks = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                               Visibility,ContentDocument.CreatedDate 
                                               FROM ContentDocumentLink 
                                               WHERE LinkedEntityId=:recordId];
        list<String> contentdocIds = new list<String>();
        for(ContentDocumentLink cdl :cdoclinks )
        {
            contentdocIds.add( cdl.ContentDocumentId );
        }
        list<ContentVersion> contVersions = [SELECT Id, Title, FileType,ContentDocumentId, FileExtension, FirstPublishLocationId, Priority__c,
                                             CreatedDate,ContentSize   FROM ContentVersion 
                                             WHERE ContentDocumentId in :contentdocIds ];
        if( contVersions.size()>0 )
        {
            response = JSON.serialize(contVersions);
            System.debug('response'+response);
        }
        
        return response;
        
    } 
    
    @AuraEnabled(cacheable=true)
    public static String getAccountName(String  recordId)
    {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('Case'))
        {
            list<Case> cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_CDS__c,Files_sent_on_email__c,Claim_Number__c,
                                Account_File_Listener__c,Record_Type_Name__c
                                FROM Case WHERE id=:recordId];
            System.debug('cases=>'+cases);
            if(cases.size()>0)
            {
                String response = JSON.serialize( cases[0] );
                return response;
            } 
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            list<Managed_Repair_Network__c> cases = [SELECT id,Name,Acount_Name__c,Claim__c,MFN__c,case__r.Files_sent_to_CDS__c,
                                                     case__r.Files_sent_on_email__c,case__r.Account_File_Listener__c
                                                     FROM Managed_Repair_Network__c WHERE id=:recordId];
            System.debug('cases=>'+cases);
            if(cases.size()>0)
            {
                String response = JSON.serialize( cases[0] );
                return response;
            }
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            list<Engineering__c> enggs = [SELECT id,case__c
                                          FROM Engineering__c WHERE id=:recordId];
            System.debug('enggs=>'+enggs);
            if(enggs.size()>0)
            {
                Engineering__c engineering = enggs[0];
                list<Case> cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_CDS__c,Files_sent_on_email__c,Claim_Number__c,
                                    Account_File_Listener__c,Record_Type_Name__c
                                    FROM Case WHERE id=:engineering.case__c];
                System.debug('cases=>'+cases);
                
                String response = JSON.serialize( cases[0] );
                return response;
            }
        }
        
        return null;
    }
    
    @AuraEnabled
    public static String updateFileIds(String  recordId,String contentId)
    {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        list<Case> cases =  new list<Case>();
        if(sObjName.equalsIgnoreCase('Case'))
        {
            cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_CDS__c
                     FROM Case WHERE id=:recordId];
            
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_CDS__c
                     FROM Case WHERE Managed_Repair_Network__c=:recordId];
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_CDS__c
                     FROM Case WHERE Engineering_Id__c=:recordId];
        }
        if(cases.size()>0)
        {
            Case cs = cases[0];  
            if(cs.Files_sent_to_CDS__c == null )
            {
                cs.Files_sent_to_CDS__c = ''; 
            }
            String Files_sent_to_CDS =  cs.Files_sent_to_CDS__c+ ','+contentId;
            if(Files_sent_to_CDS.length() <= 255)
            {
                cs.Files_sent_to_CDS__c = Files_sent_to_CDS;
                update cs;
            }
            
        }
        
        
        
        return 'success';
        
    }
    
    
    @AuraEnabled
    public static String sendEmail(String  recordId,list<String> contentIds)
    {
        Id caseId = recordId;
        Id whatId = recordId;
        ID myId = recordId;
        String recipient = null;
        String Account_File_Listener = null;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('Case'))
        {
            list<Case> cases = [SELECT Id, CaseNumber,  AccountId,Account_File_Listener__c
                                FROM Case
                                WHERE id=:recordId];
            if(cases.size()>0)
            {
                Account_File_Listener = cases[0].Account_File_Listener__c;
            }
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            list<Managed_Repair_Network__c> mrns = [SELECT Id, Name, Accounts__c,case__c,case__r.Account_File_Listener__c
                                                    FROM Managed_Repair_Network__c
                                                    WHERE id=:recordId];
            if(mrns.size()>0)
            {
                whatId =  mrns[0].case__c;
                Account_File_Listener = mrns[0].case__r.Account_File_Listener__c;
            }
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            list<Engineering__c> mrns = [SELECT Id, Name, case__c,case__r.Account_File_Listener__c
                                                    FROM Engineering__c
                                                    WHERE id=:recordId];
            if(mrns.size()>0)
            {
                whatId =  mrns[0].case__c;
                Account_File_Listener = mrns[0].case__r.Account_File_Listener__c;
            }
        }
        System.debug('recordId=>'+recordId); 
        System.debug('contentIds=>'+contentIds); 
        
        list<ContentVersion> contentVersions = [SELECT Id, Title, FileType, PublishStatus, VersionData, FileExtension FROM ContentVersion
                                                WHERE id in :contentIds];
        Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage(); 
        // Create the email attachment   
        list<Messaging.EmailFileAttachment> attachments = new list<Messaging.EmailFileAttachment>();
        for(ContentVersion  contVersion:contentVersions )
        {
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName(contVersion.Title+'.'+contVersion.FileExtension );
            efa.setBody( contVersion.VersionData );
            attachments.add(efa);
        }
        
        // Set the paramaters to the email object
        //emailToSend.setSubject( 'Test' );
        System.debug('subject'+'test');
        // Here I am accessing current user email id to whom we are sending email
        String templateId = null;
        list<EmailTemplate> templates = [SELECT Id, Name, DeveloperName FROM EmailTemplate where name='Vendor Multiple File Automation'];
        if(templates.size()>0)
        {
            templateId = templates[0].Id;
        }
        List<OrgWideEmailAddress> lstEmailAddress=[select Id from OrgWideEmailAddress WHERE Address='customercare@hancockclaims.com'];
        emailToSend.setOrgWideEmailAddressId(lstEmailAddress[0].Id);
        recipient = label.PRN_FIle_listener; 
        if( recipient != null && recipient != ''  && templateId!= null)
        {
            if(Account_File_Listener!= null && Account_File_Listener != '')
            {
                list<String> recipientList =  new list<String>{Account_File_Listener};
                    emailToSend.setToAddresses(recipientList); 
            }
            
            emailToSend.setTemplateId(templateId);
            emailToSend.setWhatId(whatId);
            emailToSend.setTargetObjectId(recipient); 
            //emailToSend.setCcAddresses(new String[] {'customercare@hancockclaims.com'});
            //emailToSend.setPlainTextBody( body );
            //emailToSend.setHtmlBody('test');
            // Attach file using setFileAttachments function
            emailToSend.setFileAttachments( attachments );
            // Sends the email
            // 
            
            Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {emailToSend});  
            list<Case> cases =  new list<Case>();
            if(sObjName.equalsIgnoreCase('Case'))
            {
                cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_on_email__c
                         FROM Case WHERE id=:recordId];
                
            }
            else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
            {
                cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_on_email__c
                         FROM Case WHERE Managed_Repair_Network__c=:recordId];
            }
            if(cases.size()>0)
            {
                String contentId = '';
                Case cs = cases[0];
                for(String str:contentIds)
                {
                    if( cs.Files_sent_on_email__c != null && cs.Files_sent_on_email__c.containsIgnoreCase(str) )
                    { }
                    else {  contentId = contentId + str+ ',';  }
                }
                
                if(cs.Files_sent_on_email__c == null )
                {
                    cs.Files_sent_on_email__c = ''; 
                }
                String Files_sent_on_email =  cs.Files_sent_on_email__c+ ','+contentId;
                Files_sent_on_email = Files_sent_on_email.replaceAll(',,', ',');
                if(Files_sent_on_email.length() <= 255)
                {
                    cs.Files_sent_on_email__c = Files_sent_on_email;
                    update cs;
                }
            }
            
            
        }
        return 'success';
    }
    
    
    @AuraEnabled(cacheable=true)
    public static String LogUserIn(){
        String username = 'mbayaa'; // TODO: Switch to custom label
        String password = '123456'; // TODO: Switch to custom label
        
        //Build the header, so that way the important information is sent over to the server
        String endPoint = AuthenticationAddress;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + username +':' + password));
        //set up the HTTP Client to connect to the authentication server
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        //set up the ServiceUser object to be returned upon successful login
        CDSWebService.ServiceUser user = new CDSWebService.ServiceUser();
        try{
            //Make the login attempt
            httpRes = http.send(httpReq);
            //If the login attempt was successful
            if(httpRes.getStatusCode() == 200){
                //fill the ServiceUser object with the information returned from the server
                user = (CDSWebService.ServiceUser) System.JSON.deserialize(httpRes.getBody(), CDSWebService.ServiceUser.class);
                // Encrypt the session token
                user.SessionToken = EncodingUtil.base64Encode(Blob.valueOf(user.SessionToken));
                return user.SessionToken;
            }
            //return error message on unsuccessful attempt to communicate with the CDS authentication server                
        }catch(System.Exception e){
            System.debug(httpRes.getBody());
            String errorMessage = 'Unexpected Error while communicating with CDS API. '
                +'Status '+httpRes.getStatus()+' and Status Code '+httpRes.getStatuscode();
            System.debug(errorMessage);
        }
        //return service user object
        return null;  
    }
    
    @AuraEnabled
    public static String fetchCDSFiles(String recordId) {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        Case cs =  new Case();
        if(sObjName.equalsIgnoreCase('Case')) {
             cs = [SELECT Id, CaseNumber, MFN__c, Case_Origins__c FROM Case WHERE Id = :recordId];
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            cs = [SELECT Id, CaseNumber, MFN__c, Case_Origins__c FROM Case
                  WHERE Managed_Repair_Network__c=:recordId];
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            cs = [SELECT Id, CaseNumber, MFN__c, Case_Origins__c FROM Case
                  WHERE Engineering_Id__c=:recordId];
        }
        String response = '';
        
        if( cs.Case_Origins__c!=null &&  cs.Case_Origins__c.containsIgnoreCase('cds') ) {
            if(  cs.MFN__c!=null &&   cs.MFN__c.containsIgnoreCase('-') ) {
                list<String> mfnList =  cs.MFN__c.split('-');
                String claimId = mfnList[0];
                String assignId = mfnList[1];
                CDSWebService.ServiceUser user = CDSWebService.LogUserIn();
                
                list<ContentVersion> files = [SELECT Id, Title, VersionData, Description, TextPreview, CreatedDate, pathonclient,
                                              Note_Creator__c, Priority__c, CreatedBy.Name, FirstPublishLocationId FROM ContentVersion
                                             WHERE FirstPublishLocationId=:cs.Id AND filetype!='SNOTE'];
                
                list<String> fileNames = new list<String>();
                for( ContentVersion  file : files  ) {
                    fileNames.add( file.pathonclient );
                }
                
                
                
                ContentVersion  FNOLFile = getFNOLDocFromCDS(cs.Id ,claimId , fileNames , user);
                ContentVersion   AssignmentFile   =  getAssignmentDocFromCDS(cs.Id ,assignId , fileNames , user);
                if( FNOLFile != null || AssignmentFile != null ) 
                {
                    
                    if( FNOLFile != null &&  !fileNames.contains( FNOLFile.PathOnClient ) ) {
                        
                        insert FNOLFile;
                    }
                    if( AssignmentFile != null &&  !fileNames.contains( AssignmentFile.PathOnClient ) ) {
                        insert AssignmentFile;
                    }
                    if( FNOLFile != null && fileNames.contains( FNOLFile.PathOnClient ) ) 
                    {
                        return 'file already exists';
                    }
                    else if( AssignmentFile != null &&  fileNames.contains( AssignmentFile.PathOnClient ) ) 
                    {
                        return 'file already exists';
                    }
                    else {
                        return 'success';
                    }
                    
                }
                else {
                    return 'no file';
                }
            }
            else
            {
                response = 'No Id available';
            }  
        }
        else
        {
            response = 'No CDS';
        }  
        
        return response;
        
    }
    
    
    public static ContentVersion getFNOLDocFromCDS(String CaseId,String claimId,list<String> fileNames,CDSWebService.ServiceUser user)
    {
        
        String credential = EncodingUtil.base64Encode(Blob.valueOf('ClaimsDistributionSystem' + ':' + user.LoginName +':' + user.SessionToken));
        
        String endPoint = serviceAddress + 'api/fnol/' + claimId;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endpoint);
        
        httpReq.setHeader('Authorization' , 'Basic '+credential);
        
        httpReq.setHeader('Accept', 'application/octet-stream');
        
        httpReq.setTimeout(60000); //change to 60 sec
        String fileName = '';
        If( ! Test.isRunningTest() ) {
            httpRes = http1.send(httpReq);
        }
        
        
        if( httpRes.getStatusCode() == 200 ){
            fileName = httpRes.getHeader('Content-Disposition');
            fileName = fileName.replace('attachment; filename=', '');
            fileName = fileName.replaceAll('"', '');
                ContentVersion FNOLFile = new ContentVersion();
                FNOLFile.PathOnClient = fileName;
                FNOLFile.IsMajorVersion = true;
                FNOLFile.firstpublishlocationId = CaseId;
                FNOLFile.VersionData  = httpRes.getBodyAsBlob();
                return FNOLFile;  
                        
        }
        else {
            return null;
        }
        
        
    }
    
    public static ContentVersion getAssignmentDocFromCDS(String CaseId,String assignId,list<String> fileNames,CDSWebService.ServiceUser user)
    {
        
        String credential = EncodingUtil.base64Encode(Blob.valueOf('ClaimsDistributionSystem' + ':' + user.LoginName +':' + user.SessionToken));
        
        String endPoint = serviceAddress + 'api/AssignmentDoc/' + assignId;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endpoint);
        
        httpReq.setHeader('Authorization' , 'Basic '+credential);
        
        httpReq.setHeader('Accept', 'application/octet-stream');
        
        httpReq.setTimeout(60000); //change to 60 sec
        String fileName = '';
        If( ! Test.isRunningTest() ) {
            httpRes = http1.send(httpReq);
        }
        
        
        if( httpRes.getStatusCode() == 200 ) {
            
            fileName = httpRes.getHeader('Content-Disposition');
            fileName = fileName.replace('attachment; filename=', '');
            fileName = fileName.replaceAll('"', '');
            ContentVersion AssignmentFile = new ContentVersion();
            AssignmentFile.PathOnClient = fileName;
            AssignmentFile.IsMajorVersion = true;
            AssignmentFile.firstpublishlocationId = CaseId;
            AssignmentFile.VersionData  = httpRes.getBodyAsBlob();
            return AssignmentFile; 
            
            
        }
        else {
            return null;
        }
        
        
    }
    
   
    
    
    
}