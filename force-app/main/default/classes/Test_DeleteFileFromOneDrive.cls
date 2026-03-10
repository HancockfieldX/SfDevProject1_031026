@isTest
public class Test_DeleteFileFromOneDrive {
    
    static testmethod void testDeleteFileFromOneDrive(){
        //Inserting Parent for attachment - Account
        Account acc = new Account();
        acc.Name = 'fvdikjb';
        acc.BillingCountry = 'Canada';
        insert acc;
        
        XFILES__Cloud_Storage_Provider__c csp = new XFILES__Cloud_Storage_Provider__c();     
        csp.XFILES__Provider_Type__c = 'OneDrive';
        csp.Name = 'CEPTES12';
        csp.XFILES__Username__c = XFILES.XfileCryptoController.encrypt('a1509c6b-b3f8-4ba1-9547-036566f42967');	
        csp.XFILES__Password__c = XFILES.XfileCryptoController.encrypt('2A1XpbbPcy.lY2gu0CZw8--h-8Sn3l_6A.');
        csp.XFILES__Service_Endpoint_URL__c = 'www.ceptes.com';
        csp.XFILES__One_Drive_Api_Token__c='ya29.GlwCBOXOvmlRGTY-LG1v_3zSwqQL-BmGeQ85T842GR2VEB7Bw0JQB1UYyxLCB6Y4aTYmw~1/nYxDFH6JyXayC_KRcyL2ihrcMhcQ7mIEBnP9sejDQhw';
        csp.XFILES__Root_Folder_Name__c = 'CEPTES100';
        csp.XFILES__IsActive__c = true;       
        insert csp;
        
        XFILES__External_Content_Detail__c ecd = new XFILES__External_Content_Detail__c();
        ecd.Name = 'OneDrive';
        ecd.XFILES__Content_File_Name__c ='S3File.jpg';
        ecd.XFILES__Content_Remote_Path__c = 'CEPTESTEST';
        ecd.XFILES__Cloud_Storage_Provider_Name__c = csp.Id;
        ecd.XFILES__Client_Details__c = acc.Id;
        ecd.XFILES__Content_Remote_Path__c = 'CEPTES100/Account/Acc1/';
        ecd.XFILES__Content_Local_Path__c = null;
        ecd.XFILES__Content_UID__c = 'jhdvbjdhvbshucb';
        insert ecd;
        
        Test.startTest(); 
        DeleteFileFromOneDrive deleteFromOneDrive = new DeleteFileFromOneDrive(csp.Id);
        Database.executeBatch(deleteFromOneDrive);  
        Test.stopTest();
        
    }
}