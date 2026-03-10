global class SendNotesToXABatch  implements Database.Batchable<sObject>,Schedulable , Database.AllowsCallouts{
    
    global SendNotesToXABatch(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC)  {
        DateTime dt = System.Now().addHours(-1);
        DateTime dt2 = System.Now().addMinutes(-5);
        if(test.isRunningTest()){
        	dt2 = System.Now();
        }
        //String query = 'SELECT Id, ContentDocumentId, Title, PathOnClient, FileType, VersionData, FirstPublishLocationId FROM ContentVersion WHERE CreatedDate > :dt AND FileType = \'SNOTE\' AND (NOT Title Like \'%(sent)\') AND Id = \'068Ov0000029YpJIAU\' order by createddate DESC limit 9999';
        String query = 'SELECT ContentDocumentId,LinkedEntityId ,ContentDocument.Title,ContentDocument.LatestPublishedVersion.TextPreview,ContentDocument.FileType,ContentDocument.CreatedDate,ContentDocument.Createdby.Name FROM ContentDocumentLink WHERE LinkedEntityId IN (Select Id from Case where Case_Origins__c = \'Xact API\') AND (NOT ContentDocument.Title Like \'%(sent)\') AND ContentDocument.FileType = \'SNOTE\' AND ContentDocument.CreatedDate > :dt AND ContentDocument.CreatedDate < :dt2 order by ContentDocument.CreatedDate DESC limit 999';
        return Database.getQueryLocator(query);
        //return NotesLists;
    }
    
    global void execute(Database.BatchableContext BC, list<ContentDocumentLink> notes) {
        for(ContentDocumentLink cv:notes){
            Xact_API_History__c history = new Xact_API_History__c();
            history.Request_Name__c = 'SendNotesToXABatch';
            history.API_Request__c = JSON.serialize(cv);
            String historyResponse = 'Success';
            String statusCode = '';
            try {
                list<Case> cases = [SELECT Id,mfn__c,case_origins__c,link_to_claim_system__c FROM Case WHERE Id=:cv.LinkedEntityId limit 1];
                if( cases != null && cases.size() > 0 ) {
                    Case cs = cases[0];
                    String title = cv.ContentDocument.Title;
                    if( title != null && !title.containsIgnoreCase('sent') && cs.MFN__c != null &&
                       (cs.case_origins__c == 'Xact API' || (cs.link_to_claim_system__c !=null && cs.link_to_claim_system__c.contains('xact'))) && cs.mfn__c != null ) {
                           String noteText =  cv.ContentDocument.LatestPublishedVersion.TextPreview;
                           String mfn = cs.mfn__c;
                           String response = createNoteInXact(cs.Id,mfn,noteText);
                           if( response != null && response == 'Success' ) {
                               //cv.ContentDocument.Title = cv.ContentDocument.Title + ' (sent)';
                               //update cv;
                               
                               ContentVersion cvv = new ContentVersion();
                               cvv.Title = cv.ContentDocument.Title + ' (sent)';
                               cvv.Id = cv.ContentDocument.LatestPublishedVersionId;
                               update cvv;
                           }
                           
                       }
                }
            }catch( Exception e) {
                System.debug('The following exception has occurred: ' + e.getMessage());
                historyResponse = 'Line '+ e.getLineNumber() + ',  ' + 'Exception: ' + e.getMessage();
            }
            
            history.API_Response__c = historyResponse;
            try{
            	insert history;
            }catch(DMLException e){}
        }
        
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
    
    public static String createNoteInXact(String caseId, String mfnId, String note)
    {
        String response = 'Error';
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        String currentUsername = UserInfo.getName();
        User usr = [SELECT Id, Name, Email, Phone,Extension  FROM User WHERE id = :UserInfo.getUserId() ];
        String currentUserEmail = UserInfo.getUserEmail();
        note = note + '<br/>Created By: Hancock' ;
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
        
        try{
            //Send the data to Xact
            httpRes = http.send(httpReq);
            //If the request was successful
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                System.debug('Success');
                response = 'Success';
            }
            else{
                response = 'Error';
                
            }
            //return error message on unsuccessful attempt                
        }catch(System.Exception e)
        {
            System.debug('HttpRes'+HttpRes);
            System.debug('HttpRes'+e.getMessage());
            String errorDescription = e.getMessage();
            response = 'Error';
            
        }
        
        
        return response;
    }
    
    global void execute(SchedulableContext SC){
        Database.executeBatch(new SendNotesToXABatch(), 1);
    }
    
}