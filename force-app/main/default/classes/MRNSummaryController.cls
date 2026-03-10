public class MRNSummaryController {
    
    @AuraEnabled
    public static String getCaseRecord( String recordId) {
        list<Case> cases = new  list<Case>();
        Boolean isCaseShown;Boolean isPNRShown;
        Managed_Repair_Network__c mrn =   [SELECT Id, Name,Acount_Name__c, Case__c,Claim_Job_Type__c	 FROM Managed_Repair_Network__c WHERE id=:recordId];
        if(mrn.Claim_Job_Type__c != null && mrn.Claim_Job_Type__c != '')
        {
            if(mrn.Claim_Job_Type__c == 'ALE')
            {
                isCaseShown = true;
            }
            else
            {
                isCaseShown = false;
            }
            if(mrn.Claim_Job_Type__c == 'ALE'  || mrn.Claim_Job_Type__c == 'PEER / COMP' || mrn.Claim_Job_Type__c == 'Managed Repair' || mrn.Claim_Job_Type__c.equalsIgnoreCase('General Contractor'))
            {
                isPNRShown = true;
            }
            else
            {
                isPNRShown = false;
            }
        }
        else
        {
            isCaseShown = false;
            isPNRShown = false;
        }
        wrapper  wrap = new wrapper();
        wrap.isCaseShown = isCaseShown;
        wrap.isPNRShown = isPNRShown;
        wrap.AccountName = mrn.Acount_Name__c;
        String response = JSON.serialize(wrap);
        return response;
        
    }
    public class wrapper{
        public boolean isCaseShown { get; set;}
        public boolean isPNRShown { get; set;}
        public String AccountName { get; set;}
        
    }
}