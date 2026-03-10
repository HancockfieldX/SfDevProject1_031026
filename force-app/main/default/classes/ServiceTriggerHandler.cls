global class ServiceTriggerHandler implements Database.Batchable<String> , Database.Stateful , Database.AllowsCallouts{
    
    global list<String> serviceIds;
    global ServiceTriggerHandler(list<String> serviceIds1)
    {
        serviceIds = serviceIds1;
    }
    global  list<String> start(Database.BatchableContext bc) 
    {
        
        return serviceIds;
    }
    global  void execute(Database.BatchableContext BC, list<String>  serviceProvidersIds)
    {
        for(String str:serviceProvidersIds)
        {
            
            list<Service_Provider_Questionnaire__c> services = [SELECT Id, Unverified_Zip_Codes_1__c, Unverified_Zip_Codes_2__c, Service_Territory_Zip__c, 
                                                                Service_Territory_Zip2__c FROM Service_Provider_Questionnaire__c
                                                                WHERE id=:str];
            if( services.size()>0 )
            {
                Service_Provider_Questionnaire__c  service = services[0];
                Set<String> zipSet = new Set<String>();
                String ServiceTerritoryZip = service.Service_Territory_Zip__c;
                String ServiceTerritoryZip2 = service.Service_Territory_Zip2__c;
                String UnverifiedZipCodes1 = service.Unverified_Zip_Codes_1__c;
                String UnverifiedZipCodes2 = service.Unverified_Zip_Codes_2__c;
                if(ServiceTerritoryZip!=null)
                {
                    zipSet.addAll(ServiceTerritoryZip.split(','));
                }
                if(ServiceTerritoryZip2!=null)
                {
                    zipSet.addAll(ServiceTerritoryZip2.split(','));
                }
                if(UnverifiedZipCodes1!=null)
                {
                    zipSet.addAll(UnverifiedZipCodes1.split(','));
                }
                if(UnverifiedZipCodes2!=null)
                {
                    zipSet.addAll(UnverifiedZipCodes2.split(','));
                }
                list<String> zipList = new list<String>();
                zipList.addAll(zipSet);
                if( zipList.size() > 20000 )
                {
                    String part1 = ''; String part2 = '';
                    for(Integer i = 0;i<20000;i++)
                    {
                        part1 = part1 +zipList[i]+',';
                    }
                    for(Integer i = 20000;i<zipList.size();i++)
                    {
                        part2 = part2 + zipList[i] +',';
                    }
                    service.Service_Territory_Zip__c  = part1; 
                    service.Service_Territory_Zip2__c  = part2;
                }
                else
                {
                    String part1 = '';
                    for(Integer i = 0;i<zipList.size();i++)
                    {
                        part1 = part1 + zipList[i] +',';
                    }
                    service.Service_Territory_Zip__c  = part1; 
                }
                service.Unverified_Zip_Codes_1__c = null;
                service.Unverified_Zip_Codes_2__c = null;
                service.Verify_Zip_Codes__c = false;
                update service;
                
                
                
            }
            
            
            
            
        }
    }
    global  void finish(Database.BatchableContext BC)
    {
        if(serviceIds.size()>0)
        {
            Database.executeBatch(new VerifyZipCodeJunctionBatch(serviceIds),1);
        }
    }
}