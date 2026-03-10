public class mrnTriggerHandler {
/*
        public static void onBeforeInsert(List<Managed_Repair_Network__c> newList) {
        addAccount(newList);
    } 
    	private static void addAccount(List<Managed_Repair_Network__c> newList) {
        Account[] A = [Select ID, Name From Account Where Name Like 'American Integrity%' Limit 1];
        Account[] M = [Select ID, Name From Account Where Name Like 'Maison Insurance%' Limit 1]; 
        Account[] S = [Select ID, Name From Account Where Name Like 'Swyfft%' Limit 1];
        Account[] O = [Select ID, Name From Account Where Name Like 'Olympus Insurance%' Limit 1];
        
        for(Managed_Repair_Network__c mrnRec : newList) {
            if(mrnRec.claim__c != null && A.size() > 0  && mrnRec.Claim__c.startswithignorecase('C')){
                mrnRec.accounts__c = A[0].id;
                
            }
             if(mrnRec.claim__c != null && M.size() > 0 && (mrnRec.Claim__c.startswithignorecase('M') || mrnRec.Claim__c.startswithignorecase('W') || mrnRec.Claim__c.startswithignorecase('H') || mrnRec.Claim__c.isNumeric())){
                mrnRec.accounts__c = M[0].id;
                
            }
            if(mrnRec.claim__c != null && S.size() > 0 && (mrnRec.Claim__c.startswithignorecase('S') || mrnRec.Claim__c.containsIgnoreCase('SWYC'))){
                mrnRec.accounts__c = S[0].id;
                
            }
            if(mrnRec.claim__c != null && O.size() > 0 && mrnRec.Claim__c.startswithignorecase('O')){
                mrnRec.accounts__c = O[0].id;
                
            }
            
        } 
    }
*/
}