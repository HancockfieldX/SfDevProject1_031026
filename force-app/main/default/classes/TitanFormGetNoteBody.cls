@RestResource(urlMapping='/GetNoteBody/*')
global class TitanFormGetNoteBody {

     @HttpPost
    global static String doPost()  {
        RestRequest req = RestContext.request;
        System.debug('req=>'+req);
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String noteId = (String) mapOfReq.get('noteId');
        String response = '';
        
        list<ContentVersion> versions = [SELECT Id, Title, FirstPublishLocationId, TextPreview, VersionData FROM ContentVersion where Id=:noteId ];
        
        if(  versions.size()  > 0) {
            ContentVersion version = versions[0];
            response = version.VersionData.toString();
            if( response != null ) 
            {
                response = response.stripHtmlTags();
            }
        }
        
        
        return response;
    }
    
    
}