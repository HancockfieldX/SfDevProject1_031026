@isTest
public class CreateNoteTest {

    @isTest
    public static void m1()
    {
        addUtilityClass.addAccountTest();
    	Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
          account Southern = new account();
        Southern.name = 'Southern Fidelity Insurance';
        insert Southern;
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
        list<CreateNote.ActionRequest> reqs = new list<CreateNote.ActionRequest>();
        CreateNote.ActionRequest req = new CreateNote.ActionRequest();
        req.title = 'cds qwer';
        req.note = 'esdrtfyghuijok';
        req.recordId = caseRec.Id;
        reqs.add(req);
        CreateNote.invokeService(reqs);
        reqs.clear();
         req.recordId = mrpRec.Id;
        reqs.add(req);
        CreateNote.invokeService(reqs);
    }
}