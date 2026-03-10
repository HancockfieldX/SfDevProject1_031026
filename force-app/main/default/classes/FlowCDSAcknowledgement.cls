public class FlowCDSAcknowledgement {
    
    @InvocableMethod(label='Send Email Acknowledgement to CDS' )
    public static  void  invokeService(List<Requests> requestList) 
    {
        if( requestList.size() > 0 )
        {
            Requests req = requestList[0];
            String emailTemplateId = req.emailTemplateId;
            String recordId = req.recordId;
            String pdfName = req.pdfName;
            sendPDF(emailTemplateId, recordId, pdfName);
        }
    }
    
    
    @future (callout=true)
    public static void sendPDF(String emailTemplateId,String recordId,String pdfName)
    {
        Set<String> emailTemplateids = new Set<String>();
        Set<String> caseIds = new Set<String>();
        Map<String,String> mapOfCases = new Map<String,String>();
        emailTemplateids.add(emailTemplateId);
        caseIds.add(recordId);
        mapOfCases.put( recordId , emailTemplateId ); 
        Map<String,FlowEmailHelper.Results> mapOfResults = FlowEmailHelper.getEmailBody1(emailTemplateids,caseIds,mapOfCases);
        FlowEmailHelper.Results response =  mapOfResults.get(recordId);
        String html;
        if (response != null && response.emailBody != null && response.emailBody != '') {
            html = response.emailBody;
            html = html.replaceAll('style="font-size:medium"', 'style="font-size:14px;"');
            System.debug('emailBody=>' + html);
        } else {
            System.debug('No email body returned for recordId: ' + recordId);
            return; // or handle gracefully
        }
        //html = html.escapeHtml4();
        Blob body =      Blob.valueOf(html);   // Blob.toPDF(html); 
        String pdfString = EncodingUtil.base64Encode(body);
        
        list<Case> cases = [SELECT Id, CaseNumber, Status, PRN_Claim_Status__c, Claim_Number__c, Claim__c, MFN__c,Underwriting_Company__c,Claim_Job_type__c,Record_Type_Name__c
                            FROM Case WHERE Id=:recordId];
        if( cases.size() > 0 )
        {
            String claim = '';
            String vendorId = '';
            Case cs = cases[0];
            if( cs.Record_Type_Name__c == 'Managed Repair Network' )
            {
                claim = cs.Claim__c;
            }
            else {
                claim = cs.Claim_Number__c;
            }
            
            if(cs.mfn__c != null && cs.MFN__c.contains('-'))
            {
                list<String> assignIds = cs.MFN__c.split('-');
                vendorId = assignIds[1];
                String underWritingCompany =  cs.Underwriting_Company__c;
                String ClaimJobtype = cs.Claim_Job_type__c;
                String caseId = cs.Id;
                
                UploadAcknowledgmentDocument(pdfString,pdfName,claim,vendorId,underWritingCompany,caseId);
                
                
            }
            
            
        }
        
        
    }
    
    
    private static void UploadAcknowledgmentDocument(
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
        
        //If it's successful, continue processing
        if(httpRes.getStatusCode() == 200){
            System.debug('httpRes'+httpRes.getStatus());
            System.debug('success');
        } 
        System.debug('httpRes'+httpRes.getStatus());
        System.debug('httpRes'+httpRes.getBody() );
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
    
    
    
    public class Results {
        
        public String emailBody;
        
        
        public String emailSubject;
    }
    
    
    
    public class Requests {
        @InvocableVariable(label='Email Template Unique Name'   )
        public String emailTemplateId;
        
        @InvocableVariable(label='recordId'   )
        public String recordId;
        
        @InvocableVariable(label='pdfName'   )
        public String pdfName;
        
        
    }
}