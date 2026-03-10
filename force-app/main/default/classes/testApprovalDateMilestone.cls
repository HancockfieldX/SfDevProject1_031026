@isTest 
private class testApprovalDateMilestone {
    static testMethod void testMilestone() {        
      	 Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        // Select an existing milestone type to test with
        MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType Where Name ='MRN - Awaiting Carrier Approval' Limit 1];
        if(mtLst.size() == 0) { return; }
        MilestoneType mt = mtLst[0];
        addUtilityClass.addAccountTest();
        // Create case data.
        // Typically, the milestone type is related to the case, 
        // but for simplicity, the case is created separately for this test.
        Case c2 = new Case(recordtypeid = devrecordtypeid, claim__c = 'zzz', prn_claim_status__C = 'Estimate Approved', qa_approval_date__c = datetime.now());
        insert c2;
        
        myMilestoneTimeCalculatorCarrierApproved calculator = new myMilestoneTimeCalculatorCarrierApproved();
        Integer actualTriggerTime = calculator.calculateMilestoneTriggerTime(c2.Id, mt.Id);
        c2.priority = 'Low';
        update c2;
        actualTriggerTime = calculator.calculateMilestoneTriggerTime(c2.Id, mt.Id);
    }
}