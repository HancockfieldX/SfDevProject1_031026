public class feedItemClassHandler {
    public static void onBeforeInsert(List<FeedItem> newList) {
        
    }
    
    public static void onBeforeUpdate(List<FeedItem> newList, Map<Id, FeedItem> oldMap) {
        
    }
    
    
    public static void onAfterInsert(List<FeedItem> newList) {
        insertFeedItemOnCase(newList);
        insertFeedItemOnEngineering(newList);
        insertFeedItemOnMrn(newList);
    }
    
    public static void onAfterUpdate(List<Feeditem> newList, Map<Id, FeedItem> oldMap) {
        
    }
    
    
    // Insert all Feeditems to related Case Object
    private static void insertFeedItemOnCase(List<FeedItem> newList) {
        Map<ID, FeedItem> mapEngToCaseFeed = new Map<ID, Feeditem>();
        Map<ID, FeedItem> mapMrnToCaseFeed = new Map<ID, Feeditem>();
        
        for(FeedItem feed : newList) {
            if (feed.ParentId.getSObjectType() == Engineering__C.SObjectType){                         
                mapEngToCaseFeed.put(feed.parentid, feed);
                system.debug('Eng Map Size: ' + mapEngToCaseFeed.size());
            }
            if (feed.ParentId.getSObjectType() == Managed_Repair_Network__c.SObjectType){
                mapMrnToCaseFeed.put(feed.parentid, feed);
            }
        }
        
        List<FeedItem> populateDefaultList = new List<FeedItem>();
        if(mapEngToCaseFeed.size() > 0){
            system.debug('mapEngToCaseFeed.keyset() : ' + mapEngToCaseFeed.keyset());
            List<Engineering__c> relatedEngCases = [SELECT Id, Case__c FROM Engineering__c Where Id IN :mapEngToCaseFeed.keyset()];
            for(Engineering__c eng : relatedEngCases){
                FeedItem rel = mapEngToCaseFeed.get(eng.id);
                FeedItem newCaseFeed = new feedItem();
                newCaseFeed.ParentId = eng.case__c;
                newCaseFeed.Body = rel.body.remove('<p>');
                newCaseFeed.Body = newCaseFeed.body.remove('</p>');
                newCaseFeed.Visibility = 'AllUsers';
                populateDefaultList.add(newCaseFeed);
            }
        }
  
        if(mapMrnToCaseFeed.size() > 0){
            List<Case> relatedMrnCases = [Select ID, Managed_Repair_Network__c From Case Where Managed_Repair_Network__c IN :mapMrnToCaseFeed.keyset()];
            for(Case C : relatedMrnCases){
                FeedItem rel = mapMrnToCaseFeed.get(c.Managed_Repair_Network__c);
                FeedItem newCaseFeed = new feedItem();
                newCaseFeed.ParentId = c.Id;
                newCaseFeed.Body = rel.body.remove('<p>');
                newCaseFeed.Body = newCaseFeed.body.remove('</p>');
                newCaseFeed.Visibility = 'AllUsers';
                populateDefaultList.add(newCaseFeed);
            } 
        }
        StopTriggerRecursion.stopFeedItem = false;
        insert populateDefaultList;
    }
    
    private static void insertFeedItemOnEngineering(List<FeedItem> newList) {
        Map<ID, FeedItem> mapCaseToEngFeed = new Map<ID, Feeditem>();
        for(FeedItem feed : newList) {
            if (feed.ParentId.getSObjectType() == Case.SObjectType){                         
                mapCaseToEngFeed.put(feed.parentid, feed);
            }
        }
        List<FeedItem> populateDefaultList = new List<FeedItem>();
        List<Engineering__c> relatedEng = [Select ID, case__c From Engineering__c Where case__c IN:mapCaseToEngFeed.keyset()];
        for(Engineering__c eng : relatedEng){
            FeedItem rel = mapCaseToEngFeed.get(eng.case__C);
            FeedItem newCaseFeed = new feedItem();
            newCaseFeed.ParentId = eng.Id;
            newCaseFeed.Body = rel.body.remove('<p>');
            newCaseFeed.Body = newCaseFeed.body.remove('</p>');
            newCaseFeed.Visibility = 'AllUsers';
            populateDefaultList.add(newCaseFeed);
        }
        StopTriggerRecursion.stopFeedItem = false;
        insert populateDefaultList;
    }
    
    private static void insertFeedItemOnMrn(List<FeedItem> newList) {
        Map<ID, FeedItem> mapCaseToMrnFeed = new Map<ID, Feeditem>();
        for(FeedItem feed : newList) {
            if (feed.ParentId.getSObjectType() == Case.SObjectType){                         
                mapCaseToMrnFeed.put(feed.parentid, feed);
            }
        }
        List<FeedItem> populateDefaultList = new List<FeedItem>();
        List<Managed_Repair_Network__c> relatedMRN = [Select ID, case__c From Managed_Repair_Network__c Where case__c IN :mapCaseToMrnFeed.keyset()];
        for(Managed_Repair_Network__c mrn : relatedMRN){
            FeedItem rel = mapCaseToMrnFeed.get(mrn.case__C);
            FeedItem newCaseFeed = new feedItem();
            newCaseFeed.ParentId = mrn.Id;
            newCaseFeed.Body = rel.body.remove('<p>');
            newCaseFeed.Body = newCaseFeed.body.remove('</p>');
            newCaseFeed.Visibility = 'AllUsers';
            populateDefaultList.add(newCaseFeed);
        }
        StopTriggerRecursion.stopFeedItem = false;
        insert populateDefaultList;
    }
}