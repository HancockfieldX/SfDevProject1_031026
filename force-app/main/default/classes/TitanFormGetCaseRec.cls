@RestResource(urlMapping='/GetCaseRec/*')
global class TitanFormGetCaseRec {

     @HttpPost
    global static String doPost() 
    {
         RestRequest req = RestContext.request;
        System.debug('req=>'+req);
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String caseId = (String) mapOfReq.get('caseId');
        String response = '';
        
        Case cs = [SELECT Id, CaseNumber, Selected_Engineering_Firm__c, Claim_Job_type__c, Account_Name__c, Date_Assignment_Email_Sent_to_Vendor__c, Case_Accepted_By_Contactor__c,
                   Case_Origins__c, Status, Date_and_Time_of_Inspection__c, Date_and_Time_Inspection_Set__c, Date_and_Time_Engineer_Accepted__c, Date_and_Time_Assigned_to_Engineer__c,
                   Engineer_Name__c, Date_and_Time_Report_Received__c, Date_of_Loss__c, Type_of_Loss__c, Adjuster_Name__c, Adjuster_Email__c, Adjuster_Phone__c, ContactId, ContactPhone,
                   ContactEmail, ContactMobile, Claim_Reported_Date__c, Policyholder_Owner_Name__c, Policyholder_Point_of_Contact_Phone_Numb__c, Street_Address__c, City__c, Zip_code__c,
                   State__c, County__c, Vendor_Services_Requested__c, Please_outline_questions_you_would_like__c, Output_desired__c, Description_of_Loss_Area_s_Impacted__c,
                   Representative_Name__c, If_Represented_By_Which_Party__c, Representative_Email__c, Representative_Phone_Number__c, Engineering_Contact__c, EngineeringReportContentID__c,
                   Engineer_Contact_Number__c, Invoice_Received__c, Date_and_Time_Inspection_Changed_Reason__c, Date_and_Time_Vendor_Accepted__c, 
                   Check_Number__c, Is_there_a_pre_approved_budget__c, Date_and_time_of_pre_inspection_call__c, Date_and_time_of_post_inspection_call__c, New_Unread_PRN_Note__c,
                   New_Unread_PRN_Note_Date__c, Policyholder_Point_of_Contact_Email__c, Contact.Name,Selected_Engineering_Firm__r.Name,AccountId,
                   Selected_Engineering_Firm__r.Engineer_Account__c,Selected_Engineering_Firm__r.Date_and_Time_Session_Changed__c,Engineering_Contact__r.Name,
                   Engineering_File_Type__c,Engineer_Contact_Email__c,Report_in_Review__c,Claim_Number__c,Date_Time_Tarp_Ladder_Assist_Req_Comp__c,
                   Date_Time_Tarp_Ladder_Assist_ReqReceived__c,Initial_Budget_Request_Amount__c,Selected_Engineering_Firm__r.Primary_Contact__c
                   FROM Case WHERE id=:caseId];
        
        
        list<String> versionIds = new list<String>();
        
        list<ContentDocumentLink>  cdls = [SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.FileType, IsDeleted, ShareType, SystemModstamp, Visibility ,
                                           ContentDocument.LatestPublishedVersionId 
                                           FROM ContentDocumentLink where LinkedEntityId=:caseId AND ContentDocument.FileType = 'SNOTE' ];
        
        
        for( ContentDocumentLink cdl : cdls ) {
            if( cdl.ContentDocument.LatestPublishedVersionId != null ) {
                 versionIds.add(cdl.ContentDocument.LatestPublishedVersionId);
            }
           
        }
        
        list<ContentVersion>  notes = [SELECT Id, Title, TextPreview, Note_Creator__c, Priority__c, Read_By_Vendor__c, FileType, CreatedDate FROM ContentVersion
                                      WHERE id in :versionIds];
        
        
        list<ContentVersion>  files = [SELECT Id, Title, TextPreview, Note_Creator__c, Priority__c, Read_By_Vendor__c, FileType, CreatedDate, FirstPublishLocationId
                                       FROM ContentVersion  WHERE FirstPublishLocationId=:cs.Id AND Note_Creator__c='EngineerPortal'];
        
        
        Wrapper wrap = new Wrapper();
        wrap.cs = cs;
        wrap.notes = notes;
        wrap.files = files;
        
        response = JSON.serialize( wrap );
        
        return response;
    }
    
    
    public class Wrapper
    {
        public Case cs;
        public list<ContentVersion>  notes;
        public list<ContentVersion>  files;
    }
    
    
    
    
}