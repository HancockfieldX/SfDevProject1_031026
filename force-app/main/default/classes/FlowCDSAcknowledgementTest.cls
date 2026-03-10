@isTest
public class FlowCDSAcknowledgementTest {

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
        Southern.name = 'Safepoint Insurance CompanyTest';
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
        
        EmailTemplate emailtemp = [SELECT Id, Name, DeveloperName, FolderName, Subject, HtmlValue, Body, RelatedEntityType, IsActive, TemplateType FROM EmailTemplate 
                                  where name='Vendor Assignment Inspection Completed'];
        
       list<FlowCDSAcknowledgement.Requests> reqs = new list<FlowCDSAcknowledgement.Requests>();
        FlowCDSAcknowledgement.Requests req = new FlowCDSAcknowledgement.Requests();
        req.emailTemplateId = emailtemp.Id;
        req.recordId = caseRec.Id;
        req.pdfName = 'caseRec.Id';
        reqs.add(req);
        FlowCDSAcknowledgement.invokeService(reqs);
    }
}