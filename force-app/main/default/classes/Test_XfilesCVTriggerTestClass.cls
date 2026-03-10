@isTest 
public class Test_XfilesCVTriggerTestClass  {
    
    @testSetup static void setup(){
        Account acc = new Account(Name='Test Account');
        Insert acc;
        System.assert(acc!=null);
        //Create Document
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('<html><head>--xfiles.my.salesforce.com/apex/XfilesPro Viewer</head></html>');
        cv.IsMajorVersion = true;
        Insert cv;
        
        //Get Content Documents
        Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
        
        //Create ContentDocumentLink 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = acc.Id;
        cdl.ContentDocumentId = conDocId;
        cdl.shareType = 'V';
        Insert cdl;
    }
    
    static testMethod void testUpdateCV() 
    {
       ContentVersion con = [SELECT Description FROM ContentVersion ];
        System.assert(con!=null);
        con.Description ='Exported via XfilesPro :  Original CreatedDate';
        update con;
    }
    
}