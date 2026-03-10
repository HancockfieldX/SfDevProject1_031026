public without sharing class MilestoneController {

    /*
     * Name : getMilestoneInfo
     * Des :  get Milestone records based on their engering Id
     * */
    @AuraEnabled   
    public static MileStoneWrapper getMilestoneInfo(String engID){
        Set<String> setCaseId = new Set<String>();
        List<Case> lstCase = [Select id from Case where Engineering_Id__c=:engID];
        if(lstCase!=null && lstCase.size()>0){
            for(Case caseObj : lstCase){
                setCaseId.add(caseObj.Id);
            }
        }
        List<CaseMilestone> milestoneList = [select Id,
                                             		MilestoneType.Name,
                                             		TargetDate,CompletionDate,
                                             		TimeRemainingInMins 
                                             	FROM CaseMilestone 
                                             	WHERE CaseId IN :setCaseId 
                                             	AND isCompleted = false
                                             	Order by CreatedDate desc LIMIT 1];
        
        
        if(!milestoneList.isEmpty()) return new MileStoneWrapper(milestoneList[0]);
        else
            return null;
    }
    
    public class MileStoneWrapper{
        @AuraEnabled public string milestoneName {get;set;}
        @AuraEnabled public string timeremain {get;set;}
        
        public MileStoneWrapper(CaseMilestone milestoneRec){
            // split with colons
            List<string> lstTime = string.isBlank(milestoneRec.TimeRemainingInMins) ? new List<string>() : milestoneRec.TimeRemainingInMins.split(':');
            system.debug('\n--lstTime--'+lstTime);
            if(lstTime.size() > 0){
                integer mns = string.isBlank(lstTime[0]) ? 0 : Integer.valueOf(lstTime[0]);
                integer days = mns / 60 / 24 ;
                integer hours = (mns - days * 60 * 24) / 60 ;
                integer mins = mns - days * 60 * 24 - hours * 60 ;
                this.timeremain = days+' Days '+hours+' Hours '+mins+' Minutes';
            }
            this.milestoneName = milestoneRec.MilestoneType.Name;
            
        }
    }
}