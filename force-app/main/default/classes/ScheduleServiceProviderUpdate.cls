global class ScheduleServiceProviderUpdate  implements Schedulable {

    global void execute(SchedulableContext SC)
    {
        list<Service_Provider_Questionnaire__c> services = [SELECT Id, Name, Rebuild_CAT_Assigned__c, Water_Mitigation_CAT_Assigned__c, 
                                                            Tree_Removal_CAT_Assigned__c, Tarping_CAT_Assigned__c,Mold_CAT_Assigned__c
                                                            FROM Service_Provider_Questionnaire__c];
        
        for(Service_Provider_Questionnaire__c service:services)
        {
            service.Rebuild_CAT_Assigned__c = null;
            service.Water_Mitigation_CAT_Assigned__c = null;
            service.Tree_Removal_CAT_Assigned__c = null;
            service.Tarping_CAT_Assigned__c = null;
            service.Mold_CAT_Assigned__c = null;
        }
        update services;
    }
}