@isTest
public class testCaseUpdateFix {
    static void setup(){
        addUtilityClass.addAccountTest();
    }
    public static testmethod void testMethod1(){
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        setup();
        Managed_Repair_Network__c mrpCase = new Managed_Repair_Network__c();
        mrpCase.Workflow_Status__c = 'New';
        mrpCase.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpCase.Claim_Number__c = 'CDP-000969281';
        mrpCase.MFN__c = '043W70H1';
        mrpCase.Claim__c = 'CDP-0009692811';
        mrpCase.Subject_Line__c = 'New Claim4';
        insert mrpCase;
        Case caseObj = new Case();
        caseObj.Workflow_Status__c = 'New';
        caseObj.Link_to_Claim_System__c = 'Test';
        caseObj.Claim_Number__c = 'CDP-26546111';
        caseObj.MFN__c = '41564';
        caseObj.Claim__c = 'S0004899511';
        caseObj.Subject = 'New Claim';
        insert caseObj;
        caseObj.Claim__c = 'CDP-000874115';
        update caseObj;
    }
    public static testMethod void testMethod2(){  
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        setup();
        case c = new case();
        c.claim__c = 'O 123';
        c.RecordTypeId = devRecordTypeId;
        insert c;
        case co = new case();
        co.claim__c = '123';
        co.RecordTypeId = devRecordTypeId;
        insert co;
        case co2 = new case();
        co2.claim__c = '123';
        co2.RecordTypeId = devRecordTypeId;
        insert co2;
        case co3 = new case();
        co3.claim__c = '123';
        co3.RecordTypeId = devRecordTypeId;
        insert co3;
        case co4 = new case();
        co4.claim__c = 'S123';
        co4.RecordTypeId = devRecordTypeId;
        insert co4;
        co4.Program_Manager__c = 'Donald Crouch';
        system.assertEquals(2, [SELECT ParentId FROM Case WHERE ParentId != null].size());
    }
    
}