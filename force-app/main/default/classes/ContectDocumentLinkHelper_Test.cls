/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 09-15-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@isTest
public class ContectDocumentLinkHelper_Test {
    
    
   @TestSetup
    static void makeData(){
        
        Account a = new Account(Name = 'Test Account');
        insert a;
        
        Contact con = new Contact(LastName = 'Test Contact', FirstName='test');
        insert con;
        
        Engineering_Firms__c engfirm = new Engineering_Firms__c();
        engfirm.name = 'engfirm';
        engfirm.Engineering_Specialty_Fee__c = 10;
        insert engfirm;
        
        Service_Provider_Questionnaire__c serviceProvider = new Service_Provider_Questionnaire__c(
            Name = 'Test Provider',
        Status__c = 'Active',
        Non_Qualified__c = 'Openly',
        Contractor_Water_Mitigation__c = 'Yes',
        Expert_Services_Cleaning_Structural_Fire__c = 'Yes',
        Contractor_Contractor_Referral__c = 'Yes',
        Tarping__c = 'Yes',
        Board_up__c = 'Yes',
        Enable_ION__c = true,
        Tree_Removal__c = 'Yes',
        Website__c = 'http://example.com',
        Company_Name__c = 'Test Company',
        First_Name__c = 'John',
        Last_Name__c = 'Doe',
        Email__c = 'test@test.com',
        Phone_Number__c = '7705556666',
        Fax_Number__c = '7705551212',
        Address__c = '200 North Jefferson St',
        Address_Line_2__c = 'Suite 200',
        City__c = 'Trenton',
        State_Province_Region__c = 'NJ',
        Postal_Zip_Code__c = '08210',
        Country__c = 'USA',
        Symbility_ID__c = '12345',
        Xactnet_Address__c = 'Xactnet123',
        Provider_Type__c = 'Roofing',
        Master_Service_Category__c = 'Water Mitigation',
        Profile_Status__c = 'Active',
        Legal_Company_Name__c = 'Test Legal Company',
        Services_Performed__c = 'Water Mitigation',
        DBA__c = 'Test DBA',
        Secondary_Service_Category__c = 'Roofing',
        Federal_Tax_ID_Number__c = '123456789',
        Assignment_E_mail__c = 'assign@example.com'
            );
        insert serviceProvider;
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Subject_Line__c = 'New Claim';
        mrpRec.Program_Manager__c = 'April Cheek';
        mrpRec.Service_Provider__c = serviceProvider.Id;
        insert mrpRec;
         
        
        Engineering__c eng = new Engineering__c();
        eng.Claim_Number__c = '12erfg';
        eng.Insurance_Carrier__c = 'Coastal Insurance';
        eng.Contact_Name__c = con.Id;
        eng.Program_Manager__c = 'April Cheek';
        eng.Engineering_Contact__c = con.Id;
        eng.Date_and_Time_of_Inspection__c = DateTime.now();
        eng.Account_Name__c = a.id;
        eng.Selected_Engineering_Firm__c = engfirm.id;
        insert eng;
        
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id;
        User u = new User(
            FirstName = 'April',
        LastName = 'Cheek',
        Alias = 'acheek',
        Email = 'apr.cheek@example.com',
        Username = 'testuser' + System.currentTimeMillis() + '@example.com',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        LocaleSidKey = 'en_US',
        TimeZoneSidKey = 'America/Los_Angeles',
        ProfileId = profileId
            );
        insert u;
        
    }
    
    @isTest
    public static void handleBeforeInsertTest() {
        addUtilityClass.addAccountTest();
        
        Managed_Repair_Network__c mrpRec=[SELECT Id FROM Managed_Repair_Network__c LIMIT 1];
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Test Content Note';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('This is Test Content Note');
        insert objCntNote;
        
        System.debug('filetye  :: '+ objCntNote.FileType);
        
        ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :objCntNote.Id];
        
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId = mrpRec.Id;
        contentlink.ContentDocumentId=testcontent.ContentDocumentId;
        contentlink.Visibility = 'AllUsers';
        insert contentlink;
        
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        cdlList.add(contentlink);
        
