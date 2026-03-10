@isTest
public class SyncCaseToEngineering_Test {

    @isTest
    public static void coverAllMtd(){
        Case_Engineering_Mapping__mdt csmeta = new Case_Engineering_Mapping__mdt();
        csmeta.MasterLabel = 'Test';
        csmeta.Case_Field__c = 'Claim_Number__c';
        csmeta.DeveloperName = 'Test';
        csmeta.Engineering_Field__c = 'Claim_Number__c';
        csmeta.Type__c = 'String';
        
        case cs = new Case();
        cs.Claim_Number__c = 'Claim 12';
        insert cs;
        set<string> csId = new set<string>();
        csId.add(cs.Id);
        SyncCaseToEngineering.updateMilestonesField(csId);
        cs.Claim_Number__c = 'Claim 123';
        update cs;
        
        delete cs;
    }
}