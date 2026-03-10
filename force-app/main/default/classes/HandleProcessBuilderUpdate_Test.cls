@IsTest
public class HandleProcessBuilderUpdate_Test {

    @IsTest
    public static void updateEngRec_Test(){
        Case_Engineering_Mapping__mdt csmeta = new Case_Engineering_Mapping__mdt();
        csmeta.MasterLabel = 'Test';
        csmeta.Case_Field__c = 'Claim_Number__c';
        csmeta.DeveloperName = 'Test';
        csmeta.Engineering_Field__c = 'Claim_Number__c';
        csmeta.Type__c = 'String';
        
        case cs = new Case();
        cs.Claim_Number__c = 'Claim 12';
        insert cs;
        
        List<Id> caseIds = new List<Id>();
        caseIds.add(cs.Id);
        set<string> caseset = new set<string>();
        caseset.add(cs.Id);
        HandleProcessBuilderUpdate.updateEngRec(caseIds);
        HandleProcessBuilderUpdate.getcaserec(caseset);
        Engineering__c eng = new Engineering__c();
        
    }
}