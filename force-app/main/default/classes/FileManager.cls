public class FileManager {
    
    private without sharing class databaseHelper{
        public List<SObject> query(String query,Set<Id> contentDocumentIds){
            return Database.query(query);
        }
        public void insertRecord(SObject record){
            INSERT record;
        }
        public void updateRecord(SObject record){
            UPDATE record;
        }
        public void deleteRecord(SObject record){
            DELETE record;
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String,Object> getFiles(Id recordId,String condition) {
        Case caseRecord = (Case)new databaseHelper().query('SELECT Id,RecordType.Name FROM Case WHERE Id=\''+recordId+'\'',null)[0];
        Set<Id> contentDocumentIds = new Set<Id>();
            //get all contentdocumentids so that you can query on contentnote
            for(ContentDocumentLink conDoc : (List<ContentDocumentLink>)new databaseHelper().query('SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =\''+recordId+'\'',null)){
                contentDocumentIds.add(conDoc.ContentDocumentId);
            }
            //get all the content notes using contentDocumentIds
            String queryString = 'SELECT Id,Title,VersionData,Description,TextPreview,CreatedDate,Note_Creator__c,Priority__c,CreatedBy.Name,ContentDocument.FileType, ContentDocument.ContentSize, ContentDocument.FileExtension FROM ContentVersion WHERE ContentDocumentId IN : contentDocumentIds AND IsLatest = true';
            if(String.isNotBlank(condition)){
                condition = ' AND '+ condition;
            }
            String order = ' ORDER BY CreatedDate DESC';
            queryString = queryString + condition + order;
            List<ContentVersion> contentNotes = new databaseHelper().query(queryString,contentDocumentIds);
            //[//AND ContentDocument.LatestPublishedVersion.IsSecured__c = TRUE ];
            for(ContentVersion version:contentNotes)
            {
                System.debug('content Version:'+version.Title);
                Blob b = version.VersionData;
                version.Description = EncodingUtil.base64Encode(b);
            }
            
        return new Map<String,Object>{'case'=>caseRecord,'files'=>contentNotes} ;
        /*[
            SELECT ContentDocumentId, 
                   ContentDocument.Title,ContentDocument.CreatedDate,
            		ContentDocument.FileType, ContentDocument.ContentSize, ContentDocument.FileExtension
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordId
            AND ContentDocument.LatestPublishedVersion.IsSecured__c = FALSE
            ORDER BY ContentDocument.CreatedDate DESC
        ];*/
    }
    
    @AuraEnabled
    public static void uploadFile(Id contactId, String base64Data, String fileName, String recordId, String contentType,String fileType) {
        if (String.isBlank(base64Data) || String.isBlank(fileName) || String.isBlank(recordId)) {
            throw new AuraHandledException('Missing required parameters.');
        }

        // Decode the base64 file data
        Blob fileBody = EncodingUtil.base64Decode(base64Data);

        // Create ContentVersion
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = fileName;
        contentVersion.PathOnClient = '/' + fileName;
        contentVersion.VersionData = fileBody;
        contentVersion.IsMajorVersion = true;
        contentVersion.Origin = 'H';
        contentVersion.ContentLocation = 'S';
        contentVersion.IsSecured__c = false;
        contentVersion.CreatedBy__c = contactId;
        new Databasehelper().insertRecord(contentVersion);

        // Retrieve ContentDocumentId
        contentVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
        System.debug('awais:');
        // Link to Case record
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = contentVersion.ContentDocumentId;
        cdl.LinkedEntityId = recordId;
        cdl.ShareType = 'V'; // View access
        cdl.Visibility = 'AllUsers';
        new Databasehelper().insertRecord(cdl);

        if(fileType == 'Final Engineer Report'){
            Case cs = new Case();
            cs.Id = recordId;
            cs.Status = 'Internal QA';
            new Databasehelper().updateRecord(cs);
        }
    }
    
    
    @AuraEnabled
    public static void createNote(String recordId, String note, String header, String creator, String priority)
    {     
        if(note !=null && note != '')
        {
            note = note.escapeHtml4();
            note = note.replaceAll('&ndash;', '-');
            ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = header;
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf(note);
            objCntNote.Priority__c = priority;
            objCntNote.Note_Creator__c = creator;
            objCntNote.FirstPublishLocationId = recordId;  // ParentId
        	objCntNote.IsSecured__c = false;
            new Databasehelper().insertRecord(objCntNote);
            Case cs = new Case();
            cs.Id = recordId;
            cs.Last_Note_By_Vendor__c = note;
            new Databasehelper().updateRecord(cs);
        }        
    }
    
    @AuraEnabled
    public static void deleteRecord(Id recordId){
        SObject record = recordId.getSObjectType().newSObject(recordId);
        record.Id = recordId;
        new DatabaseHelper().deleteRecord(record);
    }
}