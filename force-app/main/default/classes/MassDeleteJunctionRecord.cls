global class MassDeleteJunctionRecord  implements Database.Batchable<Service_Provider_Zip_Code_Junction__c> , Database.Stateful , Database.AllowsCallouts{

    global list<Service_Provider_Zip_Code_Junction__c> junctionRecordstodelete;
    global MassDeleteJunctionRecord(list<Service_Provider_Zip_Code_Junction__c> junctionRecordstodelete1)
    {
        junctionRecordstodelete = junctionRecordstodelete1;
    }
     global list<Service_Provider_Zip_Code_Junction__c> start(Database.BatchableContext BC)
  {  
      if(junctionRecordstodelete.size()==0)
      {
        System.debug('no records to delete');  
      }
      return junctionRecordstodelete;
  }

    global void execute(Database.BatchableContext BC, List<Service_Provider_Zip_Code_Junction__c> records)
   {
       if(records.size()>0)
       {
           System.debug('records to delete'+records);  
           Database.delete(records, false);
          //delete records; 
       }
        
   }
    
  global void finish(Database.BatchableContext BC)
  {

  }
}