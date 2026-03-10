public class CaseComponentController {

    @AuraEnabled(cacheable=true)
    public static String getAccountName(String recordId)
    {
        list<Case> cases = [SELECT id,Account.Name FROM Case WHERE id=:recordId ];
        if(cases.size()>0)
        {
            return cases[0].Account.Name;
        }
        return null;
    }
}