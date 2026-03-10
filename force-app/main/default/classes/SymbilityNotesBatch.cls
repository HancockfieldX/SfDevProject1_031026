global class SymbilityNotesBatch  implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{
    
    global list<ContentVersion> start(Database.BatchableContext BC) {
        DateTime dt = DateTime.now().addDays(-2);
        
        list<ContentVersion> contVersions = [SELECT Id, ContentDocumentId, Title, VersionNumber, PathOnClient, FileType, PublishStatus, ContentSize, FileExtension,CreatedDate, 
                                             FirstPublishLocationId  FROM ContentVersion WHERE CreatedDate > :dt AND Sent_to_Symbility__c=false AND FileType='SNOTE'];
        
        return contVersions;
    }
    
    global void execute(Database.BatchableContext BC, List<ContentVersion> contVersionList) {
        list<Id> contentDocIds = new list<Id>();
        for(ContentVersion contVersion :contVersionList) {
            contentDocIds.add( contVersion.ContentDocumentId );            
        }
        
        list<ContentDocumentLink> cdlList = [SELECT Id, LinkedEntityId, ContentDocumentId, Visibility,ContentDocument.LatestPublishedVersion.Versiondata,ContentDocument.FileType
                                             FROM ContentDocumentLink WHERE ContentDocumentId in :contentDocIds ];
        
        list<Id> caseIdLists = new list<Id>();
        
        for(ContentDocumentLink  cdl : cdlList) {
            Id linkedId = cdl.LinkedEntityId;
            String sObjName = linkedId.getSObjectType().getDescribe().getName();
            if( sObjName!= null && sObjName.equalsIgnoreCase('Case') && cdl.ContentDocument.FileType == 'SNOTE'  ) {
                caseIdLists.add(linkedId);
            }
        }
        
        list<Case> caseList = [SELECT Id,CaseNumber,mfn__c,Symbility_Claim_Id__c FROM Case WHERE  Case_Origins__c='Symbility API' AND Id in :caseIdLists];
        
        list<Id> symbilityCaseIds = new list<Id>();
        Map<Id,Case> mapofCase = new Map<Id,Case>();
        for(Case  cs : caseList) {
            symbilityCaseIds.add(cs.Id);
            mapofCase.put( cs.Id , cs);
        }
        
        Set<String> notesIds = new Set<String>();
        
        String token =  SymbilityWebServiceHelper.getToken();
        for(ContentDocumentLink  cdl : cdlList){
            Id linkedId = cdl.LinkedEntityId;
            if( symbilityCaseIds.contains(linkedId) ) {
                Case cs = mapofCase.get(linkedId);
                if( cs.Symbility_Claim_Id__c != null && cs.Symbility_Claim_Id__c != '' ) {
                    Blob body = cdl.ContentDocument.LatestPublishedVersion.Versiondata;
                    String notes = body.toString();
                    System.debug('notes=>'+notes);
                    notes = notes.stripHtmlTags();
                    notes = notes.replaceAll('&', '&#38;');
                    notes = notes.escapeHtml4();
                    notes = notes.replaceAll('&ndash;', '–');
                    notes = notes.replaceAll('&rsquo;', '’');
                    System.debug('notes=>'+notes);
                    if( notes != null && notes != '' ) {
                        String status =  createNote( notes, cs.Symbility_Claim_Id__c,token) ;
                        if( status == 'Success' ){
                            notesIds.add(cdl.ContentDocument.LatestPublishedVersionId);
                        }
                    }
                }
            }
        }
        
        list<ContentVersion> ContentVersions = new list<ContentVersion>();
        for(String docId :notesIds) {
            ContentVersion note = new ContentVersion();
            note.Id = docId;
            note.Sent_to_Symbility__c = true;
            ContentVersions.add(note);
        }
        
        if( ! ContentVersions.isEmpty() ) {
            update ContentVersions;
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
    public static String createNote(String note,String claimId,String token) {
        String body = '{ "Entry": "'+note+'", "NotifyParticipants": false, "IntendedForInsured": false }';
        String length = String.valueOf(body.length());
        String url = Label.SymbilityEndPoint +'claims/'+claimId + '/journal-entries' ;
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer '+token);
        req.setBody(body);
        HttpResponse res = new HttpResponse();
        
        res =  http.send(req);
        if( res.getStatusCode() == 201)  {
            return 'Success';
        }
        else  {
            System.debug('res=>'+res.getBody());
            return 'error';
        }
        
        
    }
    
    
}