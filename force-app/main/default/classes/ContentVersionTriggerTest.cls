@isTest
public class ContentVersionTriggerTest {
    
    @isTest
    public static void testCDSNote()
    {
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        
        
        
        
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996'; 
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.AccountId = a.Id;
        caseRec.MFN__c = '41564-56';
        caseRec.Claim__c = 'CC12345';
        caseRec.Subject = 'New Claim';
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Zip_code__c = '11111';
        caseRec.Initial_Contact_Date__c = DateTime.now();
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Planned_Inspection_Date__c = DateTime.now();
        caseRec.Underwriting_Company__c = 'Southern Fidelity Insurance Company';
        caseRec.Task_Due_Date__c = System.today();
        //caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.Service_Provider__c = service.Id;
        caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'General Contractor'; // 
        insert caseRec;
        
        Id Titan_Form_User_Id = Label.Titan_Form_User_Id;
        User usr = [SELECT Id,Name FROM User WHERE Id != :Titan_Form_User_Id AND isactive =true limit 1];
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Invoice';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('note');
        objCntNote.FirstPublishLocationId = caseRec.Id;  // ParentId
        objCntNote.Engineering_Portal_Case_Id__c = caseRec.Id;  
        objCntNote.OwnerId = usr.Id;
        insert objCntNote;
        
        ContentVersion objCntNote1 = new ContentVersion();
        objCntNote1.Title = 'Engineering Report';
        objCntNote1.PathOnClient = objCntNote.Title + '.snote';
        objCntNote1.VersionData = Blob.valueOf('note');
        objCntNote1.FirstPublishLocationId = caseRec.Id;  // ParentId
        objCntNote1.Engineering_Portal_Case_Id__c = caseRec.Id;  
        insert objCntNote1;
        
        objCntNote.Read_By_Vendor__c = true;
        update objCntNote;
        
    }
}