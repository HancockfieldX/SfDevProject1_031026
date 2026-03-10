public class CaseBannerController {

        @AuraEnabled
    public static Boolean getRecordInfo( String recordId) 
    {
        Boolean response  = false;
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('case'))
        {
           list<Case>  cases = [SELECT Id, CaseNumber, Management_Case_Lock__c FROM Case WHERE id=:recordId];
            if(cases.size()>0)
            {
                Case cs = cases[0];
                if(cs.Management_Case_Lock__c)
                {
                    response = true;
                }
            }
        }
        else if (sObjName.equalsIgnoreCase('Engineering__c'))
        {
            list<Engineering__c>  enggs = [SELECT Id, Name, Management_Case_Lock__c FROM Engineering__c WHERE id=:recordId];
            if(enggs.size()>0)
            {
                Engineering__c engg = enggs[0];
                if(engg.Management_Case_Lock__c)
                {
                    response = true;
                }
            }
        }
        else if (sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            list<Managed_Repair_Network__c>  mrns = [SELECT Id, case__r.Management_Case_Lock__c FROM Managed_Repair_Network__c WHERE id=:recordId];
            if(mrns.size()>0)
            {
                Managed_Repair_Network__c mrn = mrns[0];
                if(mrn.case__r.Management_Case_Lock__c)
                {
                    response = true;
                }
            }
        }
        return response;
    }
}