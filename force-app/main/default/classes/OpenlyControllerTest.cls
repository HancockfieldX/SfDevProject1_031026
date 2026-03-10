@isTest
public class OpenlyControllerTest {
  
    @isTest
    public static void m1()
    {
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        Test.startTest();
        addUtilityClass.addAccountTest();
        Account acc = new Account();
        acc.Name = 'Openly Inc. t';
        insert acc;
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.MFN__c = '41564';
        caseRec.Claim__c = '12345';
        caseRec.Subject = 'New Claim';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Zip_code__c = '11111';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        insert caseRec;
        Case cs = new Case();
        cs.AccountId = acc.id;
        cs.Adjuster_Name__c = 'test case';
        cs.Claim_Number__c = 'qwerty';
        cs.RecordTypeId = engRecordTypeId;
        insert cs;
        Engineering__c engg = new Engineering__c();
        engg.Case__c = cs.Id;
        engg.Claim_Number__c = 'qwerty';
        insert engg;
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Subject_Line__c = 'New Claim';
        mrpRec.Accounts__c = acc.Id;
        insert mrpRec;
       
        OpenlyController.getCases();
        OpenlyController.getSingleCases( String.valueOf(mrpRec.Id) );
        OpenlyController.getSearchedCases( '043W70H' );
        OpenlyController.getSortedCases( 'Claim__c','ASC','' );
        OpenlyController.getEnggCases();
        OpenlyController.getEnggNotesHistory(engg.Id);
        OpenlyController.getSingleEnggCases(engg.Id);
        OpenlyController.getSortedEnggCases('Claim_Number__c','ASC','');
        OpenlyController.getSearchedEnggCases('searchKey');
        OpenlyController.readFieldSet('Openy_MRN_Export','Managed_Repair_Network__c');
        OpenlyController.getMRNNotesHistory( String.valueOf(mrpRec.Id) );
        OpenlyController.isUserAuthorized();
        //OpenlyController.addNotes(mrpRec.Id, 'note', 'header');
        String body = '[{"Note_ListView_Creation__c":"test 31","Id":"'+engg.Id+'"}]';
        OpenlyController.updateEngg(body);
        ApexPages.currentPage().getParameters().put('type', 'mrn');
        OpenlyExportController controller = new OpenlyExportController();
        ApexPages.currentPage().getParameters().put('type', 'engineering');
        OpenlyExportController controller1 = new OpenlyExportController();
        Test.stopTest();
    }
}