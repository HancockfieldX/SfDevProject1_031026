@isTest 
private class testMilestoneCalculator {
    static testMethod void testMilestone() {        
      	addUtilityClass.addAccountTest();
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        // Select an existing milestone type to test with
        MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType Where Name ='MRN - Awaiting Inspection' Limit 1];
        if(mtLst.size() == 0) { return; }
        MilestoneType mt = mtLst[0];
        
        // Create case data.
        // Typically, the milestone type is related to the case, 
        // but for simplicity, the case is created separately for this test.
        Case c = new Case(recordtypeid = devRecordTypeId, claim__c = 'zzz', prn_claim_status__C = 'Estimate Approved', scheduled_inspection_date__c = datetime.now());
        insert c;
        
        myMilestoneTimeCalculator calculator = new myMilestoneTimeCalculator();
        Integer actualTriggerTime = calculator.calculateMilestoneTriggerTime(c.Id, mt.Id);
        c.priority = 'Low';
        update c;
        actualTriggerTime = calculator.calculateMilestoneTriggerTime(c.Id, mt.Id);
    }
}