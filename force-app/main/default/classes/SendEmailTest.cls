@isTest
public class SendEmailTest {

    @isTest
    public static void m1()
    {
        ContentVersion objCntNote1 = new ContentVersion();
        objCntNote1.Title = 'qwerty';
        objCntNote1.PathOnClient = objCntNote1.Title + '.snote';
        objCntNote1.VersionData = Blob.valueOf('note');
        objCntNote1.Priority__c = 'High';
        objCntNote1.Note_Creator__c = 'Gerg';  // ParentId
        insert objCntNote1;
        ContentVersion objCntNote = [SELECT Id, Title, FileType, ContentSize, PublishStatus, VersionData,contentdocumentId FROM ContentVersion
                                     WHERE  id=:objCntNote1.Id];
        addUtilityClass.addAccountTest();
    	Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
          account Southern = new account();
        Southern.name = 'Safepoint Insurance Company';
        insert Southern;
        Contact con = new Contact();
        con.LastName = 'test';
        con.FirstName = 'test';
        con.Email = 'test@test.com';
        con.AccountId = Southern.Id;
        insert con;
        System.debug('Southern'+Southern);
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.AccountId = Southern.Id;
        caseRec.Claim__c = '12345';
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now();
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Planned_Inspection_Date__c = DateTime.now();
        caseRec.Underwriting_Company__c = 'Southern Fidelity Insurance Company';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.MFN__c = 'cdfcdg-89';
        insert caseRec;
        System.debug('caseRec'+caseRec);
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.case__c = caseRec.id;
        mrpRec.Accounts__c = Southern.Id;
        mrpRec.mfn__c = 'tfwygduhiwe-23';
        insert mrpRec;
        list<SendEmailCustom.ActionRequest> reqs = new list<SendEmailCustom.ActionRequest>();
        SendEmailCustom.ActionRequest req = new SendEmailCustom.ActionRequest();
        req.AttachmentIds =  objCntNote.ContentDocumentId;
        req.OrgWideEmailAddress = 'customercare@hancockclaims.com';
        req.WhoID = con.Id;
        req.RelatedToID = caseRec.Id;
        req.Email_Template_Unique_Name = 'Safepoint Vendor Photo Sheet';
        req.ccAddresses = 'test1@test.com';
        req.toAddresses = 'test1@test.com';
        reqs.add(req);
        SendEmailCustom.invokeService(reqs);
        
        list<SendEmailFrontline.ActionRequest> reqs1 = new list<SendEmailFrontline.ActionRequest>();
        SendEmailFrontline.ActionRequest req1 = new SendEmailFrontline.ActionRequest();
        req1.AttachmentIds =  objCntNote.ContentDocumentId;
        req1.OrgWideEmailAddress = 'customercare@hancockclaims.com';
        req1.WhoID = con.Id;
        req1.RelatedToID = caseRec.Id;
        req1.Email_Template_Unique_Name = 'Safepoint Vendor Photo Sheet';
        req1.ccAddresses = ',test1@test.com,,';
        req1.toAddresses = 'test1@test.com';
        reqs1.add(req1);
        SendEmailFrontline.invokeService(reqs1);
       
         
    }
}