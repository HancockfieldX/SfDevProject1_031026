@RestResource(urlMapping='/CreateNote/*')
global class TitanFormNewNote {
    
    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        System.debug('req=>'+req);
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String caseId = (String) mapOfReq.get('caseId');
        String header = (String) mapOfReq.get('header');
        String CreatedBy = (String) mapOfReq.get('CreatedBy');
        String priority = (String) mapOfReq.get('priority');
        String note = (String) mapOfReq.get('note');
        
        System.debug('note=>'+note);
        
        note = note.escapeHtml4();
        note = note.escapeEcmaScript();
        note = note.escapeXml();
        note = note.replaceAll('&ndash;', '–');
        note = note.replaceAll('&rsquo;', '’');
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = header;
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf(note);
        objCntNote.Priority__c = priority;
        objCntNote.Note_Creator__c = CreatedBy;
        objCntNote.FirstPublishLocationId = caseId;  // ParentId
        insert objCntNote;
        
        
        return objCntNote.Id;
    }
}