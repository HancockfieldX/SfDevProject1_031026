@isTest
public class testFeedItemClassTrigger {
	
    public static testmethod void testChatterPost(){
        Engineering__c eng = new Engineering__c();
        eng.claim_number__c = 'hello';
        insert eng;
        feeditem f = new feedItem();
        f.parentid = eng.id;
        f.body = 'hello';
        insert f;
        f.Visibility = 'allusers';
        update f;
        Case C = [Select ID From Case Where Engineering_ID__C =:eng.Id];
        Feeditem relation = [Select ID, ParentID, body From Feeditem Where ParentID=:c.id];
        
        system.debug(relation);
        system.assertEquals(relation.Body, f.Body);
    }
        public static testmethod void testChatterPostCase(){
        Case cas = new Case();
        cas.claim_number__c = 'hello2';
        insert cas;
        feeditem f = new feedItem();
        f.parentid = cas.id;
        f.body = 'hello';
        insert f;
        f.Visibility = 'allusers';
        update f;
        Engineering__c engineer = [Select ID From Engineering__c Where case__C =:cas.Id];
        Feeditem relationCase = [Select ID, ParentID, body From Feeditem Where ParentID=:engineer.id];
        
        system.debug(relationCase);
        system.assertEquals(relationCase.Body, f.Body);
    }
}