@isTest
public class MilestoneControllerTest {
    @isTest
    public static void testGetMilestoneInfo() {
        Account acc = new Account(Name='Test Account');
        insert acc;
        
        Entitlement ent = new Entitlement(Name='Testing', AccountId=acc.Id, 
                                          StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent;
        
        
        
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.MFN__c = '41564';
        caseRec.Claim__c = '12345';
        caseRec.Subject = 'New Claim';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.EntitlementId =ent.Id;
        insert caseRec;
        
        caseRec.Status = 'Update Requested - Report not received';
        update caseRec;
        
        List<Case> cases = [Select Engineering_Id__c from case Where Id=: caseRec.Id];
        
        String enggId = cases[0].Engineering_Id__c;
        MilestoneController.getMilestoneInfo(enggId);
        
        // making milestone instance
        CaseMilestone mileStone = new CaseMilestone();
        //mileStone.TimeRemainingInMins = '1620:00';        
        
        MilestoneController.MileStoneWrapper obj = new MilestoneController.MileStoneWrapper(mileStone);
        obj.timeremain = 'test';
    }
}