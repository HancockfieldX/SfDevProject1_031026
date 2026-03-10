public class ScheduleGorillaAccessToken   implements Schedulable, Database.AllowsCallouts  {
    
    public void execute(SchedulableContext SC) 
    {
        GorillaAccessTokenUtil.updateGorillaProfileToken();        
    }
}