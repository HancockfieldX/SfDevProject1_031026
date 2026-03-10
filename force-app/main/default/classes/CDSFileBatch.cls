global class CDSFileBatch  implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    global List<Case>  start(Database.BatchableContext BC) {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        list<Case> cases = [SELECT Id, CaseNumber, Files_sent_to_CDS__c, PRN_Claim_Status__c, RecordTypeId,Claim_Job_type__c,Underwriting_Company__c,
                            PRN_Job_Completed__c,MFN__c FROM Case where PRN_Claim_Status__c != 'Closed'  AND PRN_Claim_Status__c != 'Awaiting Payment'   
                            AND PRN_Claim_Status__c != 'Ready to Pay'  AND Invoice_Count__c > 0 
                            AND PRN_Job_Completed__c = false AND mfn__c!= null  AND Claim_Job_type__c != 'ALE' 
                            AND Account.Name = 'Southern Fidelity Insurance' 
                            AND RecordTypeId=:mrnRecordTypeId];
        System.debug('cases'+cases);
        list<Id> caseIds  = new list<Id>();
        Set<Id> caseIds2  = new Set<Id>();
        list<Id> contDocIds  = new list<Id>();
        list<String> fileIds  = new list<String>();
        for(Case cs : cases)
        {
            caseIds.add( cs.Id );
            if(  cs.Files_sent_to_CDS__c != null && cs.Files_sent_to_CDS__c != '' )
            {
                fileIds.addAll( cs.Files_sent_to_CDS__c.split(',') );
            }
        }
        System.debug('fileIds=>'+fileIds.size());
        System.debug('fileIds=>'+fileIds);
        list<ContentDocumentLink> cdoclinks = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                               Visibility,ContentDocument.CreatedDate 
                                               FROM ContentDocumentLink 
                                               WHERE LinkedEntityId in :caseIds ];
        list<String> contentdocIds = new list<String>();
        for(ContentDocumentLink cdl :cdoclinks )
        {
            contentdocIds.add( cdl.ContentDocumentId );
        }
        list<ContentVersion> contVersions = [SELECT Id, Title, FileType,ContentDocumentId, FileExtension, FirstPublishLocationId, Priority__c,
                                             CreatedDate,ContentSize   FROM ContentVersion 
                                             WHERE ContentDocumentId in :contentdocIds AND Title like '%Invoice%'  
                                             AND FileType='PDF' AND Id not in :fileIds  AND File_Sent_to_CDS__c=false];
        for(ContentVersion contVersion :contVersions )
        {
            contDocIds.add( contVersion.ContentDocumentId );
        }
        System.debug('contDocIds=>'+contDocIds.size());
        list<ContentDocumentLink> cdoclinks2 = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                                Visibility,ContentDocument.CreatedDate 
                                                FROM ContentDocumentLink 
                                                WHERE ContentDocumentId in :contDocIds];
        
        for(ContentDocumentLink cdl :cdoclinks2 )
        {
            caseIds2.add( cdl.LinkedEntityId );
        }
        list<Case> cases2 = [SELECT Id, CaseNumber, Files_sent_to_CDS__c,Claim__c, PRN_Claim_Status__c, RecordTypeId,Service_Provider__r.Name,Full_Invoice_Information__c,
                             Policyholder_Owner_Name__c,Type_of_Loss__c,Insured_s_Estimate_Amount__c,Estimate_Amount__c,Claim_Job_type__c,Underwriting_Company__c,
                             PRN_Job_Completed__c,MFN__c FROM Case where  Id in :caseIds2];
        return  cases2;
    }
    
    global void execute(Database.BatchableContext BC, List<Case> caseList) 
    {
        if( caseList.size() > 0 )
        {
            Case cs = caseList[0];
            if(cs.mfn__c != null && cs.MFN__c.contains('-'))
            {
                
                list<String> fileIds  = new list<String>();
                if( cs.Files_sent_to_CDS__c != null &&  cs.Files_sent_to_CDS__c != '' )
                {
                    fileIds = cs.Files_sent_to_CDS__c.split(',');
                }
                
                list<String> assignIds = cs.MFN__c.split('-');
                String vendorId = assignIds[1];
                String underWritingCompany =  cs.Underwriting_Company__c;
                String ClaimJobtype = cs.Claim_Job_type__c;
                String caseId = cs.Id;
                String claim = cs.Claim__c;
                
                list<ContentDocumentLink> cdoclinks = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                                       Visibility,ContentDocument.CreatedDate 
                                                       FROM ContentDocumentLink 
                                                       WHERE LinkedEntityId = :cs.Id ];
                
                list<String> contentdocIds = new list<String>();
                for(ContentDocumentLink cdl :cdoclinks )
                {
                    contentdocIds.add( cdl.ContentDocumentId );
                }
                list<ContentVersion> contVersions = [SELECT Id, Title, FileType,ContentDocumentId, FileExtension, FirstPublishLocationId, Priority__c,
                                                     CreatedDate,ContentSize,VersionData,pathonclient,File_Sent_to_CDS__c   FROM ContentVersion 
                                                     WHERE ContentDocumentId in :contentdocIds AND Title like '%Invoice%'  AND FileType='PDF' 
                                                     AND Id not in :fileIds  AND File_Sent_to_CDS__c=false];
                
                list<ContentVersion> filestoUpdate = new list<ContentVersion>();
                for( ContentVersion  cv :  contVersions )
                {
                    String pdfString = EncodingUtil.base64Encode( cv.VersionData );
                    String status = UploadAcknowledgmentDocument(pdfString,  cv.pathonclient ,claim,vendorId,underWritingCompany,caseId);
                    if( status == 'success' )
                    {
                        ContentVersion tempCV = new ContentVersion();
                        tempCV.Id = cv.Id;
                        tempCV.File_Sent_to_CDS__c = true;
                        filestoUpdate.add(tempCV);
                        if( cs.Files_sent_to_CDS__c == null )
                        {
                            cs.Files_sent_to_CDS__c = '';
                        }
                        cs.Files_sent_to_CDS__c = cs.Files_sent_to_CDS__c + ',' +cv.Id;
                    }
                }
                
                if( filestoUpdate.size() > 0 )
                {
                    update filestoUpdate;
                }
                
                
                update cs;
            }
        }
        
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }
    
    public static String UploadAcknowledgmentDocument(
        String filedata, 
        String filename,
        String claim,
        String vendorId,
        String underWritingCompany,
        String caseId
    )
    {
        CDSWebService.ServiceUser user = CDSWebService.LogUserIn();
        String ApplicationName = 'ClaimsDistributionSystem';
        String serviceAddress = Label.CDSServiceAddress;
        String company = getAcroynmFromUnderwritingCompany(underWritingCompany);
        String filelength =  String.valueof( filedata.length());
        String endPoint = serviceAddress + 'api/DocReceiver'; 
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        System.debug('credential=>'+credential );
        if(vendorId == null)
        {
            vendorId = '';
        }
        // Build the multipart/form data using the vNHttpFormBuilder class
        string contentType = vNHttpFormBuilder.GetContentType();
        string form64 = '';
        form64 += vNHttpFormBuilder.WriteBoundary();
        form64 += vNHttpFormBuilder.WriteBodyParameter('file', 'test.xml');
        form64 += vNHttpFormBuilder.WriteBoundary();
        String body= '<XMLDocPackage  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"  xmlns:xsd="http://www.w3.org/2001/XMLSchema"><Document><Company>'+company+'</Company><SubmissionType>CDSVendorClaimAcknowledgement</SubmissionType><KeyField>'+claim+'</KeyField><Content><Details><FILENAME>'+filename+'</FILENAME><DOCTYPE></DOCTYPE><VENDORASSIGNMENTID>'+vendorId+'</VENDORASSIGNMENTID></Details><Attachment> <FileName>'+filename+'</FileName><MimeType>application/pdf</MimeType><FileLength>'+filelength+'</FileLength><FileData>'+filedata+'</FileData></Attachment></Content></Document></XMLDocPackage>';
        vNHttpFormBuilder.WriteFileResult result = vNHttpFormBuilder.WriteFile('file', 'test.xml', 'text/xml', Blob.valueOf(body));     
        form64 += result.Content;
        form64 += vNHttpFormBuilder.WriteBoundary(result.EndingType);
        blob formBlob = EncodingUtil.base64Decode(form64);
        string contentLength = string.valueOf(formBlob.size());
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endpoint);
        
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', contentType);
        httpReq.setHeader('Accept', 'application/json');
        httpReq.setbodyAsBlob(formBlob);   
        httpReq.setTimeout(120000);
        System.debug('http1'+http1);
        if(!Test.isRunningTest())
        {
            httpRes = http1.send(httpReq);
        }
        User usr = [SELECT id,Name,IsPortalEnabled FROM User WHERE id=:UserInfo.getUserId()];
        
        System.debug('httpRes'+httpRes.getStatus());
        System.debug('httpRes'+httpRes.getBody() );
        //If it's successful, continue processing
        if(httpRes.getStatusCode() == 200){
            System.debug('httpRes'+httpRes.getStatus());
            System.debug('success');
            return 'success';
        } 
        else
        {
            return 'error';
        }
        
    } 
    
    
    private static String getAcroynmFromUnderwritingCompany(String companyName){
        String acroynm = '';
        if(companyName != null && companyName != ''){
            if(companyName == 'Southern Fidelity Property & Casualty'){
                acroynm = 'SFPC';
            }else if(companyName == 'Southern Fidelity Insurance Company'){
                acroynm = 'SFIC';
            }else if(companyName == 'Capitol Preferred Insurance Company'){
                acroynm = 'CPIC';
            }
        }
        return acroynm;
    }
    
    
    
}