@isTest  
public class Test_XfilesProcessAttachmentsAndFiles {
    //Test setup data for the class
    @testSetup static void setup(){
      //Account record Insert
        Account acc = new Account(Name='Test1');
        insert acc; 
        //Insert csp
       XFILES__Cloud_Storage_Provider__c  csp=
            new XFILES__Cloud_Storage_Provider__c(
                Name ='Corporate OneDrive',
                XFILES__Provider_Type__c = 'OneDrive',
                XFILES__Service_Endpoint_URL__c='www.ceptes.com',
                XFILES__Username__c = XFILES.XfileCryptoController.encrypt('14ek9BvXa/85njmuPpLCGFz6clJKDUrEzc'),
                XFILES__Password__c = XFILES.XfileCryptoController.encrypt('14ek9BvXa/85njmuPpLCGFz6clJKDUrEzc'),
                XFILES__GDrive_Root_Folder_Id__c='abcdefgh',
                XFILES__Root_Folder_Name__c='XfilesProRoot1',
                XFILES__API_Auth_Token__c ='EwAQA61DBAAUcSSzoTJJsy+XrnTbXX3RwBiXyG8c7Z3dxrEcAg==~MCYm!lT!0rDzqoOl33IJSqlOLvm3YW6nh5ATs4R6dQGKO4a',
                XFILES__One_Drive_Api_Token__c='EwAQA61DBAAUcSSzoTJJsy+XrnTbXX3RwBiXyG8c7Z3dxrEcAg==~MCYm!lT!0rDzqoOl33IJSqlOLvm3YW6nh5ATs4R6dQGKO4a',
                XFILES__Prefix__c='ceptes',
                XFILES__Is_Default_Provider__c=true,
                XFILES__IsActive__c=true); 
       insert csp;
        
        //Insert Xfile_Manage_Folder_Hierarchy 
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh=
            new  XFILES__Xfile_Manage_Folder_Hierarchy__c(Name='Account', XFILES__Folder_Id__c = '0B97U1jPVjrw0djJ4R1BPOVVLd2s', XFILES__Provider_Id__c = csp.Id, XFILES__Provider_Name__c = csp.Name, XFILES__Provider_Type__c = 'OneDrive', XFILES__Is_Active__c = true);
       insert xmfh;
        
		String str = 'Oracle Sales Cloud provides instant access to key metrics and reports to help managers forecast more accurately and hit sales targets with no surprises.'+ 
            'Comprehensive analytics help companies visualize, track, and act on trends—even on the go.Oracle Sales Cloud offers social collaboration tools at every touchpoint—including web,'+
            'mobile, and Microsoft Outlook—to focus sales efforts and streamline team collaboration, even with your customers and partners';
       
        //Insert Attachment
        Attachment att = new Attachment(Name='test', ParentId = acc.Id,ContentType='application/pdf', Body = Blob.valueOf(str));
        insert att;
        
        //Insert Content Version
        ContentVersion cv = new ContentVersion(Title='asdfg',versionData=Blob.valueOf(str), PathOnClient = 'asdfg.txt');
        insert cv;
        ContentDocument cd = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :cv.Id];
        
        ContentDocumentLink cdLink = new ContentDocumentLink(LinkedEntityId = acc.Id, ContentDocumentId = cd.Id,ShareType='I',Visibility = 'AllUsers');
        insert cdLink; 
    }
    static testMethod void testMethodToCheckAttachmentprocess(){
       XFPExportToOneDrive.ManageFolderValues values=new XFPExportToOneDrive.ManageFolderValues();
       Test.startTest();
        String jobName = 'TestProcessAttachmentstoOD';
        XfilesAttachmentsScheduler XFPsch = new XfilesAttachmentsScheduler('Account',jobName);
        system.schedule(jobName, '0 0 * * * ?', XFPsch);
        Test.stopTest();
    }
    static testMethod void testMethodToCheckSchedulerwithoutanyattachments(){
        XFPExportToOneDrive.ManageFolderValues values=new XFPExportToOneDrive.ManageFolderValues();
        Test.startTest();
        String jobName = 'TestProcessAttachmentstoOD';
        XfilesAttachmentsScheduler XFPsch = new XfilesAttachmentsScheduler('Contact',jobName);
        system.schedule(jobName, '0 0 * * * ?', XFPsch);
        Test.stopTest();
    }
      static testMethod void testMethodToCheckFilesprocess(){
       Test.startTest();
        String jobName = 'TestProcessFilestoOD';
        XfilesFilesScheduler XFPsch = new XfilesFilesScheduler('Account',jobName);
        system.schedule(jobName, '0 0 * * * ?', XFPsch);
        Test.stopTest();
    }
    static testMethod void testMethodToCheckFilesprocesswithoutFiles(){
       Test.startTest();
        String jobName = 'TestProcessFilestoOD';
        XfilesFilesScheduler XFPsch = new XfilesFilesScheduler('Contact',jobName);
        system.schedule(jobName, '0 0 * * * ?', XFPsch);
        Test.stopTest();
    }
    static testMethod void testMethodToXFPExportToOneDrive(){
        Account acc=[Select Id,Name from Account where Name =: 'Test1']; 
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh=[Select Id,Name,XFILES__Folder_Id__c from XFILES__Xfile_Manage_Folder_Hierarchy__c where Name =:'Account'];
        String accessToken='EwAQA61DBAAUcSSzoTJJsy+XrnTbXX3RwBiXyG8c7Z3dxrEcAg==~MCYm!lT!0rDzqoOl33IJSqlOLvm3YW6nh5ATs4R6dQGKO4a';
        String reqBody='';
        Test.startTest();
        XFPExportToOneDrive.ManageFolderValues values=new XFPExportToOneDrive.ManageFolderValues();
        values=XFPExportToOneDrive.getCustomSetting('Account');
        XFPExportToOneDrive.getCustomSetting('Account');
      //  XFPExportToOneDrive.getFileName('application/pdf','Text');
        XFPExportToOneDrive.getNameField('Account');
        Test.stopTest();
        
    }
      static testMethod void testMethodToXFPExportToOneDrivewithoutcontenttype(){
       Attachment att=[Select Id,ParentId,ContentType From Attachment where Name='test'];
        att.ContentType='';
        att.Name='image.test';
        update att;
          
       Test.startTest();
        String jobName = 'TestProcessAttachmentstoOD1';
        XfilesAttachmentsScheduler XFPsch = new XfilesAttachmentsScheduler('Account',jobName);
        system.schedule(jobName, '0 0 * * * ?', XFPsch);
        Test.stopTest();
        
    }
}