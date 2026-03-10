public with sharing class XFPExportToOneDrive implements Database.batchable<sObject>,Database.Stateful,Database.AllowsCallouts{
  Set<Id> uploadIdSet;
    String objName;
    String parent;
    String accessToken;
    ManageFolderValues values = new manageFolderValues();
    
  public XFPExportToOneDrive(Set<Id> recIdSet,String objName,String parent){
        this.uploadIdSet = recIdSet;
        this.objName = objName;
        this.parent = parent;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query;
        String snote='SNOTE';
        if(objName.equalsIgnoreCase('Attachment')){
            query = 'SELECT Id,BodyLength FROM Attachment WHERE Id IN :uploadIdSet AND BodyLength > 200 AND BodyLength < 10000000 ';
        }else if(objName.equalsIgnoreCase('ContentVersion')){
           query = 'SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id IN :uploadIdSet';
        }  
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<sobject> recordList){
        if(recordList.size() > 0){
            System.debug('---Aatachment-----'+recordList[0]);
            values = getCustomSetting(parent);
            accessToken =  accessToken == null ? XFILES.XfileUploadComponentController.getAccessTokenUsingRefreshToken(values.providerId) : accessToken;
            //accessToken = XFILES.XfilesExportController.getOneDriveAccessToken(values.providerId);
            processFilesAndAttachmentsForOneDrive(recordList);
        }
    }
    
    public void finish(Database.BatchableContext BC){
     /*   String userName = UserInfo.getUserName();
        User activeUser = [Select Email From User where Username = : userName limit 1];
        String userEmail = activeUser.Email;
        String[] mailAddress;
        if((String)(XFILES__xFiles_custom_setting__c.getOrgDefaults().get('XFILES__Admin_Mail_Address__c')) != null){
            mailAddress = new String[]{(String)(XFILES__xFiles_custom_setting__c.getOrgDefaults().get('XFILES__Admin_Mail_Address__c'))};
         }else{
             mailAddress = new String[]{userEmail};            
         }
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        // Use the
        AsyncApexJob a = [Select a.TotalJobItems, a.Status, a.NumberOfErrors,
                          a.JobType, a.JobItemsProcessed, a.ExtendedStatus, a.CreatedById,
                          a.CompletedDate From AsyncApexJob a WHERE id = :BC.getJobId()];
        
        // below code will send an email to User about the status
        String[] email = new String[]{'shrilakshmi.s@ceptes.com'};
        mail.setToAddresses(mailAddress);
        mail.setSenderDisplayName('Apex Batch Processing Module');
        mail.setSubject('Batch Processing '+a.Status);
        mail.setPlainTextBody('The Batch Apex job processed '+ a.TotalJobItems+'batches with '+a.NumberOfErrors+'failures '+'Job Itemprocessed are '+a.JobItemsProcessed+' The status - '+a.ExtendedStatus);
        Messaging.sendEmail(new Messaging.Singleemailmessage [] {mail});*/
    }
    
    public void processFilesAndAttachmentsForOneDrive(List<sObject> recordList){
        String files,fileId;
        String Host = System.URL.getSalesforceBaseURL().getHost();
        Map<Id, ContentDocumentLink> docAndDocLinkMap = new  Map<Id, ContentDocumentLink>();
        if(objName.equalsIgnoreCase('ContentVersion')){
            String keyPrefix = Schema.getGlobalDescribe().get(parent).getDescribe().getKeyPrefix();
            System.debug('keyPrefix----'+keyPrefix);
            Set<Id> contentDocIdSet = new   Set<Id>();
            for(sObject sObjectRec: recordList){
                ContentVersion cv = (ContentVersion)sObjectRec;
                if(cv.ContentDocumentId != null){
                    contentDocIdSet.add(cv.ContentDocumentId);      
                }                       
            } 
            for(ContentDocumentLink cdLink : [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocumentId, Visibility FROM ContentDocumentLink WHERE ContentDocumentId IN :contentDocIdSet ORDER BY SystemModstamp DESC]){
                if(String.valueOf(cdLink.LinkedEntityId).startsWith(keyPrefix) ){ 
                    docAndDocLinkMap.put(cdLink.ContentDocumentId, cdLink);
                }
            }
        }
        for(sObject  sObjectRec : recordList){
            if(objName.equalsIgnoreCase('Attachment')){
                Attachment attch;
                try{
                    attch = [SELECT Id, Name, ParentId,OwnerId, Body, BodyLength,ContentType FROM Attachment WHERE Id =: sObjectRec.Id LIMIT 1];
                }
                catch(Exception e){
                    System.debug('--------exception----'+e.getMessage());
                }
                //Attachment attch = [SELECT Id, Name, ParentId,OwnerId, Body, BodyLength,ContentType FROM Attachment WHERE Id =: sObjectRec.Id LIMIT 1];
                if(attch.ContentType ==null){
                   String filename=attch.Name;
                    if(filename.contains('.')){
                    attch.ContentType=checkextensionvalidornot(fileName.substringAfterLast('.'));
                    }
                }
                if(attch != null && attch.ContentType !=null){
                    String folderId = getOneDriveParentFolderId(attch.ParentId);
                    String fileName =  getFileName(attch.ContentType, attch.Name);
                    String attachmentName =fileName.replaceAll('[\\\\|*?"<>:]',' ');
                    attachmentName=attachmentName.trim();
                   // String attachmentName =  fileName.replaceAll('[^a-zA-Z0-9\\s+.&,@$_-]', ' ');
                    String encodedString = EncodingUtil.urlEncode(folderId+'/'+attachmentName,'UTF-8').replaceAll('\\+','%20');
                    String body = '{"item":{"@microsoft.graph.conflictBehavior": "rename"}}';
                    HttpResponse resp = uploadFiles(attch, body, encodedString, attch.BodyLength);
                    if(test.isRunningTest()){
                        resp.setBody('{"@odata.context":"https://graph.microsoft.com/v1.0/$metadata#microsoft.graph.uploadSession","expirationDateTime":"2020-06-17T13:37:25.383Z","id":"eyJSZXNvdXJjZUlEIjoiQ0FEND"}');
                        resp.setStatusCode(201);
                        resp.setStatus('OK');  
                    }
                    if(resp != null && resp.getStatusCode() == 201){
                        String responseBody = resp.getBody();
                        Map<String,object> result = (Map<String, Object>)JSON.deserializeUntyped(responseBody);
                        fileId = String.valueOf(result.get('id'));
                        files = '{"Provider":"'+values.providerId+'","Host":"'+Host+'","Decription":"","RemotePath":"null","parentId":"'+attch.ParentId+'","files":{"FileName":"'+attch.Name+'","ownerId":"'+attch.OwnerId+'","relatedType":"Attachment","source":"","parentid":"'+attch.parentId+'","relatedId":"'+ attch.Id +'","FileSize":"'+attch.BodyLength+'","ContentType":"'+attch.ContentType +'","RemotePath":"","etag":"'+fileId+'"}}';
                    }
                }
            }else if(objName.equalsIgnoreCase('ContentVersion')){
                ContentVersion cv = [SELECT Id, ContentDocumentId, PathOnClient, Title, FileType, FileExtension, VersionData, ContentSize,OwnerId FROM ContentVersion WHERE Id =: sObjectRec.Id LIMIT 1];
                ContentDocumentLink cdLink = docAndDocLinkMap.get(cv.ContentDocumentId);
                System.debug('parentid---'+cdLink.LinkedEntityId);
                String folderId = getOneDriveParentFolderId(cdLink.LinkedEntityId);
                String contentVersionName =cv.PathOnClient.replaceAll('[\\\\|*?"<>:]',' ');
                contentVersionName=contentVersionName.trim();
              //  String contentVersionName = cv.PathOnClient.replaceAll('[^a-zA-Z0-9\\s+.&,@$_-]', ' ');
                String encodedString = EncodingUtil.urlEncode(folderId+'/'+contentVersionName,'UTF-8').replaceAll('\\+','%20');
                String body = '{"item":{"@microsoft.graph.conflictBehavior": "rename"}}';
                HttpResponse resp = uploadFiles(cv, body, encodedString, cv.ContentSize);
                if(test.isRunningTest()){
                    resp.setBody('{"@odata.context":"https://graph.microsoft.com/v1.0/$metadata#microsoft.graph.uploadSession","expirationDateTime":"2020-06-17T13:37:25.383Z","id":"eyJSZXNvdXJjZUlEIjoiQ0FEND"}');
                    resp.setStatusCode(201);
                    resp.setStatus('OK');  
                }
                if(resp != null && resp.getStatusCode() == 201){
                    String responseBody = resp.getBody();
                    Map<String,object> result = (Map<String, Object>)JSON.deserializeUntyped(responseBody);
                    fileId = String.valueOf(result.get('id'));
                    files = '{"Provider":"'+values.providerId+'","Host":"'+Host+'","Decription":"","RemotePath":"null","parentId":"'+cdLink.LinkedEntityId+'","files":{"FileName":"'+cv.PathOnClient+'","ownerId":"'+cv.OwnerId+'","relatedType":"ContentVersion","source":"","parentid":"'+cdLink.LinkedEntityId+'","relatedId":"'+ cv.Id +'","FileSize":"'+cv.ContentSize+'","ContentType":"'+cv.FileType +'","RemotePath":"","etag":"'+fileId+'"}}';
                }
            }
        }
        if(String.isNotBlank(files)){
            XFILES.XfilesExportController.updateExternalContent(files);
        }
    }
    
    public static manageFolderValues getCustomSetting(String objAPI){
        ManageFolderValues values = new manageFolderValues();
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh = XFILES__Xfile_Manage_Folder_Hierarchy__c.getAll().get(objAPI);
        if(xmfh !=null){
            values.providerId = xmfh.XFILES__Provider_Id__c;
            values.folderReferenceName = xmfh.XFILES__Folder_Reference_Field_API_Name__c;
            values.folderStructure = xmfh.XFILES__Folder_Structure__c;
            values.providerType = xmfh.XFILES__Provider_Type__c;
        }
        return values;
    }
    
    public class ManageFolderValues{
        public String providerId;
        public String folderReferenceName;
        public Boolean folderStructure;
        public String providerType;
    }
    
    public HttpResponse uploadFiles(sObject obj, String body, String encodedString, Integer fileSize){
        
        HttpResponse resp = new HttpResponse();
        /*if(fileSize < 3145728){
            body = '{"item":{"@microsoft.graph.conflictBehavior": "rename"}}';
            Http http = new Http();    
            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://graph.microsoft.com/v1.0/me/drive/root:/'+encodedString+':/content');
            req.setMethod('PUT');
            req.setHeader('Accept','*\/*');
            req.setHeader('Authorization','Bearer '+ accessToken);
            req.setBody(body);
            if(objName == 'Attachment'){
                Attachment attch = (Attachment) obj;
                req.setBodyAsBlob(attch.Body);
            }
            else if(objName == 'ContentVersion'){
                ContentVersion cv = (ContentVersion)obj;
                req.setBodyAsBlob(cv.VersionData);
            }
            req.setHeader('Content-Length', String.valueOf(fileSize));
            if(!test.isRunningTest()){
                resp = http.send(req);
            }else{
                resp.setBody('{"@odata.context":"https://graph.microsoft.com/v1.0/$metadata#microsoft.graph.uploadSession","expirationDateTime":"2020-06-17T13:37:25.383Z","uploadUrl":"https://api.onedrive.com/rup/cad45a83efaf9399/eyJSZXNvdXJjZUlEIjoiQ0FEND"}');
                resp.setStatusCode(200);
                resp.setStatus('OK');  
            }
            if(resp != null && resp.getStatusCode() == 401){
                    accessToken = XFILES.XfilesExportController.getOneDriveAccessToken(values.providerId);
                    resp = uploadFiles(obj, body, encodedString, fileSize);
            }
        }else{*/
            Integer chunkSize = fileSize;
            String folderId;
            Integer chunkStart = 0;
            Integer chunkEnd = fileSize;
            Http http = new Http();    
            HttpRequest req = new HttpRequest();
            HttpResponse resp1 = new HttpResponse();
            req.setEndpoint('https://graph.microsoft.com/v1.0/me/drive/root:/'+encodedString+':/createUploadSession');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept','*/*');
            req.setHeader('Authorization','Bearer '+ accessToken);
            req.setTimeout(120000);
            req.setBody(body);
            req.setHeader('Content-Length', String.valueOf(fileSize));
            if(!test.isRunningTest()){
                resp1 = http.send(req);
            }else{
                resp1.setBody('{"@odata.context":"https://graph.microsoft.com/v1.0/$metadata#microsoft.graph.uploadSession","expirationDateTime":"2020-06-17T13:37:25.383Z","uploadUrl":"https://api.onedrive.com/rup/cad45a83efaf9399/eyJSZXNvdXJjZUlEIjoiQ0FEND"}');
                resp1.setStatusCode(200);
                resp1.setStatus('OK');  
            }  
            String responseBody='';
            if(resp1.getStatusCode() == 200){
                responseBody = resp1.getBody();
                Map<String,object> result = (Map<String, Object>)JSON.deserializeUntyped(responseBody);
                String uploadurl = (String)result.get('uploadUrl');
                resp = chunkupload(obj,fileSize,chunkSize, chunkStart, chunkEnd, uploadUrl, accessToken ,folderId);
            }else if(resp != null && resp.getStatusCode() == 401){
                    accessToken = XFILES.XfilesExportController.getOneDriveAccessToken(values.providerId);
                    resp = uploadFiles(obj, body, encodedString, fileSize);
            }
        //}
        return resp;
    }
    
    public HttpResponse chunkupload(sObject sobj,Integer fileSize,Integer chunkSize, Integer chunkStart, Integer chunkEnd, String uploadUrl, String accessToken ,String oneFid){
        String fileId;
        chunkStart = chunkStart!=null ? chunkStart : 0;
        chunkSize = chunkSize!=null ? chunkSize : 9830400;
        chunkEnd = chunkEnd!=null ? chunkEnd : chunkSize;
        String objName =getObjectName(sobj.Id);
        Http http = new Http();    
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        req.setEndpoint(uploadUrl);
        req.setMethod('PUT');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept','*/*');
        req.setHeader('Authorization','Bearer '+ accessToken);
        req.setTimeout(120000);
        if(objName == 'Attachment'){
            Attachment attch = (Attachment) sobj;
            req.setBodyAsBlob(attch.Body);
        }
        else if(objName == 'ContentVersion'){
            ContentVersion cv = (ContentVersion)sobj;
            req.setBodyAsBlob(cv.VersionData);
        }
        req.setHeader('Content-Length', String.valueOf(chunkSize));
        req.setHeader('Content-Range', 'bytes ' + chunkStart + '-' + (chunkEnd-1) + '/' + fileSize);
        try{
            if(!test.isRunningTest()){
                resp = http.send(req);
            }else{
                resp.setBody('{"eTag":"aQ0FENDVBODNFRkFGOTM5OSE2MTQ2LjA","id":"CAD45A83EFAF9399!6146","lastModifiedDateTime":"2020-06-10T13:37:35.877Z","name":"1008-Article Text-4742-1-10-20131007 (2).pdf"}');
                resp.setStatusCode(201);
                resp.setStatus('OK');  
            }  
        }catch(Exception e){
            System.debug('File could not processed due to : '+e.getMessage());
        }        return resp;
    }
    
    public String getOneDriveParentFolderId(String recordId){
        
        String folderPath = '', rootFolder, qString, recName;
        Sobject obj;
        String objectAPI = getObjectName(recordId); 
        String nmField = getNameField(objectAPI);
        ManageFolderValues values = new manageFolderValues();
        values = getCustomSetting(objectAPI);
        if(values != null){
            if(values.providerType == 'OneDrive' && !String.isBlank(values.providerId)){
                try{
                    XFILES__Cloud_Storage_Provider__c cs = [SELECT Id, XFILES__Root_Folder_Name__c, XFILES__GDrive_Root_Folder_Id__c FROM XFILES__Cloud_Storage_Provider__c WHERE Id =: values.providerId];
                    rootFolder = cs.XFILES__Root_Folder_Name__c;
                    if(String.isBlank(values.folderReferenceName)){
                        qString = 'SELECT Id,'+nmField+' FROM '+objectAPI+' WHERE Id = :recordId All Rows';
                    }else{
                        qString = 'SELECT Id, '+nmField+','+values.folderReferenceName+' FROM '+objectAPI+' WHERE Id =:recordId All Rows';
                    }
                    obj = Database.query(qString);
                }catch(Exception e){
                    e.getMessage();
                }
                if(obj != null){
                    if(String.isBlank(values.folderReferenceName) || String.isBlank(String.valueOf(obj.get(values.folderReferenceName)))){
                        recName =  String.valueOf(obj.get(nmField))+' '+Id.valueOf(recordId);
                    }else{
                        recName = String.valueOf(obj.get(values.folderReferenceName));
                    }
                    
                    if(recName.containsIgnoreCase('/') && values.folderStructure == true){
                        folderPath = rootFolder+'/'+recName;
                    }else if(!recName.containsIgnoreCase('/') && values.folderStructure == true){
                        folderPath = rootFolder+'/'+recName;
                    }else{
                        folderPath = rootFolder+'/'+objectAPI+'/'+recName;
                    }
                }
            }
        }
        return folderPath.trim();
    }
    
    public static String getNameField(String objNm){
        return (objNm == 'Contact' || objNm == 'Lead') 
            ? 'LastName' 
            : (objNm == 'Case' 
               ? 'CaseNumber' 
               : (objNm == 'Task' || objNm == 'Event'
                  ? 'Subject' 
                  : (objNm == 'Contract' 
                     ? 'ContractNumber'
                     : (objNm == 'EmailMessage'
                        ? 'ParentId'
                        : (objNm == 'Order'
                           ? 'OrderNumber'
                           : 'Name')))));
                               }
    
    public static String getObjectName(String recId){
        return String.valueOf(Id.valueOf(recId).getSobjectType());
    }
    private String getFileName(String fileType, String fileName){
        if(!fileName.contains('.')){
            if(fileType!=null){
                String fileExtension = getFileExtension(fileType);
                if(fileExtension!=null && fileExtension != ''){
                    fileName = fileName+fileExtension;
                }
            }
        }
        return fileName;
    }
    
    private String getFileExtension(String fileType){
        Map<String,String> fileExtensions = new Map<String,String>{'application/pdf'=>'.pdf','application/zip'=>'.zip','image/svg+xml'=>'.svg','application/rtf' => '.rtf','image/tiff'=>'.tiff','image/jpeg'=>'.jpeg', 'image/jpg'=>'.jpg','image/gif'=>'.gif','image/png' =>'.png','text/csv' =>'.csv','application/vnd.ms-excel'=> '.xls','text/plain'=>'.txt','application/vnd.openxmlformats-officedocument.wordprocessingml.document'=>'.docx','application/VND.OPENXMLFORMATS-OFFICEDOCUMENT.WORDPROCESSINGML.DOCUMENT' => '.docx','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' => '.xlsx','application/msword' => '.doc','application/vnd.ms-powerpoint'=>'.ppt','application/vnd.openxmlformats-officedocument.presentationml.presentation'=>'.ppt'};
            String ext = fileExtensions.get(fileType);
        if(ext!= null){
            return ext;
        }else{
            return '';
        }
    }
     private String checkextensionvalidornot(String fileType) {
       Map<String,String> fileExtensions = new Map<String,String>{'pdf'=>'pdf','zip'=>'zip','svg'=>'svg','rtf' => 'rtf','tiff'=>'tiff','jpeg'=>'jpeg', 'jpg'=>'jpg','gif'=>'gif','png' =>'png','csv' =>'csv','xls'=> 'xls','txt'=>'txt','docx'=>'docx','.docx' => 'docx','xlsx' => 'xlsx','doc' => 'doc','ppt'=>'ppt','ppt'=>'ppt','PDF'=>'PDF'};
       String ext = fileExtensions.get(fileType);
       return ext;    
    }
}