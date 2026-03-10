public class ScheduleGorillaProfileBatch  implements Schedulable  {

     public void execute(SchedulableContext SC) {
         list<String> listOfIds = new list<String>();
         list<Profile__c>  profiles = [SELECT id,Profile_Id__c FROM Profile__c WHERE Profile_Id__c!=null];
         for(Profile__c profile:profiles )
         {
             listOfIds.add(profile.id);
         }
         Database.executeBatch(new GetAllProfilesBatch(listOfIds), 1);
         
   }
}