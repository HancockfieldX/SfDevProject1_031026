global class myMilestoneTimeCalculator implements Support.MilestoneTriggerTimeCalculator {   
    global Integer calculateMilestoneTriggerTime(String caseId, String milestoneTypeId){
        Case c = [SELECT scheduled_inspection_date__c FROM Case WHERE Id=:caseId];
        Id businessHoursId = [select Id from BusinessHours where isdefault = true ].id;
        DateTime dateTime1 = c.scheduled_inspection_date__c;
        DateTime dateTime2 = datetime.now();
        Long hours = Math.abs(BusinessHours.diff(businessHoursId,dateTime1,dateTime2)/1000/60/60);
        system.debug('checkvaluehours ' + hours);
        long cas = hours * 60 + 60;
        if(cas < 0){
            cas = 180;
        }
        system.debug('checkvalue ' + cas);
        system.debug('checkvalue ' + cas.intValue());
        return cas.intValue();
    }
}