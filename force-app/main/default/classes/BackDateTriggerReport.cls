public class BackDateTriggerReport {
/**
    @future
    public static void BackDateTestField2(Set<ID> casesID) {
        
        List<Case> casesForUpdate3 = [Select ID, date_and_time_report_received__c From Case Where ID IN :casesID];
        List<CaseMilestone> UpdateMilestones2 = new List<CaseMilestone>(); 
        System.debug('num of cases: ' + casesForUpdate3.size());
        for (Case c : casesForUpdate3) {
                    MilestoneType mt = [SELECT Id, Name FROM MilestoneType WHERE Name = 'Red Flag Invoice Not Received'];
                      CaseMilestone[] B = [SELECT Id, Startdate, MilestoneTypeID FROM CaseMilestone WHERE  CaseID = :c.Id AND MilestoneTypeId = :mt.id];
            			system.debug('Case Milestone' + B);
                        if (B.size() > 0){
                            for (CaseMilestone M : B){
                                system.debug('Date assigned' + c.date_and_time_report_received__c);
                            M.StartDate = c.date_and_time_report_received__c;
                                UpdateMilestones2.add(M);
                                system.debug('Start Date Milestone'+ m.StartDate);
                            }
                        }
                    update casesForUpdate3; 
            		update UpdateMilestones2;
        }
    }
**/
}