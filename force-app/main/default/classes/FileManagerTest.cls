@isTest
private class FileManagerTest {
    
    static Id caseRecordId;
    static Id contactId;
    
    @testSetup
        public static void testSetup()
        {
            Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
            account a = new account();
            a.name = 'American Integrity Insurance Co';
            insert a;
            account a2 = new account();
            a2.name = 'Maison Insurance';
            insert a2;
            account a3 = new account();
            a3.name = 'Swyfft';
            insert a3;
            account a4 = new account();
            a4.name = 'Olympus Insurance';
            insert a4;
            
            contact con = new contact();
            con.lastname = 'dev';
            con.AccountId = a.id;
            insert con;
            contactId = con.Id;
            
            Service_Provider_Questionnaire__c  service = new Service_Provider_Questionnaire__c();
            service.Name = 'test test';
            insert service;
            
            Case cs = new Case();
            cs.Subject = '12345';
            cs.Symbility_Assignment_Id__c = '-2147483647';
            cs.Claim_Number__c = 'qwe23456';
            cs.Claim__c = 'qwe23456';
            cs.red_flag_automation_check__c = true;
            cs.mfn__c = null;
            cs.AccountId = a3.Id;
            cs.Service_Provider__c = service.id;
            cs.Policyholder_Owner_Name__c = 'test test';
            cs.RecordTypeId = mrnRecordTypeId;
            insert cs;
            caseRecordId = cs.Id;

            ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = 'qwerty';
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf('note');
            objCntNote.Priority__c = 'High';
            objCntNote.Note_Creator__c = 'Gerg';  // ParentId
            insert objCntNote;
            ContentVersion objCntNote1 = new ContentVersion();
            objCntNote1.Title = 'qwerty';
            objCntNote1.PathOnClient = objCntNote.Title + '.snote';
            objCntNote1.VersionData = Blob.valueOf('note');
            objCntNote1.Priority__c = 'High';
            objCntNote1.Note_Creator__c = 'Gerg';  // ParentId
            insert objCntNote1;
        }

    @isTest
    static void testGetFiles() {
        Case cs = [SELECT Id FROM Case];
        Contact con = [SELECT Id FROM Contact];
        
        Test.startTest();
        Map<String, Object> result = FileManager.getFiles(cs.Id, '');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.containsKey('case'), 'Result should contain case');
        System.assert(result.containsKey('files'), 'Result should contain files');
    }

    @isTest
    static void testUploadFile() {
        String fileData = EncodingUtil.base64Encode(Blob.valueOf('Hello World'));
        String fileName = 'UploadedFile.txt';
        String contentType = 'text/plain';
		Case cs = [SELECT Id FROM Case];
        Contact con = [SELECT Id FROM Contact];
        
        Test.startTest();
        FileManager.uploadFile(con.Id, fileData, fileName, cs.Id, contentType, 'Final Engineer Report');
        Test.stopTest();

        List<ContentDocumentLink> links = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :cs.Id];
        System.assert(!links.isEmpty(), 'ContentDocumentLink should be created');
    }

    @isTest
    static void testCreateNote() {
        Case cs = [SELECT Id FROM Case];
        Contact con = [SELECT Id FROM Contact];
        Test.startTest();
        FileManager.createNote(cs.Id, 'Sample note content', 'Test Header', con.Id, 'High');
        Test.stopTest();

        List<ContentVersion> notes = [SELECT Id FROM ContentVersion WHERE Title = 'Test Header'];
        System.assert(notes.size() > 0, 'ContentVersion note should be created');

        Case updatedCase = [SELECT Id, Last_Note_By_Vendor__c FROM Case WHERE Id = :cs.Id];
        System.assert(updatedCase.Last_Note_By_Vendor__c != null, 'Case note should be updated');
    }

    @isTest
    static void testDeleteRecord() {
        ContentVersion testVersion = new ContentVersion(
            Title = 'To Be Deleted',
            PathOnClient = 'DeleteMe.txt',
            VersionData = Blob.valueOf('Delete this content')
        );
        insert testVersion;
		testVersion = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id =: testVersion.Id];
        Test.startTest();
        FileManager.deleteRecord(testVersion.ContentDocumentId);
        Test.stopTest();

        ContentVersion[] deleted = [SELECT Id FROM ContentVersion WHERE Id = :testVersion.Id];
        System.assertEquals(true, deleted.isEmpty(), 'Record should be soft-deleted');
    }

}