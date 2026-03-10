@isTest
private class TestContentUpdateCase {
    static testMethod void testAttachments(){
    	Case cse = new Case();
        cse.Claim_Number__c = 'PO 222';
        insert cse;
 
      ContentVersion con = new ContentVersion();
      con.Title = 'Invoice';
      con.ContentLocation = 's';
      con.PathOnClient = 'invoice.jpg';
      con.Ismajorversion = True;
      con.VersionData = Blob.valueOf('Test Content');
      insert con;
      
      ContentDocumentLink cd2 = new ContentDocumentLink();
      ContentVersion rel = [Select ID, ContentDocumentId From ContentVersion Where ID = :con.Id];
      System.debug(rel);
      cd2.ContentDocumentId = rel.ContentDocumentId;
      cd2.LinkedEntityId = cse.Id;
      cd2.ShareType = 'I';
      insert cd2;
      rel.Title = 'Invoice, Invoice';
      update rel;
      Case CC = [Select ID, InvoiceContentID__c From Case Where ID = :cse.id];
      system.debug(cc.InvoiceContentID__c);
      System.assertEquals(cc.InvoiceContentID__c, cd2.ContentDocumentId);
    }
       //Test Engineer Report
    static testMethod void testAttachments2(){   
      Account acc = new Account();
      acc.name    = 'Google Enterprise';
      insert acc;
      Contact contac = new Contact();
      contac.Email = 'fake@hotmail.com.fake';
      contac.AccountId = acc.id;
      contac.LastName = 'smith';
      insert contac;
      Case cse2 = new Case();
      cse2.accountid = acc.Id;
      cse2.ContactId = contac.Id;
      cse2.Claim_Number__c = 'PO 22245667';
      insert cse2;
    
      ContentVersion con2 = new ContentVersion();
      con2.Title = 'Engineer Report';
      con2.ContentLocation = 's';
      con2.PathOnClient = 'Engineer Report.jpg';
      con2.Ismajorversion = True;
      con2.VersionData = Blob.valueOf('Test Content2');
      insert con2;
      
      ContentDocumentLink cd3 = new ContentDocumentLink();
      ContentVersion rel2 = [Select ID, ContentDocumentId From ContentVersion Where ID = :con2.Id];
      cd3.ContentDocumentId = rel2.ContentDocumentId;
      cd3.LinkedEntityId = cse2.Id;
      cd3.ShareType = 'I';
      insert cd3;
      rel2.Title = 'Engineer Report, Engineer Report';
      update rel2;
      Case CC2 = [Select ID, AccountID, ContactID, EngineeringReportContentID__c From Case Where ID = :cse2.id];
      system.debug(cc2.EngineeringReportContentID__c);
      System.assertEquals(cc2.EngineeringReportContentID__c, cd3.ContentDocumentId);
    }
}