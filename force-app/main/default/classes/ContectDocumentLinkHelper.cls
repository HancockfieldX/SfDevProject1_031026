/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 09-19-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class  ContectDocumentLinkHelper {
    
    // this method will be used to set the visibility to all user for content version
    public static void handleBeforeInsert(List<ContentDocumentLink> lstContentRecords){
        
        
        // this will save list of ids of the content document link
        set<id> setContentDocumentId = new set<id>();
        
        // this will save the map of the ContentDocumentLink and the ContentDocument id as key
        map<string,ContentDocumentLink> mapContentDocumentId_Link = new map<string,ContentDocumentLink>();
        
        // each record created
        for(ContentDocumentLink contentLink : lstContentRecords){
            //system.debug('\n--test--'+contentLink.LinkedEntityId.getSObjectType().getDescribe().getName());
            if(contentLink.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Managed_Repair_Network__c'
            || contentLink.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Engineering__c'){
                mapContentDocumentId_Link.put(contentLink.ContentDocumentId, contentLink);
            }
        }
        system.debug('\n--mapContentDocumentId_Link--'+mapContentDocumentId_Link);
        
        
        
        // code for shing to all users
        // each record created
        for(ContentDocumentLink contentLink : lstContentRecords){
            if(contentLink.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Managed_Repair_Network__c'
                || contentLink.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Engineering__c'
                || contentLink.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Case'
            && contentLink.Visibility != 'AllUsers'){
                
                contentLink.Visibility = 'AllUsers';
                
            } system.debug('what is happening' + contentlink.Visibility);
        }
    }
    
    
    // create case related notes record
    // when Manage repair Network / Engineering record new notes insert
    public static void crateCaseContentDocLink(List<ContentDocumentLink> newConDocLinkList){
        
        // store the manage repair and eng record related ContentDocumentLink records
        List<ContentDocumentLink> engMRNcontentDocLink = new List<ContentDocumentLink>();
        
        //store the engineering and manage repair rec id
        set<Id> engMRNIdSet = new set<Id>();
        
        //store content document id
        Set<string> contentDocIdSet = new Set<string>();
        
        for(ContentDocumentLink conDoc : newConDocLinkList){
            
            if(conDoc.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Managed_Repair_Network__c'
            || conDoc.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Engineering__c'){
                engMRNcontentDocLink.add(conDoc);
                engMRNIdSet.add(conDoc.LinkedEntityId);
                contentDocIdSet.add(conDoc.ContentDocumentId);
            }
        }
        
        if(engMRNIdSet != null && !engMRNIdSet.isEmpty()){
            // used to create ContentDocumentLink new record
            List<ContentDocumentLink> newCaseDocList = new List<ContentDocumentLink>();
            
            // map will be used to fetch case id when content doc link is created
            Map<Id,Managed_Repair_Network__c> mrnMAp = fetchManageRepairNetwork(engMRNIdSet);
            
            // map will be used to fetch case id when content doc link is created
            Map<Id,Engineering__c> engMAp = fetchEngineering(engMRNIdSet);
            
            // gettign notes for the contect document link
            
            for(ContentDocumentLink cdL : engMRNcontentDocLink){
                
                
                //check contant record is manage repair notes rec
                if(mrnMAp != null
                    && !mrnMAp.isEmpty()
                && mrnMAp.containsKey(cdL.LinkedEntityId)){
                    
                    // add new record into list
                    newCaseDocList.add(createnewContentDocumentLinkRec(cdL.ContentDocumentId,mrnMAp.get(cdL.LinkedEntityId).Case__c));
                }
                
                // check record is engineering record notes rec
                else if(engMAp != null
                    && !engMAp.isEmpty()
                && engMAp.containsKey(cdL.LinkedEntityId) ){
                    
                    // add record into list
                    newCaseDocList.add(createnewContentDocumentLinkRec(cdL.ContentDocumentId,engMAp.get(cdL.LinkedEntityId).Case__c));
                }
                
                
            }
            
            if(newCaseDocList != null
            && !newCaseDocList.isEmpty()){
                StopTriggerRecursion.stopCaseConDocLink = false;
                insert  newCaseDocList;
            }
        }
    }
    
    private static ContentDocumentLink createnewContentDocumentLinkRec(string docId,string linkedId){
        // create new record which is relted to case notes
        ContentDocumentLink engcdLink = new ContentDocumentLink();
        engcdLink.ContentDocumentId = docId;
        engcdLink.LinkedEntityId = linkedId;
        
        //return new record
        return engcdLink;
        
    }
    
    //get mrn map based on their Id
    private static Map<Id,Managed_Repair_Network__c> fetchManageRepairNetwork(set<Id> engMRNIdSet){
        return new Map<Id,Managed_Repair_Network__c> ([SELECT Id,Case__c
                                                       FROM Managed_Repair_Network__c 
                                                       WHERE Id IN:engMRNIdSet ]);
    }
    
    //get engineering based on their Id
    private static Map<Id,Engineering__c> fetchEngineering(set<Id> engMRNIdSet){
        return new Map<Id,Engineering__c> ([SELECT id,Case__c
                                            FROM Engineering__c
                                            WHERE Id IN: engMRNIdSet]);
    }
    
    // this method will be used to create enginnering/Manage notes record
    // when case notes is created
    public static void createMRNEngNotes(List<ContentDocumentLink> newDocList){
        System.debug('createMRNEngNotes :- ' + newDocList);
        
        // store the case related notes record
        List<ContentDocumentLink> caseNotesLst = new List<ContentDocumentLink>();
        Set<Id> caseIsSet = new set<Id>();
        
        Set<string> contentDocIdSet = new Set<string>();
        
        for(ContentDocumentLink conDoc : newDocList){
            if(conDoc.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Case' ){
                caseNotesLst.add(conDoc);
                caseIsSet.add(conDoc.LinkedEntityId);
                contentDocIdSet.add(conDoc.ContentDocumentId);
            }
        }
        system.debug('content document linked to case:-->'+contentDocIdSet);
        System.debug('caseNotesLst :- ' + caseNotesLst);
        
        
        
        
        // check list value is not null or not empty
        if(caseNotesLst != null && !caseNotesLst.isEmpty()){
            
            // new contentdocumentlink list
            List<ContentDocumentLink> cdLinkList = new List<ContentDocumentLink>();
            
            // map will be used to get eng rec id based on case id
            Map<Id,Engineering__c> engRecMap = fetchEng(caseIsSet);
            System.debug('engRecMap :- ' + engRecMap);
            
            // map will be used to get manage repair record based on case id
            Map<Id,Managed_Repair_Network__c> mrnRecMAp = fetchMrn(caseIsSet);
            System.debug('mrnRecMAp :- ' + mrnRecMAp);
            
            // gettign notes for the contect document link
            
            for(ContentDocumentLink cdLink : caseNotesLst){
                
                // create new contentdocumentlink record
                if(engRecMap != null
                    && !engRecMap.isEmpty()
                && engRecMap.containsKey(cdLink.LinkedEntityId) ){
                    
                    system.debug('content document about to link to Eng Id-->'+cdLink.ContentDocumentId);
                    system.debug('Eng id will be used as linkedentity id-->'+engRecMap.get(cdLink.LinkedEntityId).Id);
                    cdLinkList.add(createnewContentDocumentLinkRec(cdLink.ContentDocumentId,engRecMap.get(cdLink.LinkedEntityId).Id));
                }
                
                 if(mrnRecMAp != null
                    && !mrnRecMAp.isEmpty()
                && mrnRecMAp.containsKey(cdLink.LinkedEntityId)){
                    system.debug('content document about to link to MRN Id-->'+cdLink.ContentDocumentId);
                    system.debug('MRN id will be used as linkedentity id-->'+mrnRecMAp.get(cdLink.LinkedEntityId).Id);
                    cdLinkList.add(createnewContentDocumentLinkRec(cdLink.ContentDocumentId,mrnRecMAp.get(cdLink.LinkedEntityId).Id));
                }
                
                
                
                
            }
            
            if(cdLinkList != null
            && !cdLinkList.isEmpty()){
                System.debug('cdLinkList--new content document link records for MRN & ENG--:- ' + cdLinkList);
                
                // stop trigger recursion
                StopTriggerRecursion.stopMrnEngConDocLik = false;
                
                //insert new records
                insert cdLinkList;
            }
        }
    }
    
    
    // get eng map caseId as kay and eng rec as a value
    private static Map<Id,Engineering__c> fetchEng(Set<Id> caseIsSet){
        Map<Id,Engineering__c> engMap = new Map<Id,Engineering__c>();
        List<Engineering__c> engList = [SELECT Id,Case__c
                                        FROM Engineering__c 
                                        WHERE Case__c IN: caseIsSet];
        // check engList is null or empty
        if(engList != null && !engList.isEmpty()){
            for(Engineering__c engRec : engList){
                engMap.put(engRec.Case__c,engRec);
            }
        }
        
        return engMap;
    }
    
    // get eng map caseId as kay and MRN rec as a value
    private static Map<Id,Managed_Repair_Network__c> fetchMrn(Set<Id> caseIsSet){
        Map<Id,Managed_Repair_Network__c> mrnMap = new Map<Id,Managed_Repair_Network__c>();
        List<Managed_Repair_Network__c> mrnList = [SELECT Id,Case__c
                                                   FROM Managed_Repair_Network__c 
                                                   WHERE Case__c IN: caseIsSet];
        // check engList is null or empty
        if(mrnList != null && !mrnList.isEmpty()){
            for(Managed_Repair_Network__c mrn : mrnList){
                mrnMap.put(mrn.Case__c,mrn);
            }
        }
        
        return mrnMap;
    }
    
    public static void updateCaseRec(List<ContentDocumentLink> lstContentRecords) {
        
        Set<Id> caseIds = new Set<Id>();
        list<Id> contentDocIds = new list<Id>();
        
        for( ContentDocumentLink cdl : lstContentRecords )
        {
            contentDocIds.add(cdl.ContentDocumentId);
        }
        
        list<ContentVersion> contentVersions = [SELECT Id, Title, FileType,Priority__c, ContentDocumentId FROM ContentVersion where ContentDocumentId in :contentDocIds];
        
        Map<Id,ContentVersion>  contentDocs = new Map<Id,ContentVersion>();
        for( ContentVersion version : contentVersions )
        {
            contentDocs.put(version.ContentDocumentId,version);
        }
        
        
        
        for( ContentDocumentLink cdl : lstContentRecords )
        {
            Id linkedId = cdl.LinkedEntityId;
            String sObjName = linkedId.getSObjectType().getDescribe().getName();
            ContentVersion contentDoc = contentDocs.get(cdl.ContentDocumentId);
            if( sObjName.equalsIgnoreCase('Case') && contentDoc.FileType == 'SNOTE' && (contentDoc.Priority__c==null  || contentDoc.Priority__c=='')   )
            {
                caseIds.add( linkedId );
                
            }
        }
        
        
        
        
        list<Case> casesToUpdate = new list<Case>();
        for( Id caseId : caseIds ) {
            Case cs = new Case();
            cs.Id = caseId;
            cs.New_Unread_PRN_Note__c = true;
            cs.New_Unread_PRN_Note_Date__c = DateTime.now();
            casesToUpdate.add(cs);
        }
        
        if( casesToUpdate.size() > 0  && StopTriggerRecursion.createNoteFromListView) {
            update casesToUpdate;
        }
        
        
        
    }
    
    public static void addNotesHistory(List<ContentDocumentLink> lstContentRecords) {
        
        list<Id> linkedIds = new list<Id>();
        list<Id> doumentIds = new list<Id>();
        list<ContentDocumentLink> cdls = new list<ContentDocumentLink>();
        
        
        for(ContentDocumentLink cdl : lstContentRecords)  {
            Id LinkedEntityId  = cdl.LinkedEntityId;
            String sObjName = LinkedEntityId.getSObjectType().getDescribe().getName();
            if( sObjName!= null && sObjName.equalsIgnoreCase('Case') )
            {
                linkedIds.add(cdl.LinkedEntityId);
                doumentIds.add(cdl.ContentDocumentId);
                cdls.add(cdl);
            }
        }
        
        Map<ID, Case> mapOfCases = new Map<ID, Case>([SELECT Id, CaseNumber,Record_Type_Name__c FROM Case WHERE Id in :linkedIds]);
        
        
        if(!doumentIds.isEmpty()) {
            
            Map<ID, ContentDocument> mapOfCD = new Map<ID, ContentDocument>([SELECT Id, OwnerId, Title, LatestPublishedVersionId, FileType,Owner.Name,LatestPublishedVersion.VersionData
                                                                       FROM ContentDocument WHERE Id in :doumentIds]);
            
            
            
            list<Vendor_Notes_History__c> histories = new list<Vendor_Notes_History__c>();
            
            Id Titan_Form_User_Id = Label.Titan_Form_User_Id;
            for(ContentDocumentLink cdl : cdls)  {
                
                ContentDocument doc = mapOfCD.get(cdl.ContentDocumentId);
                
                Case cs = mapOfCases.get( cdl.LinkedEntityId );
                
                
                
                if( cs != null && cs.Record_Type_Name__c == 'Engineering'  && doc.OwnerId != Titan_Form_User_Id && doc.FileType == 'SNOTE'   ) {
                    Vendor_Notes_History__c history = new Vendor_Notes_History__c();
                    history.Case__c = cdl.LinkedEntityId;
                    history.Content_Version_Id__c = doc.LatestPublishedVersionId;
                    history.Note_Created_Date__c = DateTime.now();
                    
                    history.Note_Owner_Name__c = doc.Owner.Name;
                    String NoteBody = doc.LatestPublishedVersion.VersionData.toString();
                    if( NoteBody.length() < 30000 ) {
                        history.Note_Body__c = NoteBody;
                    }
                    
                    histories.add(history);
                    
                }
                
                
            }
            
            if( histories.size() > 0 )   {
                insert histories;
            }
        }
    }
    
    public static void fileUploadEmailNotification(List<ContentDocumentLink> newDocList)
    {
        
        Set<Id> contentDocumentIdsMRN = new Set<Id>();
        Set<Id> contentDocumentIdsEng = new Set<Id>();
        Map<Id,Id> contentDocumentIdsByLinkedEntityIdMRN = new Map<Id,Id>();
        Map<Id,Id> contentDocumentIdsByLinkedEntityIdEng = new Map<Id,Id>();
        List<ContentDocumentLink> filteredContentDocumentLinksMRN = new List<ContentDocumentLink>();
        List<ContentDocumentLink> filteredContentDocumentLinksEng = new List<ContentDocumentLink>();
        
        for(ContentDocumentLink cdl : newDocList)
        {
            
            if(cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Managed_Repair_Network__c')
            {
                
                ContentDocumentIdsMRN.add(cdl.ContentDocumentId);
                contentDocumentIdsByLinkedEntityIdMRN.put(cdl.LinkedEntityId,cdl.ContentDocumentId);
                filteredContentDocumentLinksMRN.add(cdl);
            }
            
            if(cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Engineering__c')
            {
                contentDocumentIdsEng.add(cdl.ContentDocumentId);
                contentDocumentIdsByLinkedEntityIdEng.put(cdl.LinkedEntityId,cdl.ContentDocumentId);
                filteredContentDocumentLinksEng.add(cdl);
            }
        }
        system.debug('contentDocumentIdsMRN-->'+contentDocumentIdsMRN);
        system.debug('contentDocumentIdsEng-->'+contentDocumentIdsEng);
        system.debug('contentDocumentIdsByLinkedEntityIdMRN-->'+contentDocumentIdsByLinkedEntityIdMRN);
        system.debug('contentDocumentIdsByLinkedEntityIdEng-->'+contentDocumentIdsByLinkedEntityIdEng);
        system.debug('filteredContentDocumentLinksMRN-->'+filteredContentDocumentLinksMRN);
        system.debug('filteredContentDocumentLinksEng-->'+filteredContentDocumentLinksEng);
        Id orgWideEmailId = [SELECT Id FROM OrgWideEmailAddress WHERE Address = 'customercare@hancockclaims.com' LIMIT 1].Id;
        
        if(!contentDocumentIdsMRN.isEmpty())
        {
            
            
            Map<Id,ContentVersion> contentVersionsByContentDocumentIdsMRN= fetchContentVersion(contentDocumentIdsMRN, 'MRN');
            system.debug('contentVersionsByContentDocumentIdsMRN values size-->'+contentVersionsByContentDocumentIdsMRN.values().size());
            system.debug('contentVersionsByContentDocumentIdsMRN-->'+contentVersionsByContentDocumentIdsMRN);
            
            Map<Id,Managed_Repair_Network__c> mrnRecords = getMRNRecords(contentDocumentIdsByLinkedEntityIdMRN.keySet());
            system.debug('mrnRecords-->'+mrnRecords);
            
            Set<String> programManagerNames = new Set<String>();
            
            if(!mrnRecords.isEmpty())
            {
                
                for(Managed_Repair_Network__c mrn: mrnRecords.values())
                {
                    if(mrn.Program_Manager__c !=null)
                    {
                        programManagerNames.add(mrn.Program_Manager__c);
                    }
                }
                
            }
            system.debug('programManagerNames-->'+programManagerNames);
            Map<String,String> programManagerEmailByName = new Map<String,String>();
            if(!programManagerNames.isEmpty())
            {
                programManagerEmailByName = getProgramManagerUserEmail(programManagerNames);
            }
            system.debug('programManagerEmailByName-->'+programManagerEmailByName);
            List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
            
            
            if(!filteredContentDocumentLinksMRN.isEmpty() && !mrnRecords.isEmpty() && !contentVersionsByContentDocumentIdsMRN.isEmpty() && !programManagerEmailByName.isEmpty())
            {
                emailsToSend= buildEmails(filteredContentDocumentLinksMRN,mrnRecords,contentVersionsByContentDocumentIdsMRN,programManagerEmailByName,orgWideEmailId);
            }
            system.debug('emailsToSend-->'+emailsToSend);
            
            if(!emailsToSend.isEmpty())
            {
                Messaging.sendEmail(emailsToSend);
                system.debug(Limits.getEmailInvocations());
                
            }
        }
        if(!contentDocumentIdsEng.isEmpty())
        {
            
            Map<Id,ContentVersion> contentVersionsByContentDocumentIdsEng= fetchContentVersion(contentDocumentIdsEng, 'ENG');
            system.debug('contentVersionsByContentDocumentIdsEng-->'+contentVersionsByContentDocumentIdsEng);
            
            Map<Id,Engineering__c> engRecords = fetchEngineeringRecords(contentDocumentIdsByLinkedEntityIdEng.keySet());
            system.debug('engRecords-->'+engRecords);
            Set<String> programManagerNames = new Set<String>();
            if(!engRecords.isEmpty())
            {
                
                for(Engineering__c eng: engRecords.values())
                {
                    if(eng.Program_Manager__c !=null)
                    {
                        programManagerNames.add(eng.Program_Manager__c);
                    }
                }
                
            }
            system.debug('programManagerNames-->'+programManagerNames);
            Map<String,String> programManagerEmailByName = new Map<String,String>();
            if(!programManagerNames.isEmpty())
            {
                programManagerEmailByName = getProgramManagerUserEmail(programManagerNames);
            }
            system.debug('programManagerEmailByName-->'+programManagerEmailByName);
            
            List<Messaging.SingleEmailMessage> emailsToSend= new List<Messaging.SingleEmailMessage>();
            if(!filteredContentDocumentLinksEng.isEmpty() && !engRecords.isEmpty() && !contentVersionsByContentDocumentIdsEng.isEmpty() && !programManagerEmailByName.isEmpty())
            {
                emailsToSend= buildEmails(filteredContentDocumentLinksEng,engRecords,contentVersionsByContentDocumentIdsEng,programManagerEmailByName,orgWideEmailId);
            }
            system.debug('emailsToSend-->'+emailsToSend);
            
            if(!emailsToSend.isEmpty())
            {
                Messaging.sendEmail(emailsToSend);
                system.debug(Limits.getEmailInvocations());
            }
            
        }
    }
    private static Map<Id,ContentVersion> fetchContentVersion(Set<Id> contentDocIds, String typeOfAssignment)
    {
        Map<Id,ContentVersion> contentVersionByContentDocumentId = new Map<Id,ContentVersion>();
        String whereClause = ' WHERE ContentDocumentId IN :contentDocIds';
        if(typeOfAssignment == 'MRN'){
            whereClause += ' AND isSecured__c = false';
        }
        List<ContentVersion> cvList=  Database.query('SELECT Id, Title, FileType, isSecured__c, VersionData, ContentDocumentId FROM ContentVersion' + whereClause);
        
        
        for (ContentVersion cv : cvList)
        {
            contentVersionByContentDocumentId.put(cv.ContentDocumentId,cv);
        }
        return contentVersionByContentDocumentId;
    }
    
    public static Map<Id,Managed_Repair_Network__c> getMRNRecords(Set<Id> mrnIds)
    {
        Map<Id,Managed_Repair_Network__c> mrnRecsById = new Map<Id,Managed_Repair_Network__c>
            ([SELECT Id, Name, Program_Manager__c, Claim__c, Service_Provider_Name__c  
                                                        FROM Managed_Repair_Network__c 
                                                        WHERE Id in :mrnIds]);
        
        return mrnRecsById;
    }
    
    private static Map<Id,Engineering__c> fetchEngineeringRecords(Set<Id> engineeringIds)
    {
        Map<Id,Engineering__c> engRecordsById = new Map<Id,Engineering__c>(
            [SELECT Id, Name, Program_Manager__c, Claim__c, Selected_Engineering_Firm__r.Name  
                                                FROM Engineering__c WHERE Id in :engineeringIds]
            );
        
        return engRecordsById;
    }
    private static Map<String,String> getProgramManagerUserEmail(Set<String> programManagerNames)
    {
        
        Map<String,String> programManagerEmailByName = new Map<String,String>();
        
        List<User> userList = [SELECT Id, Name, Email,IsActive FROM User WHERE Name IN :programManagerNames AND IsActive = true];
        for(User usr: userList)
        {
            programManagerEmailByName.put(usr.Name,usr.Email);
        }
        
        return programManagerEmailByName;
    }
    
    private static List<Messaging.SingleEmailMessage> buildEmails(List<ContentDocumentLink> filteredContentDocumentLinksMRN, Map<Id,Managed_Repair_Network__c> mrnRecords, Map<Id,ContentVersion> contentVersionsByContentDocumentIdsMRN, Map<String,String> programManagerEmailByName, Id orgWideEmailId)
    {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        for(ContentDocumentLink cdl: filteredContentDocumentLinksMRN)
        {
            Managed_Repair_Network__c mrn = mrnRecords.get(cdl.LinkedEntityId);
            
            ContentVersion cv = contentVersionsByContentDocumentIdsMRN.get(cdl.ContentDocumentId);
            
            
            List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
            String toAddress = programManagerEmailByName.get(mrn.Program_Manager__c);
            
            String subject;
            String body = '';
            
            if(cv.FileType == 'SNOTE')
            {
                subject = mrn.Program_Manager__c+'– Note Added to HRN Online Claim ' + mrn.Claim__c+  '/ HRN '+ mrn.Name;
                
                String template =
                    'Dear {0},<br/><br/>' +
                    
                'This is to inform you that a user has added a note to the online claim {1} /HRN# {2}.<br/><br/>' +
                    
                '<b>Service Provider :</b> {3}<br/><br/>' +
                    
                '<b>Note:</b> {4}<br/><br/>' +
                    
                'Thank you for your support.<br/><br/>'+
                    'Best Regards,<br/>'+
                    '<b>Hancock Preferred Network – Vendor Portal Team</b>';
                Blob fileBlob = cv.VersionData;
                String noteText = fileBlob != null ? fileBlob.toString() : '[No note content]';
                
                body = String.format(template,
                new List<String>{
                    mrn.Program_Manager__c,
                    String.valueOf(mrn.Claim__c),
                    String.valueOf(mrn.Name),
                    mrn.Service_Provider_Name__c,
                noteText});
                
            }
            else
            {
                subject = mrn.Program_Manager__c+'– Document Uploaded to HRN Online Claim ' + mrn.Claim__c+  '/ HRN '+ mrn.Name;
                
                String template =
                    'Dear {0},<br/><br/>' +
                    
                'This is to inform you that a user has uploaded a document to the online claim {1} /HRN# {2}.<br/><br/>' +
                    
                '<b>Service Provider:</b> {3}<br/><br/>' +
                    
                'The document(s) uploaded by the user are attached for your reference.<br/><br/>' +
                    
                'Thank you for your support.<br/><br/>'+
                    'Best Regards,<br/>'+
                    '<b>Hancock Preferred Network – Vendor Portal Team</b>';
                
                
                body= String.format(
                    template,
                new List<String>{
                    mrn.Program_Manager__c,
                    String.valueOf(mrn.Claim__c),
                    String.valueOf(mrn.Name),
                    mrn.Service_Provider_Name__c
                });
                
                
                
                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.setFileName(cv.Title+'.'+cv.FileType.toLowerCase());
                attachment.setBody(cv.VersionData);
                attachments.add(attachment);
                
            }
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            email.setOrgWideEmailAddressId(orgWideEmailId);
            email.setToAddresses(new String[] { toAddress });
            email.setSubject(subject);
            email.setHtmlBody(body);
            if(!attachments.isEmpty())
            {
                email.setFileAttachments(attachments);
            }
            
            emailsToSend.add(email);
            
        }
        
        
        return emailsToSend;
    }
    
    private static List<Messaging.SingleEmailMessage> buildEmails(List<ContentDocumentLink> filteredContentDocumentLinksEng, Map<Id,Engineering__c> engRecords, Map<Id,ContentVersion> contentVersionsByContentDocumentIdsEng, Map<String,String> programManagerEmailByName, Id orgWideEmailId)
    {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        for(ContentDocumentLink cdl :filteredContentDocumentLinksEng)
        {
            Engineering__c eng = engRecords.get(cdl.LinkedEntityId);
            
            ContentVersion cv = contentVersionsByContentDocumentIdsEng.get(cdl.ContentDocumentId);
            
            
            List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
            String toAddress = programManagerEmailByName.get(eng.Program_Manager__c);
            
            String subject;
            String body = '';
            
            if(cv.FileType=='SNOTE')
            {
                subject = eng.Program_Manager__c+'– Note Added to HRN Online Claim ' + eng.Claim__c+  '/ HRN '+ eng.Name;
                
                String template =
                    'Dear {0},<br/><br/>' +
                    
                'This is to inform you that a user has added a note to the online claim {1} /HRN# {2}.<br/><br/>' +
                    
                '<b>Service Provider :</b> {3}<br/><br/>' +
                    
                '<b>User Who Added Note :</b> {4} {5}<br/><br/>' +
                    
                '<b>Note:</b> {6}<br/><br/>' +
                    
                'Thank you for your support.<br/><br/>'+
                    'Best Regards,<br/>'+
                    '<b>Hancock Preferred Network – Vendor Portal Team</b>';
                Blob fileBlob = cv.VersionData;
                String noteText = fileBlob != null ? fileBlob.toString() : '[No note content]';
                
                body = String.format(template,
                new List<String>{
                    eng.Program_Manager__c,
                    String.valueOf(eng.Claim__c),
                    String.valueOf(eng.Name),
                    eng.Selected_Engineering_Firm__r.Name,
                    UserInfo.getFirstName(),
                    UserInfo.getLastName(),
                noteText});
                
                
            }
            else
            {
                subject = eng.Program_Manager__c+'– Document Uploaded to HRN Online Claim ' + eng.Claim__c+  '/ HRN '+ eng.Name;
                
                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.setFileName(cv.Title+'.'+cv.FileType.toLowerCase());
                attachment.setBody(cv.VersionData);
                attachments.add(attachment);
                
                String template =
                    'Dear {0},<br/><br/>' +
                    
                'This is to inform you that a user has uploaded a document to the online claim {1} /HRN# {2}.<br/><br/>' +
                    
                '<b>Engineering Firm:</b> {3}<br/><br/>' +
                    
                '<b>User Who Uploaded Document:</b> {4} {5}<br/><br/>' +
                    
                'The document(s) uploaded by the user are attached for your reference.<br/><br/>' +
                    
                'Thank you for your support.<br></br>'+
                    'Best Regards,<br/>'+
                    '<b>Hancock Preferred Network – Vendor Portal Team</b>';
                
                body = String.format(
                    template,
                new List<String>{
                    eng.Program_Manager__c,
                    String.valueOf(eng.Claim__c),
                    String.valueOf(eng.Name),
                    eng.Selected_Engineering_Firm__r.Name,
                    UserInfo.getFirstName(),
                    UserInfo.getLastName()
                }
                );
                
                
            }
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            email.setOrgWideEmailAddressId(orgWideEmailId);
            email.setToAddresses(new String[] { toAddress });
            email.setSubject(subject);
            email.setHtmlBody(body);
            if(!attachments.isEmpty())
            {
                email.setFileAttachments(attachments);
            }
            
            emailsToSend.add(email);
        }
        
        
        return emailsToSend;
    }
    
}