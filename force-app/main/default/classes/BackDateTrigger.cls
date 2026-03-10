public class BackDateTrigger {
/**
    @future
    public static void BackDateTestField(Set<ID> casesID) {
        
        List<Case> casesForUpdate2 = [Select ID, date_and_time_engineer_accepted__c From Case Where ID IN :casesID];
        List<CaseMilestone> UpdateMilestones = new List<CaseMilestone>(); 
        
        for (Case c : casesForUpdate2) {
        	MilestoneType mt = [SELECT Id, Name FROM MilestoneType WHERE Name = 'Red Flag Inspection Not Set'];
        	CaseMilestone[] B = [SELECT Id, Startdate, MilestoneTypeID FROM CaseMilestone WHERE  CaseID = :c.Id AND MilestoneTypeId = :mt.id];
            			system.debug('Case Milestone' + B);
            		if (B.size() > 0){
                        
                            for (CaseMilestone M : B){
                                system.debug('Date assigned' + c.date_and_time_engineer_accepted__c);
                            M.StartDate = c.date_and_time_engineer_accepted__c;
                                UpdateMilestones.add(M);
                                system.debug('Start Date Milestone'+ m.StartDate);
                            }
                        }
                    update casesForUpdate2; 
            		update UpdateMilestones;
        }
    }
**/
}