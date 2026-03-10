@RestResource(urlMapping='/GetNotes/*')
global class TitanFormNotes {
    
    
    @HttpPost
    global static list<String> doPost() {
        RestRequest req = RestContext.request;
        System.debug('req=>'+req);
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String caseId = (String) mapOfReq.get('caseId');
        
        list<String> versionIds = new list<String>();
        
        list<ContentDocumentLink>  cdls = [SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.FileType, IsDeleted, ShareType, SystemModstamp, Visibility ,
                                           ContentDocument.LatestPublishedVersionId 
                                           FROM ContentDocumentLink where LinkedEntityId=:caseId AND ContentDocument.FileType = 'SNOTE' ];
        
        
        for( ContentDocumentLink cdl : cdls ) {
            if( cdl.ContentDocument.LatestPublishedVersionId != null ) {
                 versionIds.add(cdl.ContentDocument.LatestPublishedVersionId);
            }
           
        }
        
        
        return versionIds;
    }
    
}