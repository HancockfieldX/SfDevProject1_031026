global class ZipCodeBatchHelper  implements Database.Batchable<Object> , Database.Stateful , Database.AllowsCallouts{
    
    global Set<String> zips;
    global String serviceProviderId;
    global String servicesPerformed;
    global Boolean isBadCodes;
    global Map<String,Set<String>> mapOfCodes = new Map<String,Set<String>>();
    global list<Object> objs = new list<ZipCodeJunction>();
    global ZipCodeBatchHelper(list<Object> objs1)
    {
        objs = objs1;
    }
    global  list<Object> start(Database.BatchableContext bc) 
    {
        return objs;
    }
    global  void execute(Database.BatchableContext BC, list<Object>  objects)
    {
        ZipCodeJunction obj =  (ZipCodeJunction)objects[0];
        serviceProviderId = obj.serviceProviderId;
        Set<String> codes  = obj.codes;
        Boolean moreActionNeeded = obj.moreActionNeeded;
        codes.remove('');
        for(String str:codes)
        {
           System.debug('str='+str); 
        }
        list<Profile__c> profiles = [SELECT Id, Name, SPR_ServicesPerformed__c FROM Profile__c
                                     WHERE Service_Provider__c=:serviceProviderId LIMIT 1  FOR UPDATE];
        if(profiles.size()>0)
        {
          servicesPerformed = profiles[0].SPR_ServicesPerformed__c;  
        }
        System.debug('codes='+codes);
        list<Zip_Code__c> zipCodes = [SELECT Id, Name FROM Zip_Code__c WHERE name in :codes  FOR UPDATE];
        System.debug('zipCodes='+zipCodes);
        Map<String,String> mapOfZipcodes = new Map<String,String>();
        for(Zip_Code__c zipCode:zipCodes)
        {
            mapOfZipcodes.put(zipCode.Name, zipCode.id );
        }
        System.debug('mapOfZipcodes='+mapOfZipcodes);
        list<Service_Provider_Zip_Code_Junction__c> newjunctionRecords  = new list<Service_Provider_Zip_Code_Junction__c>();
        
        for(String str:codes)
        {
            if(mapOfZipcodes.keySet().contains(str))
            {
                Service_Provider_Zip_Code_Junction__c newjunction  = new Service_Provider_Zip_Code_Junction__c();
                newjunction.Zip_Code__c = mapOfZipcodes.get(str);
                newjunction.Service_Provider__c = serviceProviderId;
                newjunction.Services_Performed__c = servicesPerformed;
                if(moreActionNeeded != null)
                {
                   newjunction.More_Action_Needed__c = moreActionNeeded;  
                }
                else
                {
                    newjunction.More_Action_Needed__c = false; 
                }
                
                newjunctionRecords.add(newjunction);
            }
        }
        System.debug('newjunctionRecords='+newjunctionRecords );
        if(newjunctionRecords.size()>0)
        {
            insert newjunctionRecords;
        }
    }
    global  void finish(Database.BatchableContext BC)
    {
        
    }
}