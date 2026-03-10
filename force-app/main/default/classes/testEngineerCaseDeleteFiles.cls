@isTest
public class testEngineerCaseDeleteFiles {
    static void setup(){
        addUtilityClass.addAccountTest();
    }
    public static testmethod void testEngineerFileDelete(){
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        setup();
        Case engCase = new Case();
        engCase.Claim_Number__c = '500';
        insert engCase;
        ContentVersion con2 = new ContentVersion();
        con2.Title = 'Test Deletion';
        con2.ContentLocation = 's';
        con2.PathOnClient = 'Test Deletion.jpg';
        con2.Ismajorversion = True;
        con2.VersionData = Blob.valueOf('Test Content2');
        insert con2;
        ContentDocumentLink cd3 = new ContentDocumentLink();
        ContentVersion rel2 = [Select ID, ContentDocumentId From ContentVersion Where ID = :con2.Id];
        cd3.ContentDocumentId = rel2.ContentDocumentId;
        cd3.LinkedEntityId = engCase.Id;
        cd3.ShareType = 'I';
        insert cd3;
        update engCase;
		List<ContentDocumentLink> content = [Select ID From ContentDocumentLink Where LinkedEntityID = :engCase.Id];
        //System.assertEquals(content.size(), 0);
    }
}