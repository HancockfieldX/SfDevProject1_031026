@isTest
public class MRNSummaryControllerTest {

    @isTest
    public static void testPopulateParentCase() {
        addUtilityClass.addAccountTest();
    	Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.MFN__c = '41564';
        caseRec.Claim__c = '12345';
        caseRec.Subject = 'New Claim';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Zip_code__c = '11111';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        insert caseRec;
        
        Managed_Repair_Network__c mRN = new Managed_Repair_Network__c();
        mRN.Claim__c = 'Test';
        mRN.Case__c = caseRec.Id;
        mrn.Claim_Job_Type__c = 'PEER / COMP';
        insert mRN;
        
        MRNSummaryController.getCaseRecord(mRN.Id);
        mRN.Claim_Job_type__c = 'ALE';
        update mRN;
         MRNSummaryController.getCaseRecord(mRN.Id);
        mRN.Claim_Job_type__c = 'Tree Removal'; 
        update mRN;
         MRNSummaryController.getCaseRecord(mRN.Id);
        
	}
}