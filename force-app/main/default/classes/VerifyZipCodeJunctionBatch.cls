global class VerifyZipCodeJunctionBatch  implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    global list<String> serviceIds;
    global VerifyZipCodeJunctionBatch(list<String> serviceIds1)
    {
        serviceIds = serviceIds1;
    }
    
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, Service_Provider__c, Zip_Code__c, More_Action_Needed__c FROM Service_Provider_Zip_Code_Junction__c WHERE Service_Provider__c in :serviceIds AND More_Action_Needed__c=true';
        return  Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Service_Provider_Zip_Code_Junction__c> zipJunctions)  {
        for(Service_Provider_Zip_Code_Junction__c zipJunction:zipJunctions)
        {
            zipJunction.More_Action_Needed__c = false;
        }
        Database.update(zipJunctions, false);
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
}