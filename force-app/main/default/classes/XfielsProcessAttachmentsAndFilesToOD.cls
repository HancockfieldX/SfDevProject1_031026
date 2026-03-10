public class XfielsProcessAttachmentsAndFilesToOD{
    
    // Process all the attachments more than 200 byte and less than 8 mb
    public static void processAttachmentsToOneDrive(String objName,String querycondition){
        Set<Id> processAttachmentSet = new Set<Id>();
        String query;
        if(String.isNotBlank(querycondition)){
            query= 'SELECT Id ,ParentId FROM Attachment WHERE ParentId IN (SELECT ID FROM '+objName+' WHERE '+querycondition+') AND BodyLength > 200 AND BodyLength < 8000000 LIMIT 1000';
        }else{
            query= 'SELECT Id ,ParentId FROM Attachment WHERE ParentId IN (SELECT ID FROM '+objName+') AND BodyLength > 200 AND BodyLength < 8000000 LIMIT 1000'; 
        }
        System.debug('query---'+ query);
        List<Attachment> processObjectIdList = Database.query(query);
        // Attachments required to be processed
        for(Attachment attach : processObjectIdList){
            processAttachmentSet.add(attach.Id);
        }
        if(processAttachmentSet.size() > 0){
            Database.executeBatch(new XFPExportToOneDrive(processAttachmentSet, 'Attachment',objName), 1);
        }else{
           System.debug('No files to process');
        }
    }
    
    
    // Process all the files to onedrive
    public static Void processFilesToOneDrive(String objName,String querycondition){
        // Set of all ContentDocument Id's that needs to be processed
        List<ContentDocumentLink> cdlList=new  List<ContentDocumentLink>();
        String query;
        if(String.isNotBlank(querycondition)){
            query= 'SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink where LinkedEntityId IN (SELECT ID FROM '+objName+' WHERE '+querycondition+') AND ContentDocument.ContentSize > 200 AND ContentDocument.ContentSize < 8000000  AND ContentDocument.FileType !=\'SNOTE\' LIMIT 1000';
        }else{
            query= 'SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink where LinkedEntityId IN (SELECT ID FROM '+objName+') AND ContentDocument.ContentSize > 200 AND ContentDocument.ContentSize < 8000000 AND ContentDocument.FileType !=\'SNOTE\' LIMIT 1000'; 
        }
        List<ContentDocumentLink> processObjectIdList = Database.query(query);
        Set<Id> contentDocIdSet = new Set<Id>();
        for(ContentDocumentLink cdl : processObjectIdList){
            contentDocIdSet.add(cdl.ContentDocumentId);
        }
        Set<Id> filteredContentDocumentIdSet = new Set<Id>(); 
        if(contentDocIdSet.size() > 0){
            for(ContentVersion contv : [SELECT Id,ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN:contentDocIdSet AND ContentSize > 200 AND ContentSize < 8000000 AND ContentDocument.FileType !='SNOTE']){
                filteredContentDocumentIdSet.add(contv.ContentDocumentId);
            }
        }
        Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>();
        if(filteredContentDocumentIdSet.size() > 0){
            contentVersionMap = new Map<Id, ContentVersion>([SELECT Id FROM ContentVersion WHERE ContentDocumentId IN :filteredContentDocumentIdSet AND ContentSize > 200 AND ContentSize < 8000000]);
        }
        if(contentVersionMap.size() > 0){
            if(contentVersionMap.keySet().size() > 0){
                // Xfile required this informations to process the Files
                Database.executeBatch(new XFPExportToOneDrive(contentVersionMap.keySet(), 'ContentVersion',objName), 1);
               
            }
        }
    }  
}