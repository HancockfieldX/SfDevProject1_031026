@isTest
public class XactFileControllerTest {

   
    
    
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
        cs = [SELECT Id,RecordTypeId,Managed_Repair_Network__c   FROM Case WHERE Id=:cs.Id];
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
        XactFileController.getFiles(cs.Id);
        XactFileController.getAccountName(cs.Id);
        XactFileController.getAccountName(cs.Managed_Repair_Network__c);
        XactFileController.getXact();
        XactFileController.updateFileIds(cs.Id,'yuyyu8huyhuyhuy');
        XactFileController.updateFileIds(cs.Managed_Repair_Network__c,'yuyyu8huyhuyhuy');
        
        list<String> ids = new list<String>();
        ids.add(cont.Id);
        XactFileController.sendFilesToXact(cs.Id, ids);
        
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