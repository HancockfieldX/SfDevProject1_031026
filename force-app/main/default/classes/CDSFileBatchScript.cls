public class CDSFileBatchScript {
    public List<Case> FinalCases{get; set;}
    public  CDSFileBatchScript()
    {
        
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        list<Case> cases = [SELECT Id, CaseNumber, Files_sent_to_CDS__c, PRN_Claim_Status__c, RecordTypeId,
                            PRN_Job_Completed__c FROM Case where (PRN_Claim_Status__c= 'Job Start Pending' OR PRN_Claim_Status__c= 'Job in Progress') AND
                            PRN_Job_Completed__c = false AND mfn__c!= null 
                            AND Account.Name = 'Southern Fidelity Insurance' 
                            AND RecordTypeId=:mrnRecordTypeId];
        System.debug('cases'+cases);
        list<Id> caseIds  = new list<Id>();
        Set<Id> caseIds2  = new Set<Id>();
        list<Id> contDocIds  = new list<Id>();
        list<String> fileIds  = new list<String>();
        for(Case cs : cases)
        {
            caseIds.add( cs.Id );
            if(  cs.Files_sent_to_CDS__c != null && cs.Files_sent_to_CDS__c != '' )
            {
                fileIds.addAll( cs.Files_sent_to_CDS__c.split(',') );
            }
        }
        System.debug('fileIds=>'+fileIds.size());
        System.debug('fileIds=>'+fileIds);
        list<ContentDocumentLink> cdoclinks = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                               Visibility,ContentDocument.CreatedDate 
                                               FROM ContentDocumentLink 
                                               WHERE LinkedEntityId in :caseIds ];
        list<String> contentdocIds = new list<String>();
        for(ContentDocumentLink cdl :cdoclinks )
        {
            contentdocIds.add( cdl.ContentDocumentId );
        }
        list<ContentVersion> contVersions = [SELECT Id, Title, FileType,ContentDocumentId, FileExtension, FirstPublishLocationId, Priority__c,
                                             CreatedDate,ContentSize   FROM ContentVersion 
                                             WHERE ContentDocumentId in :contentdocIds AND Title like '%Invoice%'  AND FileType='PDF' AND Id not in :fileIds];
        for(ContentVersion contVersion :contVersions )
        {
            contDocIds.add( contVersion.ContentDocumentId );
        }
        System.debug('contDocIds=>'+contDocIds.size());
        list<ContentDocumentLink> cdoclinks2 = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                                Visibility,ContentDocument.CreatedDate 
                                                FROM ContentDocumentLink 
                                                WHERE ContentDocumentId in :contDocIds];
        
        for(ContentDocumentLink cdl :cdoclinks2 )
        {
            caseIds2.add( cdl.LinkedEntityId );
        }
        list<Case> cases2 = [SELECT Id, CaseNumber, Files_sent_to_CDS__c,Claim__c, PRN_Claim_Status__c, RecordTypeId,Service_Provider__r.Name,Full_Invoice_Information__c,
                             PRN_Job_Completed__c,Policyholder_Owner_Name__c,Claim_Job_type__c,Type_of_Loss__c,Insured_s_Estimate_Amount__c,Estimate_Amount__c
                                FROM Case where  Id in :caseIds2];
        FinalCases = cases2;
     
        
    }
}