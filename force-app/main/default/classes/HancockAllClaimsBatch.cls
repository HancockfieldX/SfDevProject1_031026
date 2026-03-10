global class HancockAllClaimsBatch  implements Database.Batchable<Case>, Database.AllowsCallouts {
    
    global String HancockAccountId;
    
    
    
    global list<Case> start(Database.BatchableContext BC) {
        String Hancock_Service_Provider = label.Hancock_Service_Provider;
        String Hancock_Engineering_Firm = label.Hancock_Engineering_Firm;
        list<Case> cases = new list<Case>();
        if(! Test.isRunningTest() ) {
            cases = [SELECT Id,CaseNumber, Claim__c, Claim_Number__c, CreatedDate,RecordTypeId,Hancock_Claim_Id__c FROM Case 
                            WHERE (  Selected_Engineering_Firm__c=:Hancock_Engineering_Firm OR Service_Provider__c=:Hancock_Service_Provider) AND
                            ( Hancock_Claim_Id__c = null OR Hancock_Claim_Id__c = '') ORDER BY CreatedDate DESC ];  
        }
        else {
            cases = [SELECT Id,CaseNumber, Claim__c, Claim_Number__c, CreatedDate,RecordTypeId,Hancock_Claim_Id__c FROM Case ORDER BY CreatedDate DESC ];  
        }
        
        System.debug('cases=>'+cases.size());
        return cases;
    }
    
    global void execute(Database.BatchableContext BC, list<Case> cases) {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        list<Case> casesToUpdate = new list<Case>();
        
        for(Case cs : cases  ) {
            String claimResponse;
            if( cs.RecordTypeId == mrnRecordTypeId ) {
                claimResponse = HancockService.getClaimDetailsByClaimNumber(cs.Claim__c);
            }
            else {
                claimResponse = HancockService.getClaimDetailsByClaimNumber(cs.Claim_Number__c); 
            }
            
            if( claimResponse !=null && claimResponse != '' ) {
                Map<String,Object> mapOfClaim = (Map<String,Object>)JSON.deserializeUntyped(claimResponse);
                if( mapOfClaim != null && mapOfClaim.containsKey('claimId') ) {
                    String claimId = String.valueOf( mapOfClaim.get('claimId') );
                    cs.Hancock_Claim_Id__c = claimId;
                    casesToUpdate.add(cs);
                }
            }
            
        }
        
        if( !casesToUpdate.isEmpty() ) {
            Database.SaveResult[] srList = Database.update(casesToUpdate, false);
        }
        
        
    }
    
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
}