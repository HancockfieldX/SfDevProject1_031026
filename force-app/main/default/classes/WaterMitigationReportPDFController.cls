public class WaterMitigationReportPDFController {
    public WaterMitigationAuditData__c waObj {get; set; }
    public Date todayDate { get; private set; }
    
    public WaterMitigationReportPDFController() {
        todayDate = Date.today();
        String recordId = ApexPages.currentPage().getParameters().get('id');
        if (recordId != null) {
            try {
                List<WaterMitigationAuditData__c> waList = [SELECT Id, Name, Case__c, Source_of_Intrusion__c, IICRC_Water_Category__c, IICRC_Water_Class__c,
                                                            Project_Address__c, Claim_Job__c,
                                                            Date_of_Loss__c, Date_of_Report__c, Client_Name__c, Visible_Contamination__c,
                                                            Speciality__c, Psychrometric_Conditions__c, Structure_at_below_dry_standard__c,
                                                            Conclusions__c, Further_recommendations__c, Auditor_Name__c,
                                                            Vendor_Name__c, Vendor_Phone__c, Vendor_Email__c,
                                                            Approximate_size_of_affected_area__c, Agreement_Reached_with_Vendors__c, Counter_Offer_Provided_by_Vendor__c,
                                                            Total_Vendor_Demands__c, Total_Recommended_Payment__c, Total_Difference__c,
                                                            Number_of_Air_Movers_Used__c, Number_of_days_Air_Mover_Used__c, Number_of_Dehumidifiers_Used__c,
                                                            Number_of_days_Dehumidifiers_Used__c, Number_of_Air_Scrubbers_Used__c, Number_of_days_Air_Scrubbers_Used__c,
                                                            Vendor_Estimate__c, Were_Air_Movers_Used__c, Were_Dehumidifiers_Used__c, Were_Air_Scrubbers_Used__c,
                                                            Case__r.Street_Address__c, Case__r.Account.Name, Case__r.Service_Provider__r.Name
                                                            FROM WaterMitigationAuditData__c Where Id =: recordId];
                if (waList?.size() > 0) {
                    waObj = waList[0];
                }
            } catch (Exception ex) {
            }
        } else {
        }
    }
    
    @AuraEnabled
    public static String getVfPdfBase64(String recordId) {
        PageReference vfPage = Page.WaterMitigationReportPDF;
        vfPage.getParameters().put('id',recordId);
        vfPage.setRedirect(true);                
        Blob body = !test.isRunningTest() ? vfPage.getContentAsPDF() : blob.toPdf('TEST');
        return EncodingUtil.base64Encode(body);
    }
    
    @AuraEnabled(cacheable=true)
    public static WaterMitigationAuditData__c getCaseRecord(String recordId) {
        List<Managed_Repair_Network__c> mrnList = [Select Id, Case__c From Managed_Repair_Network__c Where Id =: recordId And Case__c != null Limit 1];
        if (mrnList?.size() > 0) {
            List<Case> caseList = [Select Id, Account_Name__c, Claim__c, Date_of_Loss__c, Date_of_Report__c, Street_Address__c From Case Where Id =: mrnList[0].Case__c Limit 1];
            if (caseList?.size() > 0) {
                List<WaterMitigationAuditData__c> waterList = [Select Id, Name, Case__c, Case__r.Account_Name__c, Case__r.Claim__c, Case__r.Date_of_Loss__c, Case__r.Date_of_Report__c, Case__r.Street_Address__c,
                                                               Source_of_Intrusion__c, IICRC_Water_Category__c, IICRC_Water_Class__c,
                                                               Project_Address__c, Claim_Job__c, Date_of_Loss__c, Date_of_Report__c, Client_Name__c,
                                                               Visible_Contamination__c, Speciality__c, Psychrometric_Conditions__c, Structure_at_below_dry_standard__c,
                                                               Conclusions__c, Further_recommendations__c, Vendor_Name__c, Auditor_Name__c,
                                                               Vendor_Phone__c, Vendor_Email__c, Approximate_size_of_affected_area__c, Agreement_Reached_with_Vendors__c, 
                                                               Counter_Offer_Provided_by_Vendor__c, Total_Vendor_Demands__c, Total_Recommended_Payment__c, Total_Difference__c, 
                                                               Number_of_Air_Movers_Used__c, Number_of_days_Air_Mover_Used__c, Number_of_Dehumidifiers_Used__c,
                                                               Number_of_days_Dehumidifiers_Used__c, Number_of_Air_Scrubbers_Used__c, Number_of_days_Air_Scrubbers_Used__c,
                                                               Vendor_Estimate__c, Were_Air_Movers_Used__c, Were_Dehumidifiers_Used__c, Were_Air_Scrubbers_Used__c
                                                               From WaterMitigationAuditData__c Where Case__c IN :caseList];
                if (waterList?.size() > 0) {
                    waterList[0].Auditor_Name__c = waterList[0].Auditor_Name__c == null ? UserInfo.getName() + ' | Review Specialist' : waterList[0].Auditor_Name__c;
                    return waterList[0];
                } else {
                    WaterMitigationAuditData__c waterdata = New WaterMitigationAuditData__c();
                    waterdata.Name = caseList[0].Claim__c;
                    waterdata.Case__c = caseList[0].Id;
                    waterdata.Case__r = caseList[0];
                    waterdata.Auditor_Name__c = UserInfo.getName() + ' | Review Specialist';
                    return waterdata;
                }
            }
            return null;
        }
        return null;
    }
    
    @AuraEnabled
    public static String createWaterMitigationAuditData(WaterMitigationAuditData__c waterdata) {
        try {
            waterdata.Auditor_Name__c = waterdata.Auditor_Name__c == null ? UserInfo.getName() + ' | Review Specialist' : waterdata.Auditor_Name__c;
            upsert waterdata;
            return waterdata.Id;
        } catch (Exception ex) {
            throw new AuraHandledException('Failed to create record: ' + ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static void saveReport(Id recordId, String base64Blob, String fileName) {
        if (String.isBlank(base64Blob)) {
            throw new AuraHandledException('PDF data is missing');
        }
        
        try {            
            List<ContentDocumentLink> cdlList = [SELECT ContentDocumentId
                                                 FROM ContentDocumentLink 
                                                 WHERE LinkedEntityId = :recordId
                                                 AND ContentDocument.LatestPublishedVersion.Title = :fileName
                                                 LIMIT 1];
            
            if (cdlList?.size() > 0) {
                // File exists, upload new version                
                ContentVersion newVersion = new ContentVersion();
                newVersion.ContentDocumentId = cdlList[0].ContentDocumentId;
                newVersion.VersionData = EncodingUtil.base64Decode(base64Blob);
                newVersion.Title = fileName;
                newVersion.PathOnClient = fileName+'.pdf';
                newVersion.IsMajorVersion = true;
                insert newVersion;
                
            } else {
                // Create the ContentVersion record
                ContentVersion contentVersion = new ContentVersion();
                contentVersion.Title = fileName;
                contentVersion.PathOnClient = fileName+'.pdf';
                contentVersion.VersionData = EncodingUtil.base64Decode(base64Blob);
                contentVersion.IsMajorVersion = true;
                insert contentVersion;
                
                // Get the ContentDocumentId
                ContentVersion insertedVersion = [
                    SELECT Id, ContentDocumentId 
                    FROM ContentVersion 
                    WHERE Id = :contentVersion.Id 
                    LIMIT 1
                ];
                
                // Link the file to the parent record (e.g., Case)
                ContentDocumentLink link = new ContentDocumentLink();
                link.ContentDocumentId = insertedVersion.ContentDocumentId;
                link.LinkedEntityId = recordId;
                link.ShareType = 'V'; // Viewer access
                link.Visibility = 'AllUsers';
                insert link;
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Failed to save PDF: ' + ex.getMessage());
        }
    }
   @AuraEnabled(cacheable=true)
    public static List<ContentVersion> getFiles(String recordId) {
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordId
        ];

        if (links.isEmpty()) {
            return new List<ContentVersion>();
        }

        Set<Id> docIds = new Set<Id>();
        for (ContentDocumentLink link : links) {
            docIds.add(link.ContentDocumentId);
        }

        return [
            SELECT Id, Title, ContentDocumentId, VersionData, FileExtension
            FROM ContentVersion
            WHERE ContentDocumentId IN :docIds
            AND FileExtension = 'pdf'
            AND IsLatest = true
            ORDER BY Title
        ];
    }

    @AuraEnabled
    public static List<String> getFilesBase64(List<Id> contentVersionIds) {
        List<ContentVersion> cvs = [SELECT VersionData FROM ContentVersion WHERE Id IN :contentVersionIds];
        List<String> base64List = new List<String>();

        for (ContentVersion cv : cvs) {
            if (cv.VersionData != null) {
                String base64Data = EncodingUtil.base64Encode(cv.VersionData);
                base64List.add(base64Data);
            }
        }

        return base64List;
    }
}