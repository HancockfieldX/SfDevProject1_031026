global class UpdateXactCases implements Database.Batchable<Case>, Database.AllowsCallouts, Database.Stateful{
    
    global list<String> mfnList = new list<String>();
    
    global UpdateXactCases(list<String> mfnList1){
        mfnList = mfnList1;
    }
    
    global list<Case> start(Database.BatchableContext BC) {
        list<Case> cases = [SELECT Id, CaseNumber, RecordTypeId, MFN__c, Status, PRN_Claim_Status__c,Service_Provider__r.Xactnet_Address__c 
                            FROM Case WHERE mfn__c in :mfnList AND PRN_Claim_Status__c!='Closed'  AND Service_Provider__r.Xactnet_Address__c!= null AND Status !='Closed'];
        
        return cases;
    }
    
    global void execute(Database.BatchableContext BC, List<Case> cases) {
        for(Case cs : cases){
          updateServiceProviderInXact( cs.Id , cs.mfn__c , cs.Service_Provider__r.Xactnet_Address__c );  
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
    
    public static void updateServiceProviderInXact(String caseId, String mfnId, String xactnetAddress){
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        String body;
        
        if(xactnetAddress.equals('') || xactnetAddress == null){
            Case cs = new Case();
            cs.Id = caseId; cs.Xact_Error_Description__c = 'Error: XactNetAddress is blank for the selected service provider';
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
        history.API_Request__c = body;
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
                Case cs = new Case(); cs.Id = caseId; cs.Xact_Error_Description__c = errorDescription; update cs;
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
            Case cs = new Case(); cs.Id = caseId; cs.Xact_Error_Description__c = errorDescription; update cs;
        }
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history;
        
    }
}