@RestResource(urlMapping='/XactWebService/*')
global class XactWebService {
    global static Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
    
    @HttpPost
    global static void doPost(){
        Map<String,String> paramsMap = RestContext.request.params;
        Map<String,String> getHeaders = RestContext.request.headers;
        //Save Xact Payload in description variable
        
        
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'XactWebService';
        String caseId = '';
        String  historyResponse = 'Success';
        String status = 'Success';
        
        try{
            
            String description = JSON.serialize(paramsMap);
            System.debug('RestContext.request.requestBody=>'+RestContext.request.requestBody);
            String body = RestContext.request.requestBody.toString();
            if( body.length() < 50000 ) {
                history.API_Request__c = body;  
            }
            else {
                history.API_Request__c = body.substring(0, 50000);
            }
            System.debug('body=>'+body);
            //Currently always authenticated since there are no credentials on the service
            Boolean authenticated = true;
            if(authenticated){
                XactAssignmentWrapper assignWrap =  XactXMLtoObject.xmlToJson(body);
                Map<String,String> statusMapping = new Map<String,String>{
                    'In Assignment Queue' => 'New',
                        'In Assign Queue' => 'New',
                        'Delivered'=>'Contractor Accepted',  
                        'Customer Contacted'=>'Customer Contacted' , 
                        'Contacted'=>'Customer Contacted' ,
                        'Site Inspected'=>'Inspected',
                        'Estimate Received'=>'Estimate in QA', 
                        'Correction Received'=>'Estimate in QA',  
                        'Canceled'=>'Closed' ,'Reassigned'=>'Closed',
                        'QA Rejected'=>'QA Rejected', 
                        'QA Approved'=>'Estimate Approved',
                        //'Client Approved'=>'Estimate Approved',
                        'Client Rejected'=>'QA Rejected'
                        };
                            Case cs;
                            Boolean isUpdate = false;
                            //Status export update
                            if(assignWrap.claimStatus !=''  && assignWrap.transactionId !=''){
                                String mfn = assignWrap.transactionId;
                                list<Case> cases = [SELECT Id, CaseNumber, Service_Provider__c, MFN__c,PRN_Claim_Status__c FROM Case where MFN__c=:mfn];
                                RestContext.response.statuscode = 200;
                                RestContext.response.responsebody= Blob.valueOf('<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>0</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );
                                
                                if(cases.size() > 0){
                                    isUpdate = true;
                                    cs = cases[0];
                                    String Hancock_Service_Provider = label.Hancock_Service_Provider;
                                    if( cs.Service_Provider__c != Hancock_Service_Provider ) {
                                        if( body.length() < 30000 ) {
                                            cs.Description = body;
                                        }
                                        cs.Case_Origins__c = 'Xact API';
                                        caseId = cs.Id;
                                        if(statusMapping.keySet().contains( assignWrap.claimStatus )){
                                            try {
                                                cs.Workflow_Status__c =  statusMapping.get(assignWrap.claimStatus);
                                                cs.PRN_Claim_Status__c = statusMapping.get(assignWrap.claimStatus); 
                                                if(assignWrap.stamp != '')
                                                {
                                                    DateTime stamp = DateTime.valueOf( assignWrap.stamp);
                                                    stamp = stamp.addHours(5);
                                                    if(assignWrap.claimStatus.equalsIgnoreCase('In Assign Queue') || assignWrap.claimStatus.equalsIgnoreCase('In Assignment Queue'))  { cs.Assignment_Entered_Queue__c = stamp;}
                                                    else if(assignWrap.claimStatus.equalsIgnoreCase('Delivered') ) { cs.Date_and_Time_Vendor_Accepted__c = stamp;}
                                                    else if(assignWrap.claimStatus.equalsIgnoreCase('Contacted') || assignWrap.claimStatus.equalsIgnoreCase('Customer Contacted') )   {  cs.Initial_Contact_Date__c = stamp;}
                                                    else if(assignWrap.claimStatus.equalsIgnoreCase('Site Inspected') ) { cs.Date_Inspected__c =stamp;}
                                                    else if(assignWrap.claimStatus.equalsIgnoreCase('Estimate Received') ) { cs.Estimate_Uploaded__c = stamp;}
                                                    else if(assignWrap.claimStatus.equalsIgnoreCase('Canceled') || assignWrap.claimStatus.equalsIgnoreCase('Cancelled')) { cs.Date_and_Time_Cancelled__c = stamp;}
                                                    else if(assignWrap.claimStatus.equalsIgnoreCase('Client Rejected') ) { cs.Date_and_Time_Rejected__c = stamp;// rejectTheCase(cs.Id,'',stamp);
                                                                                                                         }  
                                                }
                                                
                                                //Request by client not to run status update automation for Olympus if status is estimate approved
                                                Account olympusAccount = [Select Id, Name from Account where Name = 'Olympus Insurance Company'];
                                                if(cs.Service_Provider__c == olympusAccount.Id && (statusMapping.get(assignWrap.claimStatus) == 'Client Approved' || statusMapping.get(assignWrap.claimStatus) == 'QA Approved')){
                                                    //If its olympus and the status is estimate approved, then keep the status the same (setting it to itself since it was change in the code above)
                                                    cs.PRN_Claim_Status__c = cs.PRN_Claim_Status__c;
                                                }
                                                
                                                if(!assignWrap.recipientsXNAddress.containsIgnoreCase('PREFERRED_REPAIR') && !assignWrap.recipientsXNAddress.containsIgnoreCase('XACTNET.QUEUE') && cs.Service_Provider__c == null){
                                                    String xactNetAddress;
                                                    if(assignWrap.recipientsXM8UserId != ''){
                                                        xactNetAddress = assignWrap.recipientsXM8UserId + '@' + assignWrap.recipientsXNAddress;
                                                    }else{
                                                        xactNetAddress = assignWrap.recipientsXNAddress;                                                
                                                    }                                            
                                                    list<Service_Provider_Questionnaire__c> serviceProviders = [SELECT Id FROM Service_Provider_Questionnaire__c WHERE Xactnet_Address__c=:xactNetAddress];
                                                    
                                                    if(serviceProviders.size() > 0){
                                                        cs.Service_Provider__c = serviceProviders[0].Id;
                                                    }
                                                }
                                                //update cs;
                                            }
                                            catch(Exception e) {
                                                System.debug('message'+e.getMessage());
                                                String message  = String.valueOf(e.getLineNumber())+String.valueOf(e.getCause())+String.valueOf(e.getMessage());//Blob.valueOf(message); //
                                                historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());    status = 'Error';
                                                System.debug('message'+message);
                                                RestContext.response.responsebody=  Blob.valueOf( '<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>1</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );    
                                                RestContext.response.statuscode = 501; 
                                            }  
                                        }
                                        else if(  assignWrap.claimStatus != null &&  assignWrap.claimStatus.containsignorecase('Job Started') && assignWrap.stamp != ''){
                                                DateTime stamp = DateTime.valueOf( assignWrap.stamp);
                                                stamp = stamp.addHours(5);
                                                cs.Job_Started_Date__c = stamp;
                                                //update cs;
                                        }
                                        else if(  assignWrap.claimStatus != null &&  assignWrap.claimStatus.containsignorecase('Job Completed') && assignWrap.stamp != ''){
                                            {
                                                DateTime stamp = DateTime.valueOf( assignWrap.stamp);
                                                stamp = stamp.addHours(5);
                                                cs.Job_Completed_Date__c = stamp;
                                                //update cs;
                                            }
                                        }
                                        else if(  assignWrap.claimStatus != null &&  assignWrap.claimStatus.containsignorecase('Not Sold') ){
                                            if( cs.PRN_Claim_Status__c != 'Closed' ) {
                                                // Removed on 19/10/2022 due to change of requirements
                                                //cs.PRN_Claim_Status__c = 'Job Not Sold';
                                                cs.Cancel_Xact_Case__c = true;
                                            }
                                            
                                            if(assignWrap.stamp != '')
                                            {
                                                DateTime stamp = DateTime.valueOf( assignWrap.stamp);
                                                stamp = stamp.addHours(5);
                                                cs.Job_Not_Sold_Date__c = stamp;
                                                //update cs;
                                            }
                                        }
                                        else if(  assignWrap.claimStatus != null &&  assignWrap.claimStatus.containsignorecase('Drying Started') && assignWrap.stamp != ''){
                                            
                                                DateTime stamp = DateTime.valueOf( assignWrap.stamp);
                                                stamp = stamp.addHours(5);
                                                cs.Drying_Started__c = stamp;
                                                //update cs;
                                            
                                        }
                                        else if(  assignWrap.claimStatus != null &&  assignWrap.claimStatus.containsignorecase('Drying Completed') && assignWrap.stamp != ''){
                                                DateTime stamp = DateTime.valueOf( assignWrap.stamp);
                                                stamp = stamp.addHours(5);
                                                cs.Drying_Completed__c = stamp;
                                                //update cs;
                                            
                                        }
                                    }                                    
                                }
                            }
                if(isUpdate == false){
                    cs = new Case();
                    cs.RecordTypeId = mrnRecordTypeId;
                    if( body.length() < 30000 ) {
                        cs.Description = body;
                    }
                    cs.Emergency__c = assignWrap.emergency == '1' ? true : false;
                    if(assignWrap.sendersXNAddress.containsIgnoreCase('PREFERRED_REPAIR')){
                        String xactNetAddress;
                        if(assignWrap.recipientsXM8UserId != ''){
                            xactNetAddress = assignWrap.recipientsXM8UserId + '@' + assignWrap.recipientsXNAddress;
                        }else{
                            xactNetAddress = assignWrap.recipientsXNAddress;                                                
                        }   
                        list<Service_Provider_Questionnaire__c> serviceProviders = [SELECT Id FROM Service_Provider_Questionnaire__c WHERE Xactnet_Address__c=:xactNetAddress];
                        if(serviceProviders.size() > 0){
                            cs.Service_Provider__c = serviceProviders[0].Id;
                        }
                    }
                    else if(assignWrap.recipientsXNAddress.containsIgnoreCase('PREFERRED_REPAIR')){
                        list<Service_Provider_Questionnaire__c> serviceProviders = [SELECT Id FROM Service_Provider_Questionnaire__c WHERE Xactnet_Address__c=:assignWrap.sendersXNAddress];
                        if(serviceProviders.size() > 0){
                            cs.Service_Provider__c = serviceProviders[0].Id;
                        }
                    }
                    cs.MFN__c = assignWrap.transactionId;
                    list<Case> cases = [SELECT Id, CaseNumber,Claim_Job_type__c,  MFN__c FROM Case where MFN__c=:cs.MFN__c];
                    if(cases.size() > 0){
                        cs.Id = cases[0].Id;
                        cs.Claim_Job_type__c = cases[0].Claim_Job_type__c;
                    }
                    if(assignWrap.dateOfLoss != ''){
                        cs.Date_of_Loss__c = Date.valueOf( assignWrap.dateOfLoss); 
                    }
                    if(assignWrap.dateReceived != ''){
                        Date dt = Date.valueOf(assignWrap.dateReceived);
                        cs.Assignment_Recieved_by_PRN__c = DateTime.newInstanceGmt(dt.year(), dt.month(), dt.day());
                    }
                    
                    cs.Claim__c =  assignWrap.claimNumber;
                    cs.Policy_Number__c =  assignWrap.policyNumber;
                    cs.Coverage_Name__c = assignWrap.covName;
                    cs.Type_of_Loss__c = assignWrap.code;
                    if(assignWrap.deductible !=null && assignWrap.deductible != ''){
                        cs.Deductible_Amount__c = Double.valueOf(assignWrap.deductible);  
                    }
                    
                    cs.Policy_Limit__c = assignWrap.policyLimit;
                    if(assignWrap.isCommercial == '1'){
                        cs.Policy_Type__c = 'Commerical';
                    }
                    else{
                        cs.Policy_Type__c = 'Residential';
                    }
                    cs.Project_Manager_Email__c = assignWrap.contractorEmail;
                    if(assignWrap.contractorPhone != null){
                        cs.Project_Manager_Phone__c = assignWrap.contractorPhone;
                    }
                    cs.Project_Manager_Address__c = assignWrap.contractorCity + ', '+assignWrap.contractorcountry + ', '+assignWrap.contractorpostal;  
                    if(assignWrap.policyHolderOwnerName != ''){
                        cs.Policyholder_Owner_Name__c = assignWrap.policyHolderOwnerName;
                    }
                    
                    
                    if(assignWrap.loss_addressstreet != ''){
                        cs.Street_Address__c = assignWrap.loss_addressstreet;
                    }
                    if(assignWrap.loss_addresscity != ''){
                        cs.City__c = assignWrap.loss_addresscity; 
                    }
                    if(assignWrap.loss_addressstate != '')  {
                        cs.State__c = assignWrap.loss_addressstate; 
                    }
                    if(assignWrap.loss_addresspostal != ''){
                        String zipCode = assignWrap.loss_addresspostal;
                        if( zipCode.length() >5 ){
                            cs.Zip_code__c = zipCode.substring(0, 5);
                        }
                        else{
                            cs.Zip_code__c = zipCode;
                        }
                    }
                    
                    cs.Loss_Address__c = assignWrap.policyHolderstreet + ','+assignWrap.policyHoldercity + ','+assignWrap.policyHolderstate + ','+assignWrap.policyHoldercountry+ ','+assignWrap.policyHolderpostal;
                    if( ( cs.Street_Address__c == null || cs.Street_Address__c == '' ) && ( cs.City__c != null || cs.City__c == '' )
                       && ( cs.State__c == null || cs.State__c == '' )  &&  ( cs.Zip_code__c == null || cs.Zip_code__c == '' ) ) 
                    {
                        if( assignWrap.policyHolderstreet != null && assignWrap.policyHolderstreet != '' ) {
                            cs.Street_Address__c = assignWrap.policyHolderstreet;
                        }
                        if( assignWrap.policyHoldercity != null && assignWrap.policyHoldercity != '' ) {
                            cs.City__c = assignWrap.policyHoldercity;
                        }
                        if( assignWrap.policyHolderstate != null && assignWrap.policyHolderstate != '' ) {
                            cs.State__c = assignWrap.policyHolderstate;
                        }
                        if( assignWrap.policyHolderpostal != null && assignWrap.policyHolderpostal != '' ) {
                            cs.Zip_code__c = assignWrap.policyHolderpostal;
                        } 
                    }
                    
                    
                    if(assignWrap.adjusterName != '' ){
                        cs.Adjuster_Name__c = assignWrap.adjusterName;
                    }
                    if(assignWrap.priceList != ''){
                        cs.priceList__c = assignWrap.priceList;
                    }
                    if(assignWrap.notes != ''){
                        cs.Description_of_Loss_Area_s_Impacted__c = assignWrap.notes; 
                    }
                    
                    String lossDescription = assignWrap.notes;
                    if(lossDescription.containsIgnoreCase('Examiner')){
                        String examinerDetails = 'Examiner' + lossDescription.substringAfter('Examiner');
                        list<String> examinerlist = examinerDetails.split(',');
                        for(String str : examinerlist ){
                            if( str.containsIgnoreCase('Examiner Name:') ){
                                cs.Adjuster_Name__c = str.substringAfter('Examiner Name:');
                            }
                            if( str.containsIgnoreCase('Examiner Phone:')){
                                cs.Adjuster_Phone__c = str.substringAfter('Examiner Phone:');
                            }
                            if( str.containsIgnoreCase('Examiner Email:')){
                                cs.Adjuster_Email__c = str.substringAfter('Examiner Email:');
                            }
                        }
                    }
                    if(assignWrap.policyHolderPhone != null){
                        cs.Policyholder_Phone__c = assignWrap.policyHolderPhone;  
                    }
                    if(assignWrap.policyHolderBusinessPhone != null){
                        cs.Policyholder_Work_Phone__c = assignWrap.policyHolderBusinessPhone;  
                    }
                    if(assignWrap.policyHolderCellPhone != null){
                        cs.Policyholder_Mobile_Phone__c = assignWrap.policyHolderCellPhone;  
                    }
                    if(assignWrap.policyHolderOtherPhone != null){
                        cs.Policyholder_Point_of_Contact_Phone_Numb__c = assignWrap.policyHolderOtherPhone;  
                    }
                    if(assignWrap.policyHolderEmail != null){
                        cs.Policyholder_Point_of_Contact_Email__c =  assignWrap.policyHolderEmail;
                    }
                    if(assignWrap.catcode != null){
                        cs.CAT_Code__c =  assignWrap.catcode;  
                    }
                    if(assignWrap.claimjobtype != null && assignWrap.claimjobtype != '' && ( cs.Claim_Job_type__c == null || cs.Claim_Job_type__c == '' || cs.Claim_Job_type__c == 'Emergency' ) ){
                        cs.Claim_Job_type__c =  assignWrap.claimjobtype;  
                    }
                    cs.Case_Origins__c = 'Xact API';
                    RestContext.response.statuscode = 200;
                    RestContext.response.responsebody= Blob.valueOf( '<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>0</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );                    
                }
                try {
                    	upsert cs;
                        XactDataMapping.setValues(cs , assignWrap);
                        update cs;
                        caseId = cs.Id;
                    }
                    catch(Exception e) {
                        RestContext.response.responsebody= Blob.valueOf(e.getMessage());
                        RestContext.response.statuscode = 501;  
						status = 'Error';    
						historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());                        
                    }                 
            }
            else{
                RestContext.response.responsebody= Blob.valueOf( '<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>0</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );    
                RestContext.response.statuscode = 401;
            }  
        }
        catch( Exception e) {
            //String body = EncodingUtil.base64Encode(RestContext.request.requestBody); // String.valueOf(RestContext.request.requestBody);
            //System.debug('body: ' +body);
            System.debug('The following exception has occurred: ' + e.getMessage());
            status = 'Error';      
			historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
        }
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history;        
        
    }
    
    /**
* This method is used to assign the service provider in Xactimate system when the service provider field
* is updated in Salesforce. This method sends a request to Xact webservice
* <p>
* The prerequsites of to run this code is that (1) the case updated needs to be an xact case, to determine that
* the case origins of the case needs to be 'Xact API' OR the link to claim system field needs to have the xact
* URL in it. (2) the user is not setting the service provider value to empty (null)
* 
* @author Mohamad Bayaa
* @param c The case that updated with service provider field
* @param mfnId The xact unique id, it is used to identify which claim to update in Xact
* @param xactnetAddress The unique contractor id that is used to assign the service provider
* @return void
**/
    @future(callout=true)
    public static void updateServiceProviderInXact(String caseId, String mfnId, String xactnetAddress){
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        String body;
        
        if(xactnetAddress.equals('') || xactnetAddress == null){
            Case cs = new Case();
            cs.Id = caseId;
            cs.Xact_Error_Description__c = 'Error: XactNetAddress is blank for the selected service provider';
            update cs;
            return;
        }
        
        if(xactnetAddress.contains('@')){
            String recipientId = xactnetAddress.substringBefore('@');
            String recipientAddress = xactnetAddress.substringAfter('@');
            body = '<?xml version="1.0" encoding="utf-8"?><XACTDOC><XACTNET_INFO transactionId="'+mfnId+'" recipientsXM8UserId="'+recipientId+'" recipientsXNAddress="'+recipientAddress+'"></XACTNET_INFO></XACTDOC>';
        }else{
            body = '<?xml version="1.0" encoding="utf-8"?><XACTDOC><XACTNET_INFO transactionId="'+mfnId+'" recipientsXNAddress="'+xactnetAddress+'"></XACTNET_INFO></XACTDOC>';
        }
        
        //set up the HTTP Client to connect to the authentication server
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('POST');
        httpReq.setTimeout(12000);
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic '+credential);
        httpReq.setHeader('Content-Type', 'application/xml');
        httpReq.setHeader('Connection', 'keep-alive');
        httpReq.setBody(body);
        httpReq.setHeader('Content-Length', String.valueOf(body.length()));
        
        
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'updateServiceProviderInXact';
        if( body.length() < 50000 ) {
            history.API_Request__c = body;  
        }
        else {
            history.API_Request__c = body.substring(0, 50000);
        }
        String  historyResponse = 'Success';
        String status = 'Success';
        
        try{
            //Send the data to Xact
            httpRes = http.send(httpReq);
            //If the request was successful
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                Case cs = new Case();
                cs.Id = caseId;
                cs.Xact_Error_Description__c = 'Success';
                update cs;
            }
            else{
                String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                //update field in case to reflect that the error is
                System.debug('errorMessage'+errorMessage);
                System.debug('errorDescription'+HttpRes.getBody());
                historyResponse = errorMessage;  status = 'Error';
                Case cs = new Case(); cs.Id = caseId;
                cs.Xact_Error_Description__c = errorDescription;  
                update cs;
            }
            //return error message on unsuccessful attempt                
        }catch(System.Exception e)
        {
            System.debug('HttpRes'+HttpRes);
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage();
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
            status = 'Error';
            System.debug('errorDescription'+errorDescription);
            Case cs = new Case(); cs.Id = caseId;
            cs.Xact_Error_Description__c = errorDescription; update cs;
        }
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history;
        
    }
    
    
    
    /**
* This method is used to Update dates in Xactimate system when the Dates get 
* are updated in Salesforce. This method sends a request to Xact webservice
* <p>
* The prerequsites of to run this code is that (1) the case updated needs to be an xact case, to determine that
* the case origins of the case needs to be 'Xact API' OR the link to claim system field needs to have the xact
* URL in it.
* 
* @author Uttam
* @param c The case that updated with prn status
* @param mfnId The xact unique id, it is used to identify which claim to update in Xact
* @param status Current status which wii be sent to Xact
* @return void
**/
    @future(callout=true)
    public static void createNoteInXact(String caseId, String mfnId, String note)
    {
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        String currentUsername = UserInfo.getName();
        User usr = [SELECT Id, Name, Email, Phone,Extension  FROM User WHERE id = :UserInfo.getUserId() ];
        String currentUserEmail = UserInfo.getUserEmail();
        note = note + '<br/>Created By: ' + usr.Name ;
        if(usr.Email != null)
        {
            note = note +    ', '+ usr.Email;
        }
        if(usr.Phone != null)
        {
            note = note +   ', '+ usr.Phone;
            if(usr.Extension  != null)
            {
                note = note +   ' Ext. '+ usr.Extension; 
            }
        }
        String body='<?xml version="1.0" encoding="utf-8"?> <XACTDOC> <XACTNET_INFO transactionId="'+mfnId+'" ><CONTROL_POINTS> <CONTROL_POINT  type = "Note" > <NOTES><![CDATA['+note+']]></NOTES> </CONTROL_POINT> </CONTROL_POINTS> </XACTNET_INFO></XACTDOC>';
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('POST');
        httpReq.setTimeout(12000);
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic '+credential);
        httpReq.setHeader('Content-Type', 'application/xml');
        httpReq.setHeader('Connection', 'keep-alive');
        httpReq.setBody(body);
        httpReq.setHeader('Content-Length', String.valueOf(body.length()));
        
        
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'createNoteInXact';
        
        if( body.length() < 50000 ) {
            history.API_Request__c = body;  
        }
        else {
            history.API_Request__c = body.substring(0, 50000);
        }
        String  historyResponse = 'Success';
        String status = 'Success';
        
        try{
            //Send the data to Xact
            httpRes = http.send(httpReq);
            //If the request was successful
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                System.debug('Success');
                Case cs = new Case();
                cs.Id = caseId;
                cs.Xact_Note_Error__c = 'Success';
                update cs;
            }
            else{
                String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                //update field in case to reflect that the error is
                System.debug('errorMessage'+errorMessage);
                System.debug('errorDescription'+HttpRes.getBody());
                historyResponse = errorMessage;
                status = 'Error';   Case cs = new Case(); cs.Id = caseId;
                cs.Xact_Note_Error__c = errorDescription;  
                update cs;
                
            }
            //return error message on unsuccessful attempt                
        }catch(System.Exception e)   {
            System.debug('HttpRes'+HttpRes);
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage();
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());  status = 'Error';
            System.debug('errorDescription'+errorDescription);
            Case cs = new Case(); cs.Id = caseId;
            cs.Xact_Note_Error__c = errorDescription; update cs;
            
        }
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history;
    }
    
    //this method will update Job type in Xact System
    @future(callout=true)
    public static void updateJobTypeInXact(String caseId, String mfnId, String jobType)
    {
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        String body = '<?xml version="1.0" encoding="utf-8"?><XACTDOC><XACTNET_INFO transactionId="'+mfnId+'" rotationTrade="'+jobType+'"></XACTNET_INFO></XACTDOC>';
        
        
        //set up the HTTP Client to connect to the authentication server
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('POST');
        httpReq.setTimeout(12000);
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic '+credential);
        httpReq.setHeader('Content-Type', 'application/xml');
        httpReq.setHeader('Connection', 'keep-alive');
        httpReq.setBody(body);
        httpReq.setHeader('Content-Length', String.valueOf(body.length()));
        
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'updateJobTypeInXact';
        if( body.length() < 50000 ) {
            history.API_Request__c = body;  
        }
        else {
            history.API_Request__c = body.substring(0, 50000);
        }
        String  historyResponse = 'Success';
        String status = 'Success';
        
        try{
            //Send the data to Xact
            httpRes = http.send(httpReq);
            //If the request was successful
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                Case cs = new Case();
                cs.Id = caseId;
                cs.Xact_Error_Description__c = 'Success';
                update cs;
            }
            else{
                String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                //update field in case to reflect that the error is
                
                historyResponse = errorMessage;  status = 'Error';
                Case cs = new Case(); cs.Id = caseId;
                cs.Xact_Error_Description__c = errorDescription;  
                update cs;
            }
            //return error message on unsuccessful attempt                
        }catch(System.Exception e)
        {
            System.debug('HttpRes'+HttpRes);
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage();
            System.debug('errorDescription'+errorDescription);
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());     status = 'Error';
            Case cs = new Case(); cs.Id = caseId;
            cs.Xact_Error_Description__c = errorDescription; update cs;
        } 
        
        
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history;
        
    }  
    
    //this method will close claim in Xact System
    @future(callout=true)
    public static void cancelClaimInXact(String caseId, String mfnId)
    {
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        String body = '<?xml version="1.0" encoding="utf-8"?><XACTDOC><XACTNET_INFO transactionId="'+mfnId+'" ><CONTROL_POINTS> <CONTROL_POINT  type = "File Closed" ></CONTROL_POINT></CONTROL_POINTS></XACTNET_INFO></XACTDOC>';
        
        
        //set up the HTTP Client to connect to the authentication server
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('POST');
        httpReq.setTimeout(12000);
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic '+credential);
        httpReq.setHeader('Content-Type', 'application/xml');
        httpReq.setHeader('Connection', 'keep-alive');
        httpReq.setBody(body);
        httpReq.setHeader('Content-Length', String.valueOf(body.length()));
        
        
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'cancelClaimInXact';
        if( body.length() < 50000 ) {
            history.API_Request__c = body;  
        }
        else {
            history.API_Request__c = body.substring(0, 50000);
        }
        String  historyResponse = 'Success';
        String status = 'Success';
        
        try{
            //Send the data to Xact
            httpRes = http.send(httpReq);
            //If the request was successful
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                body = '<?xml version="1.0" encoding="utf-8"?><XACTDOC><XACTNET_INFO transactionId="'+mfnId+'"  cancellation = "1"  ><CONTROL_POINTS> <CONTROL_POINT  type = "File Closed" ></CONTROL_POINT></CONTROL_POINTS></XACTNET_INFO></XACTDOC>';
                
                
                //set up the HTTP Client to connect to the authentication server
                httpReq.setMethod('POST');
                httpReq.setTimeout(12000);
                httpReq.setEndPoint(endPoint);
                httpReq.setHeader('Authorization' , 'Basic '+credential);
                httpReq.setHeader('Content-Type', 'application/xml');
                httpReq.setHeader('Connection', 'keep-alive');
                httpReq.setBody(body);
                httpReq.setHeader('Content-Length', String.valueOf(body.length()));
                
                try{
                    //Send the data to Xact
                    httpRes = http.send(httpReq);
                    //If the request was successful
                    if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                        Case cs = new Case();
                        cs.Id = caseId;
                        cs.Xact_Error_Description__c = 'Success';
                        update cs;
                    }
                    else{
                        String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                        String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                        //update field in case to reflect that the error is
                        historyResponse = errorMessage;
                        status = 'Error';
                        System.debug('errorMessage'+errorMessage);
                        System.debug('errorDescription'+HttpRes.getBody());
                        Case cs = new Case(); cs.Id = caseId;
                        cs.Xact_Error_Description__c = errorDescription;  
                        update cs;
                    }
                    //return error message on unsuccessful attempt                
                }catch(System.Exception e)
                {
                    System.debug('HttpRes'+HttpRes);
                    System.debug('HttpRes'+e.getMessage());
                    String errorDescription = e.getMessage();
                    historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
                    status = 'Error';
                    System.debug('errorDescription'+errorDescription);
                    Case cs = new Case(); cs.Id = caseId;
                    cs.Xact_Error_Description__c = errorDescription; update cs;
                } 
            }
            else{
                String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                //update field in case to reflect that the error is
                System.debug('errorMessage'+errorMessage);
                System.debug('errorDescription'+HttpRes.getBody());
                historyResponse = errorMessage;
                status = 'Error';
                Case cs = new Case(); cs.Id = caseId;
                cs.Xact_Error_Description__c = errorDescription;  
                update cs;
            }
            //return error message on unsuccessful attempt                
        }catch(System.Exception e)
        {
            System.debug('HttpRes'+HttpRes);
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage();
            System.debug('errorDescription'+errorDescription);
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
            status = 'Error';
            Case cs = new Case(); cs.Id = caseId;
            cs.Xact_Error_Description__c = errorDescription; update cs;
        }
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history; 
    } 
    
    //this method will update Job type in Xact System
    @future(callout=true)
    public static void sendFileToXact(String caseId, String ContentVersionId)
    {
        ID myId = caseId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        Case cas = new Case();
        if(sObjName.equalsIgnoreCase('Case')) {
            cas = [SELECT Id,CaseNumber,mfn__c FROM Case WHERE Id=:caseId ];
        }
        else {
            cas = [SELECT Id,CaseNumber,mfn__c FROM Case WHERE Managed_Repair_Network__c=:caseId ];
        }
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'sendFileToXact';
        String  historyResponse = 'Success';
        String status = 'Success';
        
        try{
            String mfn = cas.MFN__c;
            ContentVersion verison = [SELECT Id,ContentDocumentId,Title,PathonClient,VersionData FROM ContentVersion WHERE Id=:ContentVersionId  ];
            String file = EncodingUtil.base64Encode(verison.VersionData );
            
            String body = '--MIME_boundary\r\nContent-Type: text/xml\r\nContent-Transfer-Encoding: 8bit\r\nContent-Id: XACTDOC.XML\r\n\r\n<XACTDOC>\r\n<XACTNET_INFO transactionId=\"'+mfn+'\"/>\r\n<ATTACHMENTS>\r\n		<ATTACHMENT\r\n			id=\"ATT1\"\r\n			type=\"CD\"\r\n			name=\"'+verison.Title+'\"\r\n			origFilename=\"'+verison.PathOnClient+'\"\r\n			extFile_attach=\"EXT1\"\r\n			approved=\"1\"\r\n		/>\r\n	</ATTACHMENTS>\r\n	<EXT_FILES>\r\n		<EXT_FILE \r\n			id=\"EXT1\" \r\n			fileName=\"'+verison.PathOnClient+'\"\r\n		/>\r\n	</EXT_FILES>\r\n</XACTDOC>\r\n\r\n--MIME_boundary\r\nContent-Type: application/pdf\r\nContent-Transfer-Encoding: base64\r\nContent-ID: '+verison.PathOnClient+'\r\n\r\n' + file +'\r\n\r\n--MIME_boundary--';
            
            history.API_Request__c = '--MIME_boundary\r\nContent-Type: text/xml\r\nContent-Transfer-Encoding: 8bit\r\nContent-Id: XACTDOC.XML\r\n\r\n<XACTDOC>\r\n<XACTNET_INFO transactionId=\"'+mfn+'\"/>\r\n<ATTACHMENTS>\r\n		<ATTACHMENT\r\n			id=\"ATT1\"\r\n			type=\"CD\"\r\n			name=\"'+verison.Title+'\"\r\n			origFilename=\"'+verison.PathOnClient+'\"\r\n			extFile_attach=\"EXT1\"\r\n			approved=\"1\"\r\n		/>\r\n	</ATTACHMENTS>\r\n	<EXT_FILES>\r\n		<EXT_FILE \r\n			id=\"EXT1\" \r\n			fileName=\"'+verison.PathOnClient+'\"\r\n		/>\r\n	</EXT_FILES>\r\n</XACTDOC>\r\n\r\n--MIME_boundary\r\nContent-Type: application/pdf\r\nContent-Transfer-Encoding: base64\r\nContent-ID: '+verison.PathOnClient+'\r\n\r\n\r\n\r\n--MIME_boundary--';
            
            
            //set up the HTTP Client to connect to the authentication server
            HttpRequest httpReq = new HttpRequest();
            HttpResponse httpRes = new HttpResponse();
            Http http = new Http();
            httpReq.setMethod('POST');
            httpReq.setTimeout(12000);
            httpReq.setEndPoint(endPoint);
            httpReq.setHeader('Authorization' , 'Basic '+credential);
            httpReq.setHeader('Connection', 'keep-alive');
            httpReq.setHeader('Application', 'ImportAssignment');
            httpReq.setBody(body);
            httpReq.setHeader('Content-Type', 'multipart/related; boundary=MIME_boundary; type=text/xml');
            
            
            
            
            
            //Send the data to Xact
            httpRes = http.send(httpReq);
            System.debug('getBody'+HttpRes.getBody());
            System.debug('getStatusCode'+HttpRes.getStatusCode());
            //If the request was successful
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                XactFileController.updateFileIds(cas.Id, verison.Id );
            }
            else{
                String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                //update field in case to reflect that the error is
                historyResponse = errorMessage;           status = 'Error';
                Case cs = new Case(); cs.Id = cas.Id;
                cs.Xact_Error_Description__c = errorDescription;  
                update cs;
            }
            //return error message on unsuccessful attempt                
        }catch(System.Exception e)
        {
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage();
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());  status = 'Error';
            System.debug('errorDescription'+errorDescription);
            Case cs = new Case(); cs.Id = cas.Id;
            if( historyResponse!= null && historyResponse.length() > 255 ) {
                cs.Xact_Document_Error_Description__c = historyResponse;
            }
            else {
                cs.Xact_Document_Error_Description__c =  historyResponse.substring(0, 254);
            }
            update cs;
        } 
        
        
        history.Case_Id__c = cas.Id;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history; 
    }  
    
    
    /*
public static void rejectTheCase(String recordId, String reason,DateTime rejectedDate)
{
String selects = '';
String objectName = 'Case';


// Get a map of field name and field token
Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
list<string> selectFields = new list<string>();
selectFields.add('Service_Provider__r.Name');

if (fMap != null){
for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
if (fd.isCreateable()){ // field is creatable
selectFields.add(fd.getName());
}
}
}
if(selectFields.contains('Managed_Repair_Network__c') )
{
System.debug('index='+selectFields.indexOf('Managed_Repair_Network__c'));
selectFields.remove(selectFields.indexOf('Managed_Repair_Network__c'));

}
if (!selectFields.isEmpty()){
for (string s:selectFields){
selects += s + ',';
}
if (selects.endsWith(',')){selects = selects.substring(0,selects.lastIndexOf(','));}

}
String query = 'SELECT ' + selects + ',Managed_Repair_Network__c FROM ' + objectName + ' WHERE id = \''+recordId+'\''; 
System.debug('query'+query);
list<Case> cases = Database.query(query);
Case cs = cases[0];
Case newCase = cs;
String mfn = cs.MFN__c;
Id oldId = cs.Id;
Id oldMrnId = cs.Managed_Repair_Network__c;
cs.PRN_Claim_Status__c = 'Closed';
cs.R__c = true;
cs.Date_and_Time_Rejected__c = rejectedDate;        
cs.Vendor_Access_Encrypted_Id__c = null;
cs.Rejected_Reason_Note__c = reason; 
if(  cs.MFN__c != null &&  cs.MFN__c != '' )
{
cs.MFN__c = mfn + '-' +cs.Service_Provider__r.Name; 
}
if(cs.Service_Provider__c == null)
{
cs.MFN__c = null;
}
update cs;
newCase.Id = null;
newCase.status = 'New';
newCase.Service_Provider__c = null;
newCase.Previous_Service_Provider_That_Cancelled__c = cs.Service_Provider__r.Name;
newCase.Previous_Reassigned_Case__c = oldId;
newCase.Previous_Reassigned_MRN__c = oldMrnId;
newCase.prn_claim_status__c = 'New';
newCase.Managed_Repair_Network__c = null;
newCase.Date_and_Time_Vendor_Accepted__c = null;
newCase.Initial_Contact_Date__c = null;
newCase.Date_and_Time_Inspection_Changed_Reason__c = null;
newCase.Date_and_Time_Cancelled__c = null;
newCase.Job_Started_Date__c = null;
newCase.Job_Sold_Date__c = null;
newCase.Job_Completed_Date__c = null;
newCase.Scheduled_Inspection_Date__c = null;
newCase.Date_and_Time_of_Inspection__c =null;
if(  cs.MFN__c != null &&  cs.MFN__c != '' )
{
newCase.MFN__c = mfn;
}
newCase.Job_Not_Sold_Date__c = null;
newCase.Job_Not_Sold_Reason__c = null;
newCase.Date_and_Time_Rejected__c = null;
newCase.Case_Accepted_By_Contactor__c = false;
newCase.JobStartedUserDate__c = null;
newCase.Estimate_Uploaded__c = null;
newCase.JobStartedUserDate__c = null;
newCase.QA_Approval_Date__c = null;
newCase.Rejected_Reason_Note__c = null;
newCase.JobCompletedUserDate__c = null;
newCase.Date_Inspected__c = null;
newCase.InspectionPerformedUserDate__c = null;
newCase.QA_Review_Completion__c = null;
newCase.Reassignment__c = null;
newCase.MitigationWorkStartedDate__c = null;
newCase.InspectionScheduledUserDate__c = null;
newCase.MitigationWorkStartedUserDate__c = null;
newCase.MitigationWorkCompletedDate__c = null;
newCase.JobScheduledUserDate__c = null;
newCase.MitigationWorkCompletedUserDate__c = null;
newCase.JobScheduledJobStartDate__c = null;
newCase.AssignmentCompletedDate__c = null;
newCase.JobScheduledJobCompleteDate__c = null;
newCase.Date_Assignment_Email_Sent_to_Vendor__c = null;
newCase.AssignmentReopenedDate__c = null;
newCase.Last_Note_By_Vendor__c = null;
newCase.MRN_Cancelled_And_Not_Reassigned_Time_Tr__c = DateTime.now().addHours(4);
newCase.Case_Origins__c	 = 'Rejected Case';
newCase.Contractor__c = null;
insert newCase;

System.debug('id='+newCase.id);
}
*/
}