global class XactCloseClaimScript implements Database.Batchable<String>, Database.AllowsCallouts{
    
    global list<String> claimIds;
    global XactCloseClaimScript(list<String> claimIds1) {
        claimIds = claimIds1;
    }
    
    global list<String> start(Database.BatchableContext BC) {
       
        return claimIds;
    }
    
    global void execute(Database.BatchableContext BC, list<String> claims) {
        for(String claim : claims) {
            list<Case> cases = [SELECT Id,Claim__c,mfn__c FROM Case WHERE Claim__c=:claim];
            if( cases.size() > 0 ) {
                Case cs = cases[0];
                cancelClaimInXact(cs.Id,cs.MFN__c);
                
                
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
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
        history.API_Request__c = body;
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
                        cs.Job_Not_Sold_Date__c = Date.newInstance(2022, 10, 5);
                        update cs;
                    }
                    else{
                        String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                        String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
                        //update field in case to reflect that the error is
                        historyResponse = errorMessage; status = 'Error';
                        System.debug('errorMessage'+errorMessage);
                        Case cs = new Case(); cs.Id = caseId;    cs.Xact_Error_Description__c = errorMessage; update cs;
                    }
                    //return error message on unsuccessful attempt                
                }catch(System.Exception e)
                {
                    System.debug('HttpRes'+e.getMessage());
                    String errorDescription = e.getMessage(); historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
                    status = 'Error'; Case cs = new Case(); cs.Id = caseId;    cs.Xact_Error_Description__c = errorDescription; update cs;
                } 
            }
            else{
                String errorDescription = HttpRes.getBody().substringBetween('errorDescription = "', '"');
                String errorMessage = 'Unexpected Error: '  +'Status '+httpRes.getStatus() +' and Status Code ' + httpRes.getStatuscode() +' Error Description: '+ errorDescription;
               
                System.debug('errorMessage'+errorMessage);
                historyResponse = errorMessage;   status = 'Error'; Case cs = new Case(); cs.Id = caseId;
                cs.Xact_Error_Description__c = errorDescription;    update cs;
            }
                      
        }catch(System.Exception e)
        {
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage(); historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
            status = 'Error'; Case cs = new Case(); cs.Id = caseId;
            cs.Xact_Error_Description__c = errorDescription; update cs;
        }
        
        history.Case_Id__c = caseId;
        history.Status__c = status;
        history.API_Response__c = historyResponse;
        insert history; 
    } 
    
}