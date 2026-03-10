@isTest
public class CDSFileControllerTest {
    
    @isTest
    public static void m1()
    {
        addUtilityClass.addAccountTest();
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
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Case_Origins__c = 'CDS API';
        cs.Account_File_Listener__c = 'test@gmail.com';
        cs.Symbility_Assignment_Id__c = '-2147483647';
        cs.Claim__c = 'qwe23456';
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        cs.Vendor_Assignment_File_Issue_Refresh__c=true;
        cs.RecordTypeId = mrnRecordTypeId;
        insert cs;
        
        
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
         Case cs1 = new Case();
        cs1.Subject = '12345';
        cs1.Case_Origins__c = 'CDS API';
        cs1.Account_File_Listener__c = 'test@gmail.com';
        cs1.Symbility_Assignment_Id__c = '-2147483647';
        cs1.Claim_number__c = 'qwe23456';
        cs1.mfn__c = 'b0a17bdf-4b0c-44a7-b103-0da638eea1c0-2147483647';
        cs1.Vendor_Assignment_File_Issue_Refresh__c=true;
        cs.RecordTypeId = engRecordTypeId;
        insert cs1;
        
        
        ContentVersion cont = new ContentVersion();
        cont.Title = 'Invoice';
        cont.ContentLocation = 's';
        cont.PathOnClient = 'invoice.jpg';
        cont.Ismajorversion = True;
        cont.VersionData = Blob.valueOf('Test Content');
        cont.FirstPublishLocationId = cs.Id;
        insert cont;
        list<String> contentIds = new list<String>{cont.id};
         Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        CDSFileController.getAccountName(cs.Id);
        CDSFileController.getFiles(cs.Id);
        CDSFileController.LogUserIn();
        CDSFileController.sendEmail(cs.Id, contentIds);
        CDSFileController.updateFileIds(cs.Id,cs.Id );
        //CDSFileController.fetchCDSFiles(cs.Id);
        list<Case> cases = [SELECT Id, CaseNumber, Managed_Repair_Network__c FROM Case WHERE id=:cs.Id];
        if(cases.size()>0)
        {
            CDSFileController.getAccountName(cases[0].Managed_Repair_Network__c);
            CDSFileController.getFiles(cases[0].Managed_Repair_Network__c); 
            CDSFileController.sendEmail(cases[0].Managed_Repair_Network__c, contentIds);
            CDSFileController.updateFileIds(cases[0].Managed_Repair_Network__c,cases[0].Managed_Repair_Network__c );
        }
        
        list<Engineering__c> enggs =[SELECT Id,Name FROM Engineering__c WHERE case__c=:cs1.Id];
        if(enggs.size()>0)
        {
            CDSFileController.getAccountName(enggs[0].Id);
            CDSFileController.getFiles(enggs[0].Id); 
            CDSFileController.sendEmail(enggs[0].Id, contentIds);
            CDSFileController.updateFileIds(enggs[0].Id,enggs[0].Id );
        }
    }
    
    
    
    @isTest
    public static void m2()
    {
        addUtilityClass.addAccountTest();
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
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Case_Origins__c = 'CDS API';
        cs.Account_File_Listener__c = 'test@gmail.com';
        cs.Symbility_Assignment_Id__c = '-2147483647';
        cs.Claim__c = 'qwe23456';
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        cs.Vendor_Assignment_File_Issue_Refresh__c=true;
        cs.RecordTypeId = mrnRecordTypeId;
        insert cs;
        ContentVersion cont = new ContentVersion();
        cont.Title = 'Invoice';
        cont.ContentLocation = 's';
        cont.PathOnClient = 'invoice.jpg';
        cont.Ismajorversion = True;
        cont.VersionData = Blob.valueOf('Test Content');
        cont.FirstPublishLocationId = cs.Id;
        insert cont;
        list<String> contentIds = new list<String>{cont.id};
         Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        CDSFileController.fetchCDSFiles(cs.Id);
        
    }
    
    
    
    
      public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            Service_Provider_Questionnaire__c serviceProviders = [SELECT Id, Name FROM Service_Provider_Questionnaire__c LIMIT 1 ];
             String json='{'+
		'   "Account_Type": "",'+
		'   "ApprovedApplication": "ClaimsDistributionSystem",'+
		'   "CellNumber": null,'+
		'   "DateAdded": "2021-06-22T10:11:49.0377458",'+
		'   "DateModified": "2021-06-22T10:11:49.0377458",'+
		'   "Deleted": "",'+
		'   "EmailAddress": "mbayaa@devclarify.com",'+
		'   "FaxNumber": "",'+
		'   "FirstName": "mohamad",'+
		'   "HashedPassword": "",'+
		'   "IsServiceAccount": "",'+
		'   "LastName": "Bayaa",'+
		'   "LoginName": "mbayaa",'+
		'   "MiddleName": null,'+
		'   "Nonce": "",'+
		'   "Password": null,'+
		'   "PasswordSalt": null,'+
		'   "PhoneNumber": "",'+
		'   "PmaAccountActive": "true",'+
		'   "SessionToken": "xt+6vbcgRXmWP2BGgmBpvdXFcsrQLdcErkfTe9LL+e34tBrWI/4fzDK2s48ybKEuCTIkVPqJFzvzOrJQXCNPjw==",'+
		'   "Title": "API access user",'+
		'   "UserId": "40530",'+
		'   "WorkNumber": "8772750085",'+
		'   "WorkNumberExt": null'+
		'}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(json);
            res.setStatusCode(200);
            return res;
        }
    }
    
}