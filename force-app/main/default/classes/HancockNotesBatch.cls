global class HancockNotesBatch  implements Database.Batchable<String>,Database.Stateful , Database.AllowsCallouts{
    
    
    global list<String> NotesLists;
    
    global HancockNotesBatch(list<String> NotesLists1){
        System.debug('NotesLists1'+NotesLists1);
        NotesLists = NotesLists1;
        
    }
    
    global list<String> start(Database.BatchableContext BC)  {
        return NotesLists;
    }
    
    global void execute(Database.BatchableContext BC, list<String> notes) {
        Hancock_API_History__c history = new Hancock_API_History__c();
        history.Request_Name__c = 'HancockNotesBatch';
        history.API_Request__c = JSON.serialize(notes);
        String historyResponse = 'Success';
        String statusCode = '';
        try {
            String noteId =  notes [0];
            list<ContentVersion> contVersions = [SELECT Id, ContentDocumentId, Title, PathOnClient, FileType, VersionData, FirstPublishLocationId FROM ContentVersion WHERE Id=:noteId AND FileType='SNOTE'];
            if( contVersions.size() > 0 ) {
                ContentVersion contVersion = contVersions[0];
                list<Case> cases = [SELECT Id,mfn__c,case_origins__c,link_to_claim_system__c FROM Case WHERE Id=:contVersion.FirstPublishLocationId ];
                if( cases != null && cases.size() > 0 ) {
                    Case cs = cases[0];
                    String title = contVersion.Title;
                    if( title != null && !title.containsIgnoreCase('sent') && cs.MFN__c != null &&
                       (cs.case_origins__c == 'Xact API' || (cs.link_to_claim_system__c !=null && cs.link_to_claim_system__c.contains('xact')))  ) {
                           String noteText =  contVersion.VersionData.toString();
                           String mfn = cs.Id;
                           String response = createNoteInXact(cs.Id,mfn,noteText);
                           if( response != null && response == 'Success' ) {
                               contVersion.Title = contVersion.Title + ' (sent)';
                               update contVersion;
                           }
                           
                       }
                }
                
                
                
            }
            
        }
        catch( Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            historyResponse = 'Line '+ e.getLineNumber() + ',  ' + 'Exception: ' + e.getMessage();
        }
        
        history.API_Response__c = historyResponse;
        insert history;            
        
        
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
    
    
    
}