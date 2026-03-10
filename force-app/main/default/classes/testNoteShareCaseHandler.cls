@isTest
public class testNoteShareCaseHandler {
    
    static void setup(){
        addUtilityClass.addAccountTest();
    }
    public static testmethod void testNoteShareEng(){
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        setup();
        Case caseObj = new Case();
        caseObj.Workflow_Status__c = 'New';
        caseObj.RecordTypeId = devRecordTypeId;
        caseObj.Link_to_Claim_System__c = 'Test';
        caseObj.Claim_Number__c = 'CDP-26546111';
        caseObj.MFN__c = '41564';
        caseObj.Claim__c = 'S0004899511';
        caseObj.Subject = 'New Claim';
        insert caseObj; 
        ContentNote contentNote = new ContentNote();
        contentNote.Title = 'Note Added to Claim ';
        contentNote.Content = Blob.valueOf('emailBodyNoteContent');
        insert contentNote;       
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseObj.Id;
        cdl.ContentDocumentId = contentNote.Id;
        cdl.ShareType = 'V';
        insert cdl;
        caseobj.Adjuster_Name__c = 'Arn';
        update caseobj;
        caseobj.Fix_Automation_Field__c = True;
        update caseObj;
    }
        public static testmethod void testNoteShareMRP(){
        Id devRecordTypeIdMRP = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        setup();
        Case caseObjMRP = new Case();
        caseObjMRP.Workflow_Status__c = 'New';
        caseObjMRP.Link_to_Claim_System__c = 'Test';
        caseObjMRP.Claim_Number__c = 'CDP-26546111';
        caseObjMRP.MFN__c = '41564';
        caseObjMRP.RecordTypeId = devRecordTypeIdMRP;
        caseObjMRP.Claim__c = 'S0004899511';
        caseObjMRP.Subject = 'New Claim';
        insert caseObjMRP; 
        ContentNote contentNote = new ContentNote();
        contentNote.Title = 'Note Added to Claim ';
        contentNote.Content = Blob.valueOf('emailBodyNoteContent');
        insert contentNote;       
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseObjMRP.Id;
        cdl.ContentDocumentId = contentNote.Id;
        cdl.ShareType = 'V';
        insert cdl;
        caseObjMRP.Adjuster_Name__c = 'Arn';
        update caseobjMRP;
        caseObjMRP.Fix_Automation_Field__c = True;
        update caseObjMRP;
    }
}