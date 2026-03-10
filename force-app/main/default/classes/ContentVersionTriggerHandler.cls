public class ContentVersionTriggerHandler {
    
    public static Boolean isSelfDml = false;
    
    private list<ContentVersion> newList;
    private list<ContentVersion> oldList;
    private Map<Id, ContentVersion> newMap;
    private Map<Id, ContentVersion> oldMap;
    
    public ContentVersionTriggerHandler(list<ContentVersion> newList, list<ContentVersion> oldList, Map<Id, ContentVersion> newMap, Map<Id, ContentVersion> oldMap)
    {
        this.newList = newList;
        this.oldList = oldList;
        this.newMap = newMap;
        this.oldMap = oldMap;
    }
    
    public void handleBeforeInsert()
    {
    }
    public void handleAfterInsert()
    {
        updateNoteCreatorName(newList);
        sendNotesToXactORSymbility(newList);
        //addNoteReadHistoryRecord(newList);
    }
    
    // Update Note Creator Name --> To view from the vendor portal, internal user's name who created the note will be shown
    public static void updateNoteCreatorName(list<ContentVersion> contentVersions)
    {
        List<ContentVersion> cvToUpdateList = new List<ContentVersion>();
        String creatorName = UserInfo.getFirstName() + ' ' + UserInfo.getLastName();
        
        for (ContentVersion cv : contentVersions) {
            if (cv.FileType == 'SNOTE' && String.isBlank(cv.Note_Creator__c)) {
                cvToUpdateList.add(new ContentVersion(Id = cv.Id, Note_Creator__c = creatorName));
            }
        }
        if (cvToUpdateList.isEmpty()) return;
        isSelfDml = true;
        try{
            update cvToUpdateList;
        } finally {
            isSelfDml = false;
        }
    }
    
    // Send Notes to Xact or Symbility --> To send the note to the Xact or Symbility system
    public static void sendNotesToXactORSymbility(list<ContentVersion> contentVersions)
    {
        Set<Id> ContentDocumentIds = new Set<Id>();
        for(ContentVersion cv : contentVersions) {
            if(cv.FileType == 'SNOTE' && cv.ContentDocumentId != null){
                ContentDocumentIds.add(cv.ContentDocumentId);
            }
        }
        if(ContentDocumentIds.isEmpty()) return;
        
        Set<Id> CaseIds = new Set<Id>();
        List<ContentDocumentLink> contentDocumentLinks = [
            Select Id, ContentDocumentId, LinkedEntityId, ContentDocument.LatestPublishedVersion.VersionData
            FROM ContentDocumentLink WHERE ContentDocumentId in :ContentDocumentIds];
        if(contentDocumentLinks.isEmpty()) return;
        
        for(ContentDocumentLink contentDocumentLink : contentDocumentLinks) {
            if(contentDocumentLink.LinkedEntityId.getSObjectType().getDescribe().getName().equalsIgnoreCase('Case')){
                CaseIds.add(contentDocumentLink.LinkedEntityId);
            }
        }
        Map<Id, Case> caseMap = new Map<Id, Case>([Select Id, Case_Origins__c, MFN__c,link_to_claim_system__c,Symbility_Claim_Id__c from Case where Id in :CaseIds]);
        if(caseMap.isEmpty()) return;
        
        for(ContentDocumentLink contentDocumentLink : contentDocumentLinks) {
            if(caseMap.containsKey(contentDocumentLink.LinkedEntityId)){
                Case cs = caseMap.get(contentDocumentLink.LinkedEntityId);
                if(cs.MFN__c != null && (cs.Case_Origins__c == 'Xact API' || (cs.link_to_claim_system__c != null && cs.link_to_claim_system__c.toLowerCase().contains('xact')))){
                    Blob body = contentDocumentLink.ContentDocument.LatestPublishedVersion.VersionData;
                    String NoteBody = body.toString();
                    NoteBody = NoteBody.stripHtmlTags().replaceAll('&', '&#38;').escapeHtml4().replaceAll('&ndash;', '–').replaceAll('&rsquo;', '’');
                    XactWebService.createNoteInXact(cs.Id, cs.MFN__c, NoteBody);
                }else if(cs.Case_Origins__c == 'Symbility API' && cs.Symbility_Claim_Id__c != null && cs.Symbility_Claim_Id__c != '') {
                    Blob body = contentDocumentLink.ContentDocument.LatestPublishedVersion.VersionData;
                    String NoteBody = body.toString();
                    NoteBody = NoteBody.stripHtmlTags().replaceAll('&', '&#38;').escapeHtml4().replaceAll('&ndash;', '–').replaceAll('&rsquo;', '’');
                    SymbilityWebService.createNote(NoteBody, cs.Symbility_Claim_Id__c, contentDocumentLink.ContentDocument.LatestPublishedVersion.Id);
                }
            }
        }
    }
    
    public static void addNoteReadHistoryRecord(list<ContentVersion> notes)
    {
        /*Id Titan_Form_User_Id = Label.Titan_Form_User_Id;
for(ContentVersion note : Trigger.new) {
Id  FirstPublishLocationId  = note.FirstPublishLocationId;
String sObjName = FirstPublishLocationId.getSObjectType().getDescribe().getName();
if( note.OwnerId != Titan_Form_User_Id && note.FileType == 'SNOTE' && sObjName!= null && sObjName.equalsIgnoreCase('Case') ) {
notes.add(note);
}    
}

if(notes.size()>0) {
// ContentVersionTriggerHandler.addNoteReadHistoryRecord(notes);
}*/ 
        
        list<Vendor_Notes_History__c> histories = new list<Vendor_Notes_History__c>();
        
        Set<Id> userIds = new Set<Id>();
        for(ContentVersion  note : notes )
        {
            userIds.add(note.OwnerId);
        }
        
        Map<ID, User> mapOfUsers = new Map<ID, User>([SELECT Id,Name,Email FROM User WHERE Id in :userIds]);
        
        for(ContentVersion  note : notes )
        {
            Vendor_Notes_History__c history = new Vendor_Notes_History__c();
            history.Case__c = note.FirstPublishLocationId;
            history.Content_Version_Id__c = note.Id;
            history.Note_Created_Date__c = DateTime.now();
            
            User usr = mapOfUsers.get(note.OwnerId);
            history.Note_Owner_Name__c = usr.Name;
            String NoteBody = note.VersionData.toString();
            history.Note_Body__c = NoteBody;
            histories.add(history);
        }
        
        if( histories.size() > 0 )
        {
            insert histories;
        } 
    }
}