        ContectDocumentLinkHelper.handleBeforeInsert(cdlList);
        
    }
    
    @isTest
    public static void cover_Test(){
        
        Engineering__c eng = [SELECT Id, Claim_Number__c FROM Engineering__c LIMIT 1];
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Test Content Note';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('This is Test Content Note');
        //objCntNote.Priority__c = 'low';
        insert objCntNote;
        
        System.debug('filetye  :: '+ objCntNote.FileType);
        
        ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :objCntNote.Id];
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        // contentlink.ShareType= 'C';
        contentlink.LinkedEntityId = eng.Id;
        contentlink.ContentDocumentId=testcontent.ContentDocumentId;
        //contentlink.Visibility = 'AllUsers';
        insert contentlink;
        
        
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        Case cs = new Case();
        cs.Claim_Number__c = 'case1221';
        cs.RecordTypeId = engRecordTypeId;
        insert cs;
        
        ContentDocumentLink contentlinkcs =new ContentDocumentLink();
        // contentlink.ShareType= 'C';
        contentlinkcs.LinkedEntityId = cs.Id;
        contentlinkcs.ContentDocumentId=testcontent.ContentDocumentId;
        insert contentlinkcs;
        
        List<ContentDocumentLink> newDocList = new List<ContentDocumentLink>();
        newDocList.add(contentlinkcs);
        ContectDocumentLinkHelper.createMRNEngNotes(newDocList);
        
        
    }
    
    @isTest
    static void fileUploadEmailNotificationTestENG()
    {
        Managed_Repair_Network__c mrn = [SELECT Id, Name, Program_Manager__c, Claim__c, Service_Provider_Name__c  
                                                        FROM Managed_Repair_Network__c LIMIT 1];
        
        
        ContentVersion cv1 = new ContentVersion(
            Title = 'TestFile',
        PathOnClient = 'TestFile.pdf',
        VersionData = Blob.valueOf('Unit Test File Content'),
        isSecured__c=false,
        IsMajorVersion = true
            );
        insert cv1;
        
        ContentVersion cv2 = new ContentVersion(
            Title = 'TestFile2',
        PathOnClient = 'TestFile.snote',
        VersionData = Blob.valueOf('Unit Test File Content'),
        isSecured__c=false,
        IsMajorVersion = true
            );
        insert cv2;
        
        cv1 = [SELECT Id, Title, FileType, isSecured__c,VersionData,ContentDocumentId FROM ContentVersion WHERE Id = :cv1.Id];
        cv2 = [SELECT Id, Title, FileType, isSecured__c,VersionData,ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id];
        
        
        ContentDocumentLink cdl1 = new ContentDocumentLink(
            ContentDocumentId = cv1.ContentDocumentId,
        LinkedEntityId   = mrn.Id,
        ShareType        = 'V',
        Visibility       = 'AllUsers'
            );
        
        ContentDocumentLink cdl2 = new ContentDocumentLink(
            ContentDocumentId = cv2.ContentDocumentId,
        LinkedEntityId   = mrn.Id,
        ShareType        = 'V',
        Visibility       = 'AllUsers'
            );
        
        Test.startTest();
        insert new List<ContentDocumentLink>{cdl1, cdl2};
        Assert.areEqual(1,Limits.getEmailInvocations(),'Email Invocations should be 1');
        Test.stopTest();
        
        
    }
    
    @isTest
    static void fileUploadEmailNotificationTestMRN()
    {
        Engineering__c eng = [SELECT Id, Name, Program_Manager__c, Claim__c, Selected_Engineering_Firm__r.Name  
                                                FROM Engineering__c LIMIT 1];
        ContentVersion cv1 = new ContentVersion(
            Title = 'TestFile',
        PathOnClient = 'TestFile.pdf',
        VersionData = Blob.valueOf('Unit Test File Content'),
        isSecured__c=false,
        IsMajorVersion = true
            );
        insert cv1;
        
        ContentVersion cv2 = new ContentVersion(
            Title = 'TestFile2',
        PathOnClient = 'TestFile.snote',
        VersionData = Blob.valueOf('Unit Test File Content'),
        isSecured__c=false,
        IsMajorVersion = true
            );
        insert cv2;
        
        cv1 = [SELECT Id, Title, FileType, isSecured__c,VersionData,ContentDocumentId FROM ContentVersion WHERE Id = :cv1.Id];
        cv2 = [SELECT Id, Title, FileType, isSecured__c,VersionData,ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id];
        
        
        ContentDocumentLink cdl1 = new ContentDocumentLink(
            ContentDocumentId = cv1.ContentDocumentId,
        LinkedEntityId   = eng.Id,
        ShareType        = 'V',
        Visibility       = 'AllUsers'
            );
        
        ContentDocumentLink cdl2 = new ContentDocumentLink(
            ContentDocumentId = cv2.ContentDocumentId,
        LinkedEntityId   = eng.Id,
        ShareType        = 'V',
        Visibility       = 'AllUsers'
            );
        
        Test.startTest();
        insert new List<ContentDocumentLink>{cdl1, cdl2};
        Assert.areEqual(1,Limits.getEmailInvocations(),'Email Invocations should be 1');
        Test.stopTest();
        
    }
    
}