public class BackDateTriggerInspection {
/**   
    @future
    public static void BackDateTestField3(Set<ID> casesID) {
        
        List<Case> casesForUpdate4 = [Select ID, date_and_time_of_inspection__c From Case Where ID IN :casesID];
        System.debug('num of cases red flag no report: ' + casesForUpdate4.size());
        List<CaseMilestone> UpdateMilestones3 = new List<CaseMilestone>(); 
        for (Case c : casesForUpdate4) {
                      MilestoneType mt = [SELECT Id, Name FROM MilestoneType WHERE Name = 'Red flag no report received'];
                      CaseMilestone[] B = [SELECT Id, Startdate, MilestoneTypeID FROM CaseMilestone WHERE  CaseID = :c.Id AND MilestoneTypeId = :mt.id];
            			system.debug('Case Milestone' + B);
                        if (B.size() > 0){
                            for (CaseMilestone M : B){
                                system.debug('Date assigned' + c.date_and_time_of_inspection__c);
                            M.StartDate = c.date_and_time_of_inspection__c;
                                UpdateMilestones3.add(M);
                                system.debug('Start Date Milestone'+ m.StartDate);
                            }
                        }
                    update casesForUpdate4; 
            		update UpdateMilestones3;
        }
    }
**/
}