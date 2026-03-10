public class ProfileTriggerHelper {
    
    public static void validateInsertData( Map<Id,Profile__c> newMap )
    {
        list<String> profiles = new list<String>();
        Map<String,String> mapProfiles =  new Map<String,String>();
        for(Profile__c   profile:newMap.values())
        {
            if( profile.Profile_Id__c != null)
            {
                profiles.add(profile.Id);  
            }
        }
        if(profiles.size()>0)
        {
            Database.executeBatch(new GetAllProfilesBatch(profiles), 1 );
        }
    }
    
    public static void validateUpdateData(Map<Id,Profile__c> oldMap,Map<Id,Profile__c> newMap)
    {
        list<String> profiles = new list<String>();
        Map<String,String> mapProfiles =  new Map<String,String>();
        for(Profile__c   profile:newMap.values())
        {
            Profile__c   profileOld = oldMap.get(profile.Id);
            if(profileOld.Updated_at__c  == profile.Updated_at__c )
            {
                if(profileOld.Profile_Id__c  != profile.Profile_Id__c )
                {
                    profiles.add(profile.Id);  
                }
            }
            
        }
        if(profiles.size()>0)
        {
            Database.executeBatch(new GetAllProfilesBatch(profiles), 1 );
        }
        
    }
    
    
    public static void updateServiceProviderOnUpdate(Map<Id,Profile__c> oldMap,Map<Id,Profile__c> newMap)
    {
       Map<String,Profile__c> mapOfProfileandServiceProvider = new Map<String,Profile__c>();
        Map<String,STR_Service_Territory__c> mapOfterritorries = new Map<String,STR_Service_Territory__c>();
        for(Profile__c  profile:newMap.values())
        {
            if(profile.Service_Provider__c != null)
            {
                mapOfProfileandServiceProvider.put(profile.Service_Provider__c,profile);
            }
            
        }
        list<STR_Service_Territory__c> territorries = [SELECT Id, Name, ServiceTerritoryZip__c, ServiceTerritoryZip2__c, profile__c
                                                       ,Territory_State_By_Zip__c  ,Territory_State_By_Zip2__c
                                            FROM STR_Service_Territory__c WHERE profile__c in :newMap.keySet() ];
        for(STR_Service_Territory__c  territory:territorries)
        {
              mapOfterritorries.put(territory.profile__c,territory);
            
        }
        list<Service_Provider_Questionnaire__c> services = new list<Service_Provider_Questionnaire__c>();
        for(String  str:mapOfProfileandServiceProvider.keySet())
        {
            Set<String> zipCodes = new Set<String>();
            Service_Provider_Questionnaire__c service = new Service_Provider_Questionnaire__c();
            service.id = str;
            String profileId =  mapOfProfileandServiceProvider.get(str).id;
            service.Profile__c = profileId;
            service.Services_Performed__c = mapOfProfileandServiceProvider.get(str).SPR_ServicesPerformed__c;
            if(mapOfterritorries.keySet().contains(profileId))
            {
                STR_Service_Territory__c  territory = mapOfterritorries.get(profileId);
                if(territory.ServiceTerritoryZip__c != null)
                {
                    list<String> zip1 = territory.ServiceTerritoryZip__c.split(';');
                    zipCodes.addAll(zip1);
                }
                if(territory.ServiceTerritoryZip2__c != null)
                {
                    list<String> zip1 = territory.ServiceTerritoryZip2__c.split(';');
                    zipCodes.addAll(zip1);
                }
                if(territory.Territory_State_By_Zip__c != null)
                {
                    list<String> zip1 = territory.Territory_State_By_Zip__c.split(';');
                    zipCodes.addAll(zip1);
                }
                if(territory.Territory_State_By_Zip2__c != null)
                {
                    list<String> zip1 = territory.Territory_State_By_Zip2__c.split(';');
                    zipCodes.addAll(zip1);
                }
                list<String> zipList = new list<String>();
                zipList.addAll(zipCodes);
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
                
            }
            services.add(service);
        }
        if(services.size()>0)
        {
            update services;
        } 
    }
    
   
}