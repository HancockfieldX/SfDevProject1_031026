public without sharing class VendorPortalComponentController {
    
    private static final Integer PASSWORD_LENGTH = 8;
    private static final String PORTAL_URL = System.Label.VendorPortalSite_BaseURL + '/vendorportal/s/';
    private static final String SUPPORT_EMAIL = 'vendorupdates@hancockclaims.com';
    private static final String HANCOCK_LOGO = System.Label.Hancock_Logo_Horizantal;
    private static final List<String> OPEN_STATUS = new List<String>{'Waiting for Customer Response','Inspection Set','Inspection Complete','Pending Report','Pending Budget Approval','Review','Submitted','Invoiced','Internal QA','Pending Quality Revisions - Report','Pending Quality Revisions - Invoice','Update Requested - No Acceptance','Update Requested - Inspection Not Scheduled','Update Requested - Report Not Received','Update Requested - Invoice Not Received','Awaiting Adjuster Response','New- Pending Manager Approval','Ready to Pay','Awaiting Payment','Appraisal Update Requested - No Acceptance','Appraisal Update Requested - Insured Appraiser Information Missing','2nd Appraisal Update Requested - Insured Appraiser Information Missing','Appraisal Update Requested - No Umpire Information Received','Appraisal Update Requested - Inspection Not Scheduled','Appraisal Update Requested - Report Update Requested','Appraisal Update Requested - Expected Report Not Received','Accepted and appraiser name is filled','Update Requested Inspection Not Scheduled','Appraisal Update Requested - Inspection Not Set','Umpire Selection Pending','Umpire Selected - Inspection Date Not Set','UW Roof Update Requested - Report Update Requested','UW Roof Update Requested - Expected Report Not Received','UW Roof Update Requested Inspection Not Scheduled','Inspection Pending','Inspected','Awaiting Payment from Vendor','On Hold','Reopened Due to Warranty'};
                 
    @AuraEnabled
    public static String encodeString(String encodingString) {
        return MyEncodingUtil.encodeString(encodingString);
    }
    @AuraEnabled(cacheable=true)
    public static String decodeString(String encodedString) {
        return MyEncodingUtil.decodeString(encodedString);
    }

    @AuraEnabled
    public static Boolean getUserType(String encryptedContactId) {
        String contactId = MyEncodingUtil.decodeString(encryptedContactId);
        Contact c = [SELECT Id, Service_Provider__c, Portal_Admin__c, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];
        return c.Portal_Admin__c;
    }
    
    @AuraEnabled
    public static Map<String, String> getNames(String encryptedAccountId, String encryptedProviderId, String encryptedContactId) {
        Map<String, String> names = new Map<String, String>();
        if (String.isNotBlank(encryptedAccountId)) {
            String accountId = MyEncodingUtil.decodeString(encryptedAccountId);
            Account a = [SELECT Id, Name FROM Account WHERE Id = :accountId LIMIT 1];
            names.put('companyName', a.Name);
        }
        if (String.isNotBlank(encryptedProviderId)) {
            String providerId = MyEncodingUtil.decodeString(encryptedProviderId);
            Service_Provider_Questionnaire__c sp = [SELECT Id, Name FROM Service_Provider_Questionnaire__c WHERE Id = :providerId LIMIT 1];
            names.put('companyName', sp.Name);
        }
        if (String.isNotBlank(encryptedContactId)) {
            String contactId = MyEncodingUtil.decodeString(encryptedContactId);
            Contact c = [SELECT Id, Name, FirstName, LastName FROM Contact WHERE Id = :contactId LIMIT 1];
            names.put('userName', c.Name);
        }
        return names;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<SObject> getClaims(String encryptedId, String type, String recordType) {
        if (String.isBlank(encryptedId) || String.isBlank(recordType)) {
            return new List<SObject>();
        }
        String decodedId = MyEncodingUtil.decodeString(encryptedId);
        String query = '';
        String whereClause = '';
        
        List<Service_Provider_Questionnaire__c> allServiceProviders = [SELECT Id FROM Service_Provider_Questionnaire__c where 
                                                                       Id=:decodedId 
                                                                       or Parent_Service_Provider__c=:decodedId
                                                                       or Parent_Service_Provider__r.Parent_Service_Provider__c =: decodedId
                                                                      ];
        
        List<Engineering_Firms__c> allEngineeringFirms = [SELECT Id FROM Engineering_Firms__c where 
                                                          Engineer_Account__c=:decodedId 
                                                          or Parent_Engineering_Firm__r.Engineer_Account__c=:decodedId
                                                          or Parent_Engineering_Firm__r.Parent_Engineering_Firm__r.Engineer_Account__c =: decodedId
                                                         ];
        
        if (recordType == 'MRN') {
            whereClause = 'CreatedDate >= LAST_N_YEARS:2 AND Service_Provider__c IN :allServiceProviders';
            if (type == 'open') {
                whereClause += ' AND PRN_Claim_Status__c IN (\'Contractor Accepted\',\'Customer Contacted\',\'Inspection Pending\',\'Pending Client Approval\',\'Awaiting Payment from Vendor\',\'Inspected\',\'Estimate in QA \',\'QA Revisions Pending \',\'QA Rejected \',\'Estimate Approved \',\'Job Start Pending \',\'Job in Progress \',\'Awaiting Payment\',\' Ready To pay \',\'Subrogation\',\'On Hold\',\'Reopened Due to Warranty Issue\')';
            } else if (type == 'closed') {
                whereClause += ' AND PRN_Claim_Status__c = \'Closed\'';
            } else if (type == 'action') {
                whereClause += ' AND PRN_Claim_Status__c = \'New\'';
            }
            
            query = 'SELECT Id, Case__c, Name, PRN_Claim_Status__c, Claim__c, Claim_Job_Type__c, ' +
                'Policyholder_Owner_Name__c, CreatedDate, PRN_Vendor_Page_Link__c ' +
                'FROM Managed_Repair_Network__c WHERE ' + whereClause + ' ORDER BY CreatedDate DESC';
            
        } else if (recordType == 'ENG') {
            whereClause = 'CreatedDate >= LAST_N_YEARS:2 AND Selected_Engineering_Firm__c IN :allEngineeringFirms';
            if (type == 'open') {
                whereClause += ' AND (Status__c IN :OPEN_STATUS OR Status__c = \'Accepted\')';
            } else if (type == 'closed') {
                whereClause += ' AND Status__c = \'Closed\'';
            } else if (type == 'action') {
                whereClause += ' AND Status__c = \'New\'';
            }
            
            query = 'SELECT Id, Name, Case__c, Claim__c, Claim_Number__c, Status__c, Policyholder_Owner_Name__c, ' +
                'Engineering_Portal_Link__c, CreatedDate ' +
                'FROM Engineering__c WHERE ' + whereClause + ' ORDER BY CreatedDate DESC';
        }
        return Database.query(query);
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts(String encryptedProviderId, String encryptedAccountId, String encryptedContactId) {
        String providerId;
        String accountId;
        String contactId;
        
        if (encryptedProviderId == null && encryptedAccountId == null) {
            return new List<Contact>();
        }
        if (String.isNotBlank(encryptedProviderId)) {
            providerId = MyEncodingUtil.decodeString(encryptedProviderId);
        }
        if (String.isNotBlank(encryptedAccountId)) {
            accountId = MyEncodingUtil.decodeString(encryptedAccountId);
        }
        if (String.isNotBlank(encryptedContactId)) {
            contactId = MyEncodingUtil.decodeString(encryptedContactId);
        }
        
        List<String> andParts = new List<String>();
        List<String> orParts  = new List<String>();
        
        if (providerId != null) {
            orParts.add('Service_Provider__c = :providerId');
        }
        if (accountId != null) {
            orParts.add('AccountId = :accountId');
        }
        if (!orParts.isEmpty()) {
            andParts.add( (orParts.size() > 1)
                         ? '(' + String.join(orParts, ' OR ') + ')'
                         : orParts[0]
                        );
        }
        if (contactId != null) {
            andParts.add('Id != :contactId');
        }
        String soql =
            'SELECT Id, FirstName, LastName, Phone, Email, Portal_Enable__c ' +
            'FROM Contact WHERE ' + String.join(andParts, ' AND ') +
            ' ORDER BY FirstName ASC';
        return Database.query(soql);
    }
    
    @AuraEnabled
    public static String resetPortalPassword(String email, String oldPwd, String newPwd) {
        List<Contact> contacts = [SELECT Id, portal_password__c FROM Contact WHERE Email = :email LIMIT 1];
        if (contacts.isEmpty()) return 'User not found';
        
        Contact c = contacts[0];
        if (c.portal_password__c != oldPwd) return 'Old password is incorrect';
        try{
            c.portal_password__c = newPwd;
            update c;
        } catch (Exception e) {
            return e.getMessage();
        }
        return 'Success';
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getDashboardStats(String encryptedAccountOrProviderId) {
        Id providerId = (Id)MyEncodingUtil.decodeString(encryptedAccountOrProviderId);
        Map<String, Integer> stats = new Map<String, Integer>();
        if (providerId == null) {
            return stats;
        }
        String objectBaseType  = providerId.getSObjectType().getDescribe().getName();
        Boolean isERN = (objectBaseType=='Account');
        List<Service_Provider_Questionnaire__c> allServiceProviders = [SELECT Id FROM Service_Provider_Questionnaire__c where 
                                                                       Id=:providerId 
                                                                       or Parent_Service_Provider__c=:providerId
                                                                       or Parent_Service_Provider__r.Parent_Service_Provider__c =: providerId
                                                                      ];
        
        List<Engineering_Firms__c> allEngineeringFirms = [SELECT Id FROM Engineering_Firms__c where 
                                                          Engineer_Account__c=:providerId 
                                                          or Parent_Engineering_Firm__r.Engineer_Account__c=:providerId
                                                          or Parent_Engineering_Firm__r.Parent_Engineering_Firm__r.Engineer_Account__c =: providerId
                                                         ];
        
        stats.put('TotalAssignments',
                  isERN ?
                  [SELECT count() FROM Engineering__c WHERE CreatedDate >= LAST_N_YEARS:2 AND Status__c IN ('Accepted','Waiting for Customer Response','Inspection Set','Inspection Complete','Pending Report','Pending Budget Approval','Review','Submitted','Invoiced','Internal QA','Pending Quality Revisions - Report','Pending Quality Revisions - Invoice','Update Requested - No Acceptance','Update Requested - Inspection Not Scheduled','Update Requested - Report Not Received','Update Requested - Invoice Not Received','Awaiting Adjuster Response','New- Pending Manager Approval','Ready to Pay','Awaiting Payment','Appraisal Update Requested - No Acceptance','Appraisal Update Requested - Insured Appraiser Information Missing','2nd Appraisal Update Requested - Insured Appraiser Information Missing','Appraisal Update Requested - No Umpire Information Received','Appraisal Update Requested - Inspection Not Scheduled','Appraisal Update Requested - Report Update Requested','Appraisal Update Requested - Expected Report Not Received','Accepted and appraiser name is filled','Update Requested Inspection Not Scheduled','Appraisal Update Requested - Inspection Not Set','Umpire Selection Pending','Umpire Selected - Inspection Date Not Set','UW Roof Update Requested - Report Update Requested','UW Roof Update Requested - Expected Report Not Received','UW Roof Update Requested Inspection Not Scheduled','Inspection Pending','Inspected','Awaiting Payment from Vendor','On Hold','Reopened Due to Warranty','New','Closed','Contractor Accepted') AND Selected_Engineering_Firm__c IN :allEngineeringFirms] :
                  [SELECT count() FROM Managed_Repair_Network__c WHERE CreatedDate >= LAST_N_YEARS:2 AND PRN_Claim_Status__c IN ('Customer Contacted','Inspection Pending','Pending Client Approval','Awaiting Payment from Vendor','Inspected','Estimate in QA ','QA Revisions Pending ','QA Rejected ','Estimate Approved ','Job Start Pending ','Job in Progress ','Awaiting Payment',' Ready To pay ','Subrogation','On Hold','Reopened Due to Warranty Issue','New','Closed','Contractor Accepted') AND Service_Provider__c IN :allServiceProviders]
                 );
        stats.put('OpenAssignments',
                  isERN ?
                  [SELECT count() FROM Engineering__c WHERE CreatedDate >= LAST_N_YEARS:2 AND Status__c IN: OPEN_STATUS AND Selected_Engineering_Firm__c IN :allEngineeringFirms] :
                  [SELECT count() FROM Managed_Repair_Network__c WHERE CreatedDate >= LAST_N_YEARS:2 AND PRN_Claim_Status__c IN ('Customer Contacted','Inspection Pending','Pending Client Approval','Awaiting Payment from Vendor','Inspected','Estimate in QA ','QA Revisions Pending ','QA Rejected ','Estimate Approved ','Job Start Pending ','Job in Progress ','Awaiting Payment',' Ready To pay ','Subrogation','On Hold','Reopened Due to Warranty Issue') AND Service_Provider__c IN :allServiceProviders]
                 );
        stats.put('AcceptedAssignments',
                  isERN ?
                  [SELECT count() FROM Engineering__c WHERE CreatedDate >= LAST_N_YEARS:2 AND Status__c = 'Accepted' AND Selected_Engineering_Firm__c IN :allEngineeringFirms] :
                  [SELECT count() FROM Managed_Repair_Network__c WHERE CreatedDate >= LAST_N_YEARS:2 AND PRN_Claim_Status__c = 'Contractor Accepted' AND Service_Provider__c IN :allServiceProviders]
                 );
        stats.put('PendingAssignments',
                  isERN ?
                  [SELECT count() FROM Engineering__c WHERE CreatedDate >= LAST_N_YEARS:2 AND Status__c = 'New' AND Selected_Engineering_Firm__c IN :allEngineeringFirms] :
                  [SELECT count() FROM Managed_Repair_Network__c WHERE CreatedDate >= LAST_N_YEARS:2 AND PRN_Claim_Status__c = 'New' AND Service_Provider__c IN :allServiceProviders]
                 );
        stats.put('ClosedAssignments',
                  isERN ?
                  [SELECT count() FROM Engineering__c WHERE CreatedDate >= LAST_N_YEARS:2 AND Status__c = 'Closed' AND Selected_Engineering_Firm__c IN :allEngineeringFirms] :
                  [SELECT count() FROM Managed_Repair_Network__c WHERE CreatedDate >= LAST_N_YEARS:2 AND PRN_Claim_Status__c = 'Closed' AND Service_Provider__c IN :allServiceProviders]
                 );
        
        return stats;
    }     
    
    @AuraEnabled
    public static Map<String, String> getDecryptedIds(String encryptedAccountId, String encryptedProviderId) {
        Map<String, String> decryptedIds = new Map<String, String>();
        
        decryptedIds.put('accountId', '');
        decryptedIds.put('providerId', '');
        
        if (String.isNotBlank(encryptedAccountId)) {
            try {
                decryptedIds.put('accountId', MyEncodingUtil.decodeString(encryptedAccountId));
            } catch (Exception e) {
                decryptedIds.put('accountId', '');
            }
        }
        if (String.isNotBlank(encryptedProviderId)) {
            try {
                decryptedIds.put('providerId', MyEncodingUtil.decodeString(encryptedProviderId));
            } catch (Exception e) {
                decryptedIds.put('providerId', '');
            }
        }
        return decryptedIds;
    }
    
    @AuraEnabled(cacheable=true)
    public static Boolean isPGLinked(String recordId) {
        recordId = MyEncodingUtil.decodeString(recordId);
        try{
            List<Profile__c> PGProfile = [SELECT Id FROM Profile__c WHERE Service_Provider__c = :recordId];
            if(PGProfile.isEmpty()){
                return false;
            }
            return true;
        } catch (Exception e) {
            return false;
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Service_Provider_Zip_Code_Junction__c> getZipcodes(
        String recordId,
        Integer pageNumber,
        Integer pageSize,
        String searchKey
    ) {
        System.debug('recordId---'+ recordId);
        System.debug('pageNumber---'+ pageNumber);
        System.debug('pageSize---'+ pageSize);
        System.debug('searchKey---'+ searchKey);
        if (String.isBlank(recordId)) {
            return new List<Service_Provider_Zip_Code_Junction__c>();
        }
        recordId = MyEncodingUtil.decodeString(recordId);
        System.debug('recordId222---'+ recordId);
        Integer offset = (pageNumber - 1) * pageSize;
        String search = '%' + (searchKey != null ? searchKey : '') + '%';
        System.debug('offset---'+ offset);
        System.debug('search---'+ search);
        
        String query =
            'SELECT Id, Is_Active__c, Zip_Code__c, ' +
            'Zip_Code__r.Name, Zip_Code__r.City__c, ' +
            'Zip_Code__r.County__c, Zip_Code__r.State__c ' +
            'FROM Service_Provider_Zip_Code_Junction__c ' +
            'WHERE Service_Provider__c = :recordId ' +
            'AND (Zip_Code__r.Name LIKE :search OR ' +
            'Zip_Code__r.City__c LIKE :search OR ' +
            'Zip_Code__r.County__c LIKE :search OR ' +
            'Zip_Code__r.State__c LIKE :search) ' +
            'ORDER BY Zip_Code__r.Name ASC ' +
            'LIMIT :pageSize OFFSET :offset';
        
        return Database.query(query);
    }
    
    @AuraEnabled(cacheable=true)
    public static Integer getZipcodesCount(String recordId, String searchKey) {
        recordId = MyEncodingUtil.decodeString(recordId);
        String search = '%' + (searchKey != null ? searchKey : '') + '%';
        return [SELECT COUNT() FROM Service_Provider_Zip_Code_Junction__c WHERE Service_Provider__c = :recordId AND (Zip_Code__r.Name LIKE :search OR Zip_Code__r.City__c LIKE :search OR Zip_Code__r.County__c LIKE :search OR Zip_Code__r.State__c LIKE :search)];
    }
    
    @AuraEnabled
    public static String updateZipcodes(List<String> zipcodeIds, String action, String encryptedContactId) {
        if (zipcodeIds == null || zipcodeIds.isEmpty() || String.isBlank(action)) {
            return 'Invalid request';
        }
        try{
            List<Service_Provider_Zip_Code_Junction__c> zipcodesToUpdate = new List<Service_Provider_Zip_Code_Junction__c>();
            List<Service_Provider_Zip_Code_Junction__c> zipcodesToDelete = new List<Service_Provider_Zip_Code_Junction__c>();
            
            
            
            List<Service_Provider_Zip_Code_Junction__c> zipcodes = [
                SELECT Id, Is_Active__c,Zip_Code__r.Name,Service_Provider__r.Name
                FROM Service_Provider_Zip_Code_Junction__c 
                WHERE Id IN :zipcodeIds
            ];
            //C.J changes 
            //Email method argument preparation
            String serviceProviderName = String.isBlank(zipcodes[0].Service_Provider__r.Name) ? 'N/A' : zipcodes[0].Service_Provider__r.Name;
            String contactId =  MyEncodingUtil.decodeString(encryptedContactId);
            List<String> zipCodeNamesActivated = new List<String>();
            List<String> zipCodeNamesDeactivated = new List<String>();
            List<String> zipCodeNamesDeleted = new List<String>();
            
            for (Service_Provider_Zip_Code_Junction__c zipcode : zipcodes) {
                if (action.equalsIgnoreCase('makeActive')) {
                    if (zipcode.Is_Active__c == false) {    
                        zipcode.Is_Active__c = true;
                        zipcodesToUpdate.add(zipcode);
                        zipCodeNamesActivated.add(zipcode.Zip_Code__r.Name);
                    }
                } else if (action.equalsIgnoreCase('makeInactive')) {
                    if (zipcode.Is_Active__c == true) {
                        zipcode.Is_Active__c = false;
                        zipcodesToUpdate.add(zipcode);
                        zipCodeNamesDeactivated.add(zipcode.Zip_Code__r.Name);
                    }
                } else if (action.equalsIgnoreCase('delete')) {
                    zipcodesToDelete.add(zipcode);
                    zipCodeNamesDeleted.add(zipcode.Zip_Code__r.Name);
                }
            }
            if (zipcodesToDelete.size() > 0) {
                delete zipcodesToDelete;
            }
            if (zipcodesToUpdate.size() > 0) {
                update zipcodesToUpdate;
            }
            sendEmailOnServiceCoverageChange(zipCodeNamesActivated,zipCodeNamesDeactivated,zipCodeNamesDeleted,serviceProviderName,contactId);
            return 'Success';
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in updateZipcodes: ' + e.getMessage());
            return e.getMessage();
        }
    }
    public static void sendEmailOnServiceCoverageChange(List<String> activatedZips, List<String> deactivatedZips, List<String> deletedZips, String serviceProviderName, String contactId)
    {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        
        List<Contact> con = [Select Id, Email,Name From Contact Where Id =: contactId];
        String updatedByEmail = con[0].Email ?? 'N/A';
        String updatedByName = con[0].Name ?? 'N/A';

        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'vendorupdates@hancockclaims.com'];
        Map<String, Global_Constant__mdt> mapGlobalConstants = Global_Constant__mdt.getAll();
        List<String> vendorUpdatesEmail = mapGlobalConstants.get('VendorUpdates_Email').Value__c.split(',');
        
        String subject = 'Service Coverage Updated in Vendor Portal for'+serviceProviderName;
        String activatedZipCodes = listToStringOrNA(activatedZips, ', ');
        String deactivatedZipCodes = listToStringOrNA(deactivatedZips, ', ');
        String deletedZipCodes = listToStringOrNA(deletedZips, ', ');
        
        String template = 
            'Hello Team,<br/><br/>' +

            'A vendor admin user has updated <b>service coverage</b> information in the Vendor Portal.<br/><br/>' +
            'Please review the changes below:<br/><br/>' +

            '<b>Service Provider Name:</b> {0}<br/><br/>' +
            '<b>Activated Zip Codes:</b> {1}<br/><br/>' +
            '<b>Deactivated Zip Codes:</b> {2}<br/><br/>' +
            '<b>Deleted Zip Codes:</b> {3}<br/><br/>' +
            '<b>Updated By:</b> <br/><br/>' +
            '&nbsp;&nbsp;&nbsp;Name: {4}<br/><br/>'+
            '&nbsp;&nbsp;&nbsp;Email: {5}<br/><br/>'+
            '<b>Date & Time:</b> {6}<br/><br/>' +    
            'This is an automated notification.<br/><br/>' +
            'Thank you,<br/>' +
            '<b>Vendor Portal System</b>';
        String body = String.format(template, new List<String>{
            serviceProviderName,
            activatedZipCodes,
            deactivatedZipCodes,
            deletedZipCodes,
            updatedByName,
            updatedByEmail,
            String.valueOf(System.now())
        }); 
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            //TO DO 
            if (!orgWideEmailAddresses.isEmpty()) {
                mail.setOrgWideEmailAddressId(orgWideEmailAddresses.get(0).Id);
            }
            // TO DO 
            if(!vendorUpdatesEmail.isEmpty())
            {
                mail.setToAddresses(vendorUpdatesEmail);
            }
            
            mail.setSubject(subject);
            mail.setHtmlBody(body);
            mail.setSaveAsActivity(false);
            emailsToSend.add(mail);

        if (!emailsToSend.isEmpty()) {
            Messaging.sendEmail(emailsToSend);
        }
    }

    //utility method
    public static String listToStringOrNA(List<String> values, String separator) {
        return (values == null || values.isEmpty()) 
            ? 'N/A' 
            : String.join(values, separator);
    }
    
    // ENG Unread Notifications
    public class NoteRowDTO {
        @AuraEnabled public Id versionId;
        @AuraEnabled public Id docId;
        @AuraEnabled public String title;
        @AuraEnabled public String body;
        @AuraEnabled public Datetime createdDate;
        @AuraEnabled public String engId;
        @AuraEnabled public String engName;
        @AuraEnabled public String claimNumber;
        @AuraEnabled public String caseId;

        public NoteRowDTO() {
            this.versionId = null;
            this.docId = null;
            this.title = null;
            this.body = null;
            this.createdDate = null;
            this.engId = null;
            this.engName = null;
            this.claimNumber = null;
            this.caseId = null;
        }
    }
    @AuraEnabled(cacheable=true)
    public static List<NoteRowDTO> getUnreadNotifications(String encryptedAccountId) {
        String accountId = MyEncodingUtil.decodeString(encryptedAccountId);
        System.debug('accountId---'+ accountId);
        
        Map<Id, Engineering__c> engMap = new Map<Id, Engineering__c>([
            SELECT Id, Name, Claim_Number__c, Case__c, Case__r.Id
            FROM Engineering__c
            WHERE CreatedDate >= LAST_N_YEARS:2
            AND Status__c IN ('Accepted and further status','New','Closed','Accepted')
            AND Selected_Engineering_Firm__r.Engineer_Account__c = :accountId
        ]);
        System.debug('engMap---'+ engMap);
        if (engMap.isEmpty()) return new List<NoteRowDTO>();
        
        Set<Id> contentDocumentIds = new Set<Id>();
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :engMap.keySet()
            ORDER BY SystemModstamp DESC
        ];
        for (ContentDocumentLink l : links) {
            contentDocumentIds.add(l.ContentDocumentId);
        }
        System.debug('links---'+ links);
        if (links.isEmpty()) return new List<NoteRowDTO>();
        
        Map<Id, ContentVersion> latestVersByDoc = new Map<Id, ContentVersion>([
            SELECT Id, Title, ContentDocumentId, CreatedDate, Read_By_Vendor__c
            FROM ContentVersion
            WHERE Read_By_Vendor__c = false
            AND ContentDocumentId IN : contentDocumentIds
            AND isLatest = true
            ORDER BY CreatedDate DESC
        ]);
        System.debug('latestVersByDoc---'+ latestVersByDoc);
        if (latestVersByDoc.isEmpty()) return new List<NoteRowDTO>();

        Map<Id, ContentVersion> contentVersionByCDId = new Map<Id, ContentVersion>();
        for (ContentVersion cv : latestVersByDoc.values()) {
            contentVersionByCDId.put(cv.ContentDocumentId, cv);
        }

        System.debug('contentVersionByCDId---'+ contentVersionByCDId);
        Map<Id, ContentNote> noteByDoc = new Map<Id, ContentNote>([
            SELECT Id, Content
            FROM ContentNote
            WHERE Id IN :contentVersionByCDId.keySet()
            ORDER BY CreatedDate DESC
        ]);
        System.debug('noteByDoc---'+ noteByDoc);
        List<NoteRowDTO> rows = new List<NoteRowDTO>();
        for (ContentDocumentLink l : links) {
            ContentVersion cv = contentVersionByCDId.get(l.ContentDocumentId);
            if (cv == null) continue;
            Engineering__c eng = engMap.get(l.LinkedEntityId);
            
            NoteRowDTO row = new NoteRowDTO();
            row.versionId   = cv.Id;
            row.docId       = cv.ContentDocumentId;
            row.title       = cv.Title;
            row.body        = noteByDoc.containsKey(cv.ContentDocumentId)
                ? noteByDoc.get(cv.ContentDocumentId).Content.toString()
                : null;
            row.createdDate = cv.CreatedDate;
            row.engId       = eng != null ? MyEncodingUtil.encodeString(eng.Id) : null;
            row.engName     = eng != null ? eng.Name : null;
            row.claimNumber = eng != null ? eng.Claim_Number__c : null;
            row.caseId   = eng != null ? MyEncodingUtil.encodeString(eng.Case__r.Id) : null;
            
            rows.add(row);
        }
        System.debug('rows---'+ rows);
        return rows;
    }

    @AuraEnabled
    public static void updateMarkAsRead(List<String> versionIds) {
        try{
        System.debug('versionIds---'+ versionIds);
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:ION_Self_Callout/services/apexrest/vendorportal/updateContentNotes');
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            if(versionIds.size() > 5){
                request.setTimeout(60000);
            }
            Map<String, Object> payload = new Map<String, Object>{
                'versionIds' => versionIds
            };
            request.setBody(JSON.serialize(payload));
            HttpResponse response = http.send(request);

            System.debug('response---'+ response);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in updateMarkAsRead: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    // ENG Unread Notifications ----- END -----
    
    
    // USER MANAGEMENT   ----- START -----
    @AuraEnabled
    public static String processUserManagement(String action, List<String> contactIds) {
        if (action == 'add') {
            String errorMessage = '<span style="color: red;"><b>ERROR</b></span><br>' +
            'We were unable to complete the request due to a system error. <br>' +
            'Please try again later. If the issue persists, contact the Vendor Management Team. <br><br> Error: ';
        
            String successEnableMessage = '<span style="color: green;"><b>SUCCESS</b></span><br>' +
            'The selected user(s) have been successfully enabled for the Vendor Portal.<br>' +
            'All user(s) will receive an email with instructions on how to log in to the portal.<br>' +
            'If you encounter any issues, please contact the Vendor Management Team.';

            List<Contact> contacts = [
                SELECT Id, Portal_Enable__c, Portal_Admin__c
                FROM Contact
                WHERE Id IN :contactIds
            ];
            if(contacts.isEmpty()){
                return errorMessage + 'No contacts found to update';
            }
            try{
                for(Contact contact : contacts){
                    if(contact.Portal_Enable__c == false){
                        contact.Portal_Enable__c = true;
                    }
                }
                update contacts;
                return successEnableMessage;
            } catch (Exception e) {
                return errorMessage + e.getMessage();
            }
        }
        if (action == 'remove') {
            return disablePortalAccessService(contactIds);
        }
        return '';
    }
    public static void enablePortalAccessService(List<Id> contactIds) {
        try {
            Map<Id, String> contactIdToPasswordMap = new Map<Id, String>();
            
            List<Contact> contactsToUpdate = [
                SELECT Id, Email, Portal_Enable__c, Portal_Password__c, Name, Portal_Admin__c
                FROM Contact
                WHERE Id IN :contactIds
            ];
            
            for (Contact contact : contactsToUpdate) {
                String password = VendorPortalLoginController.passwordGenerator(PASSWORD_LENGTH);
                contact.Portal_Password__c = password;
                contactIdToPasswordMap.put(contact.Id, password);
            }
            
            update contactsToUpdate;
            
            if (!contactIdToPasswordMap.isEmpty()) {
                sendEmails(contactIdToPasswordMap);
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in processContacts: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    private static void sendEmails(Map<Id, String> contactIdToPasswordMap) {
        try {
            List<Contact> contacts = [
                SELECT Id, Email, Name, Portal_Admin__c
                FROM Contact
                WHERE Id IN :contactIdToPasswordMap.keySet()
            ];
            List<OrgWideEmailAddress> orgWideEmailAddresses = [
                SELECT Id, Address
                FROM OrgWideEmailAddress
                WHERE Address = 'vendorupdates@hancockclaims.com'
            ];
            List<StaticResource> adminInstructionsDoc = [
                SELECT Id, Body
                FROM StaticResource
                WHERE Name = 'VendorPortalAdminWelcomeEmailDocAttachment'
            ];
            Blob adminInstructionsBlob = null;
            if(!adminInstructionsDoc.isEmpty()){
                adminInstructionsBlob = adminInstructionsDoc[0].Body;
            }
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            for (Contact contact : contacts) {
                String password = contactIdToPasswordMap.get(contact.Id);
                String htmlBody = generateEmailBody(contact.Email, password);
                
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                email.setToAddresses(new List<String>{contact.Email});
                email.setSubject('Welcome to the Hancock Vendor Portal');
                if(contact.Portal_Admin__c == true && adminInstructionsBlob != null){
                    Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                    efa.setFileName('Admin_Instructions.pdf');
                    efa.setBody(adminInstructionsBlob);
                    efa.setContentType('application/pdf');
                    email.setFileAttachments(new List<Messaging.EmailFileAttachment>{ efa });
                }
                email.setHtmlBody(htmlBody);
                email.setSaveAsActivity(true);
                email.setTargetObjectId(contact.Id);
                emails.add(email);
            }
            
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails);
            }
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Email Error: ' + e.getMessage());
        }
    }
    private static String generateEmailBody(String email, String password) {
        return ''
            + '<html>'
            + '<style type="text/css">'
            + 'body { font-family: system-ui, sans-serif; line-height: 1.5; }'
            + '</style>'
            + '<body>'
            + '<p><strong>Welcome to the Hancock Vendor Portal!</strong></p>'
            + '<p>Your account has been created by Hancock Claims Consultants.</p>'
            + '<p><strong>Your Credentials:</strong></p>'
            + '<ul>'
            + '<li><strong>Username:</strong> ' + email + '</li>'
            + '<li><strong>Password:</strong> ' + password + '</li>'
            + '</ul>'
            + '<p><a href="' + PORTAL_URL + '" target="_blank">Click here to access the Vendor Portal</a></p>'
            + '<p>If you need assistance, please contact us at <a href="mailto:' + SUPPORT_EMAIL + '">' + SUPPORT_EMAIL + '</a></p>'
            + '<p>Thank you,<br/>The Hancock Claims Consultants Team</p>'
            + '<a href="https://hancockclaims.com/" target="_blank">'
            + '<img src="' + HANCOCK_LOGO + '" alt="Hancock Claims Consultants" width="200"/>'
            + '</a>'
            + '</body></html>';
    }
    private static String disablePortalAccessService(List<Id> contactIds){
        String errorMessage = '<span style="color: red;"><b>ERROR</b></span><br>' +
            'We were unable to complete the request due to a system error. <br>' +
            'Please try again later. If the issue persists, contact the Vendor Management Team. <br><br> Error: ';
        
        String successDisableMessage = '<span style="color: green;"><b>SUCCESS</b></span><br>' +
            'The selected user(s) have been successfully disabled for the Vendor Portal.<br>' +
            'If you encounter any issues, please contact the Vendor Management Team.';
        
        List<Contact> contactsToUpdate = new List<Contact>();
        try {
            if (contactIds.isEmpty()) {
                System.debug(LoggingLevel.ERROR, 'Contact IDs list is empty');
                return errorMessage + 'Contact IDs list is empty';
            }
            
            List<Contact> contacts = [
                SELECT Id, Portal_Enable__c
                FROM Contact
                WHERE Id IN :contactIds
            ];
            
            if (contacts.isEmpty()) {
                System.debug(LoggingLevel.ERROR, 'No contacts found to update');
                return errorMessage + 'No contacts found to update';
            }
            
            for (Contact contact : contacts) {
                contact.Portal_Enable__c = false;
                contact.Portal_Password__c = null;
                contact.Portal_Admin__c = false;
                contactsToUpdate.add(contact);
            }
            update contactsToUpdate;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in disablePortalAccessService: ' + e.getMessage());
            return errorMessage + e.getMessage();
        }
        return successDisableMessage;
    }
    // USER MANAGEMENT   ----- END -----
    
    // CONTACT US	----- START -----
    @AuraEnabled
    public static String contactUs(String firstName, String lastName, String phoneNumber, String email, String comment) {
        try {
            String htmlBody = '<html>'
                + '<style type="text/css">'
                + 'body { font-family: system-ui, sans-serif; line-height: 1.5; }'
                + '</style>'
                + '<body>'
                + '<p>Hello Team,</p>'
                + '<p>A new support request has been submitted through the Vendor Portal contact form. Please find the details below:</p>'
                + '<ul>'
                + '<li><strong>First Name:</strong> ' + firstName + '</li>'
                + '<li><strong>Last Name:</strong> ' + lastName + '</li>'
                + '<li><strong>Phone Number:</strong> ' + phoneNumber + '</li>'
                + '<li><strong>Email:</strong> ' + email + '</li>'
                + '<li><strong>Comment:</strong> ' + comment + '</li>'
                + '</ul>'
                + '<p>Kindly review and take the necessary action.</p>'
                + '<p>Thank you,<br/>Vendor Portal System</p>'
                + '<a href="https://hancockclaims.com/" target="_blank">'
                + '<img src="' + HANCOCK_LOGO + '" alt="Hancock Claims Consultants" width="200"/>'
                + '</a>'
                + '</body></html>';

            Map<String, Global_Constant__mdt> mapGlobalConstants = Global_Constant__mdt.getAll();
            List<String> vendorUpdatesEmail = mapGlobalConstants.get('VendorUpdates_Email').Value__c.split(',');

            List<OrgWideEmailAddress> orgWideEmailAddresses = [
                SELECT Id, Address
                FROM OrgWideEmailAddress
                WHERE Address = 'vendorupdates@hancockclaims.com'
            ];
            
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            
            Messaging.SingleEmailMessage emailmsg = new Messaging.SingleEmailMessage();
            emailmsg.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
            emailmsg.setToAddresses(vendorUpdatesEmail);
            emailmsg.setSubject('New Vendor Portal Support Request – '+firstName+' '+lastName);
            emailmsg.setHtmlBody(htmlBody);
            emails.add(emailmsg);
            
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails);
            }
            return 'Success';
        } catch (Exception e) {
            AuraHandledException aura_exception = new AuraHandledException(e.getMessage());
            aura_exception.setMessage(e.getMessage());
            throw aura_exception;
        }
    }
    // CONTACT US	----- END -----
    
    // VIEW PROFILE DETAILS		----- START -----
    @AuraEnabled(cacheable=true)
    public static Contact getProfileDetails(String encryptedContactId) {
        try {
            String contactId = MyEncodingUtil.decodeString(encryptedContactId);
            Contact con = [Select Id, FirstName, LastName, Phone, Email, Portal_Admin__c From Contact Where Id =: contactId];
            return con;
        } catch (Exception e) {
            AuraHandledException aura_exception = new AuraHandledException(e.getMessage());
            aura_exception.setMessage(e.getMessage());
            throw aura_exception;
        }
    }
    @AuraEnabled
    public static String updateProfileDetails(String encryptedContactId, String firstName, String lastName, String phoneNumber, String email) {
        try {
            String contactId = MyEncodingUtil.decodeString(encryptedContactId);
            Contact con = New Contact();
            con.Id = contactId;
            con.FirstName = firstName;
            con.LastName = lastName;
            con.Phone = phoneNumber;
            Update con;
            return 'Success';
        } catch (Exception e) {
            AuraHandledException aura_exception = new AuraHandledException(e.getMessage());
            aura_exception.setMessage(e.getMessage());
            throw aura_exception;
        }
    }
    // VIEW PROFILE DETAILS		----- END -----
}