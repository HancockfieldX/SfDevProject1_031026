global class UpdateZipCodeJunctionBatch implements Database.Batchable<STR_Service_Territory__c> , Database.Stateful , Database.AllowsCallouts {
    
    global list<String> profilesIds;
    global list<Service_Provider_Zip_Code_Junction__c> junctionRecordsfordeleteBatch = new list<Service_Provider_Zip_Code_Junction__c>();
    global Map<String,Set<String>> mapOfCodes = new Map<String,Set<String>>();
    global Map<String,Set<String>> mapOfBadCodes = new Map<String,Set<String>>();
    global Map<String,Set<String>> mapOfServices = new Map<String,Set<String>>();
    global UpdateZipCodeJunctionBatch(list<String> profilesIds1)
    {
        profilesIds = profilesIds1;
    }
    global  list<STR_Service_Territory__c> start(Database.BatchableContext bc) 
    {
        list<STR_Service_Territory__c> serviceTerritories = [SELECT Id, Name, ServiceTerritoryZip__c,ServiceTerritoryZip2__c,profile__r.Service_Provider__c,
                                                             profile__r.Profile_Status__c,Territory_State_By_Zip__c  ,Territory_State_By_Zip2__c
                                                             FROM STR_Service_Territory__c
                                                             WHERE profile__c in :profilesIds ];
        
        
        return serviceTerritories;
    }
    
    
    global  void execute(Database.BatchableContext BC, list<STR_Service_Territory__c>  serviceTeritories)
    {
        Set<Service_Provider_Zip_Code_Junction__c> junctionRecordstodelete  = new Set<Service_Provider_Zip_Code_Junction__c>();
        STR_Service_Territory__c serviceTerritory = serviceTeritories[0];
        if(serviceTerritory.Profile__r.Service_Provider__c != null )
        {
            list<Service_Provider_Zip_Code_Junction__c> junctionRecords  = [SELECT Id, Service_Provider__c, Zip_Code__c,Zip_Code__r.Name
                                                                            FROM Service_Provider_Zip_Code_Junction__c
                                                                            WHERE Service_Provider__c=:serviceTerritory.Profile__r.Service_Provider__c
                                                                            AND More_Action_Needed__c=false];
            list<Service_Provider_Zip_Code_Junction__c> badJunctionRecords  = [SELECT Id, Service_Provider__c, Zip_Code__c,Zip_Code__r.Name
                                                                            FROM Service_Provider_Zip_Code_Junction__c
                                                                            WHERE Service_Provider__c=:serviceTerritory.Profile__r.Service_Provider__c
                                                                            AND More_Action_Needed__c=true];
            Service_Provider_Questionnaire__c serviceProviders = [SELECT Id, Name,Zip_Codes__c,Service_Territory_Zip__c,Service_Territory_Zip2__c,
                                                                  Unverified_Zip_Codes_1__c,Unverified_Zip_Codes_2__c,Zip_Codes_Verified_By_User__c,
                                                                  Zip_Codes_Verified_By_User2__c
                                                                        FROM Service_Provider_Questionnaire__c 
                                                                  WHERE id=:serviceTerritory.Profile__r.Service_Provider__c];
            Set<String> codes = new Set<String>();
            Set<String> badCodes = new Set<String>();
            
            String Serviecs = '';
            if(serviceProviders.Service_Territory_Zip__c != null)
            {
                list<String> zip = new list<String>();
                Serviecs = serviceProviders.Service_Territory_Zip__c;
                zip = Serviecs.split(',');
                codes.addAll(zip);
            }
            if(serviceProviders.Service_Territory_Zip2__c != null)
            {
                list<String> zip = new list<String>();
                Serviecs = serviceProviders.Service_Territory_Zip2__c;
                zip = Serviecs.split(','); codes.addAll(zip);
            }
            
           /* if(serviceProviders.Unverified_Zip_Codes_1__c != null)
            {
                list<String> zip = new list<String>();
                Serviecs = serviceProviders.Unverified_Zip_Codes_1__c;
                zip = Serviecs.split(',');
                badCodes.addAll(zip);
            }
            if(serviceProviders.Unverified_Zip_Codes_2__c != null)
            {
                list<String> zip = new list<String>();
                Serviecs = serviceProviders.Unverified_Zip_Codes_2__c;
                zip = Serviecs.split(','); badCodes.addAll(zip);
            } */
            if(serviceProviders.Zip_Codes_Verified_By_User__c != null)
            {
                list<String> zip = new list<String>();
                Serviecs = serviceProviders.Zip_Codes_Verified_By_User__c;
                zip = Serviecs.split(',');
                for(String str:zip)
                {
                    if( badCodes.contains(str) )
                    {
                        badCodes.remove(str);codes.add(str);
                    }
                }
                
            }
             if(serviceProviders.Zip_Codes_Verified_By_User2__c != null)
            {
                list<String> zip = new list<String>();
                Serviecs = serviceProviders.Zip_Codes_Verified_By_User2__c;
                zip = Serviecs.split(','); 
                for(String str:zip)
                {
                    if( badCodes.contains(str) )
                    {
                        badCodes.remove(str);codes.add(str);
                    }
                }
            }
            
            for(Service_Provider_Zip_Code_Junction__c  junction:junctionRecords)
            {
                if(codes.contains(junction.Zip_Code__r.Name)) 
                {
                    codes.remove(junction.Zip_Code__r.Name);
                } else
                {
                    junctionRecordstodelete.add(junction);
                }
            }
            for(Service_Provider_Zip_Code_Junction__c  junction:badJunctionRecords)
            {
                if(badCodes.contains(junction.Zip_Code__r.Name)) { badCodes.remove(junction.Zip_Code__r.Name);
                } else { junctionRecordstodelete.add(junction);
                }
            }
			
            junctionRecordsfordeleteBatch.addAll(junctionRecordstodelete);
            mapOfCodes.put(serviceTerritory.Profile__r.Service_Provider__c, codes);
            if(badCodes.size()>0)  {  mapOfBadCodes.put(serviceTerritory.Profile__r.Service_Provider__c, badCodes);  }
           
            
            
        }
    }
    global  void finish(Database.BatchableContext BC)
    {
        list<ZipCodeJunction> objs = new list<ZipCodeJunction>();
        list<ZipCodeJunction> objs1 = new list<ZipCodeJunction>();
        for(String str:mapOfCodes.keySet())
        {
            Set<String> codes = mapOfCodes.get(str);
            list<String> codeList = new list<String>();
            codeList.addAll(codes);
            do {
                
                Set<String> tempSet1 = new Set<String>();
                if(codeList.size()>9000)
                {
                    for(Integer i = 0; i < 9000;i++)
                    {
                        tempSet1.add(codeList[i]);
                    }
                    for(Integer i = 0; i < 9000;i++)
                    {
                        codeList.remove(0);
                    }
                    ZipCodeJunction obj = new ZipCodeJunction();
                    obj.serviceProviderId = str;obj.codes = tempSet1;obj.moreActionNeeded = false;
                    objs.add(obj);
                }
                else
                {
                     for(String code:codeList)
                    {
                        tempSet1.add(code);
                    }
                     for(Integer i = 0; i < tempSet1.size();i++)
                    {
                        codeList.remove(0);
                    }
                    ZipCodeJunction obj = new ZipCodeJunction();
                    obj.serviceProviderId = str;
                    obj.codes = tempSet1;
                    obj.moreActionNeeded = false;
                    objs.add(obj);
                }
                
            } while (codeList.size() !=0 );
            
            
        }
        
      /*  for(String str:mapOfBadCodes.keySet())
        {
            Set<String> codes = mapOfBadCodes.get(str);
            list<String> codeList = new list<String>();
            codeList.addAll(codes);
            do {
                
                Set<String> tempSet1 = new Set<String>();
                if(codeList.size()>9000)
                {
                    for(Integer i = 0; i < 9000;i++)
                    {
                        tempSet1.add(codeList[i]);
                    }
                    for(Integer i = 0; i < 9000;i++)
                    {
                        codeList.remove(0);
                    }
                    ZipCodeJunction obj = new ZipCodeJunction();
                    obj.serviceProviderId = str;obj.codes = tempSet1;obj.moreActionNeeded = true;
                    objs1.add(obj);
                }
                else
                {
                     for(String code:codeList)
                    {
                        tempSet1.add(code);
                    }
                     for(Integer i = 0; i < tempSet1.size();i++)
                    {
                        codeList.remove(0);
                    }
                    ZipCodeJunction obj = new ZipCodeJunction();
                    obj.serviceProviderId = str;
                    obj.codes = tempSet1;
                    obj.moreActionNeeded = true;
                    objs1.add(obj);
                }
                
            } while (codeList.size() !=0 );
            
            
        }
*/
        System.debug('objs'+objs);
            System.debug('objs1'+objs1);
        if(objs.size()+objs1.size() >50000)
        {
            Database.executeBatch(new ZipCodeBatchHelper(objs), 1);
           // Database.executeBatch(new ZipCodeBatchHelper(objs1), 1);
        }
        else
        {
            System.debug('1');
            System.debug('objs='+objs);
            objs.addAll(objs1);
            if(!Test.isRunningTest()){  Database.executeBatch(new ZipCodeBatchHelper(objs), 1); 
            }
            
        }
        
        Database.executeBatch(new MassDeleteJunctionRecord(junctionRecordsfordeleteBatch), 200);
    }
}