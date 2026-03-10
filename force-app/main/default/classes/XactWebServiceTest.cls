@isTest
public class XactWebServiceTest {
    
    @isTest
    public static void m1()
    {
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
        a4.name = 'Olympus Insurance Company';
        insert a4;
        addUtilityClass.addAccountTest();
        contact con = new contact();
        con.lastname = 'dev';
        con.AccountId = a.id;
        insert con;
        Case cs = new Case();
        cs.Subject = '12345';
        cs.Symbility_Assignment_Id__c = '-2147483647';
        cs.Claim_Number__c = 'qwe23456';
        cs.red_flag_automation_check__c = true;
        cs.mfn__c = 'b0a17bdf-4b0c-44a7-b102-0da638eea1c0-2147483647';
        insert cs;
        cs.Cancel_Xact_Case__c = true;
        update cs;
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Invoice';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('note');
        objCntNote.FirstPublishLocationId = cs.Id;  
        insert objCntNote;
        
        
        String body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO assignmentType = "0" carrierId = "2210000" createdByEdi = "1" emergency = "0" profileCode = "5L" recipientsXM8UserId = "" recipientsXNAddress = "SAFEHAVEN.HOME.WEB" senderId = "2220000" sendersXNAddress = "PREFERRED_REPAIR.HOME.WEB" transactionId = "04L0PMY" originalTransactionId = "004NXTK" transactionType = "EST,ASG" > <CONTROL_POINTS/> </XACTNET_INFO> <ADM dateOfLoss = "2012-03-01" dateReceived = "2013-03-25" > <COVERAGE_LOSS catastrophe = "805" claimNumber = "1234567890" dateInitCov = "2012-01-01" isCommercial = "1" policyEnd = "2015-01-01" policyNumber = "PN1234567890" policyStart = "2012-01-01" > <COVERAGES> <COVERAGE applyTo = "1" coIns = "0" covName = "Dwelling" covType = "0" deductible = "500" id = "COV1" policyLimit = "1000000" reserveAmt = "1000" > <ADD_SUBLIMITS/> </COVERAGE> <COVERAGE applyTo = "2" coIns = "0" covName = "Structural" covType = "1" deductible = "500" id = "COV2" policyLimit = "1000000" reserveAmt = "1000" > <ADD_SUBLIMITS/> </COVERAGE> <COVERAGE applyTo = "1" coIns = "0" covName = "Contents" covType = "2" deductible = "500" id = "COV3" policyLimit = "100000" reserveAmt = "1000" > <ADD_SUBLIMITS/> </COVERAGE> </COVERAGES> <DEDUCT_CHOICES/> <FORMS> <FORM editionDate = "01-1997" name = "BP0009" /> <FORM editionDate = "01-1998" name = "BP0008" /> </FORMS> <TOL code = "WATER" desc = "Water" > <COL desc = "Broken Pipe" otherCause = "High Water Pressure" /> </TOL> </COVERAGE_LOSS> </ADM> <CLAIM_INFO> <ADMIN_INFO> <INSURANCE_CLIENT> <CONTACTMETHODS/> </INSURANCE_CLIENT> </ADMIN_INFO> <ASSIGNMENT_REFERRAL> <BILLING_ARRANGEMENT/> <RETURN_PRODUCT_PREFERENCE/> </ASSIGNMENT_REFERRAL> <LOSS_INFO/> </CLAIM_INFO> <CONTACTS> <CONTACT name = "Vanessa Cross" type = "Client" > <ADDRESSES> <ADDRESS city = "Provo" country = "US" postal = "84604" state = "UT" street = "189 S 300 E" type = "Home" /> <ADDRESS city = "Provo" country = "US" postal = "84601" state = "UT" street = "665 S 300 E" type = "Property" /> </ADDRESSES> <CONTACTMETHODS> <EMAIL address = "Jason@yahoo.com" /> <PHONE extension = "123" number = "801-226-2252" type = "Home" /> <PHONE extension = "145" number = "801-226-2253" type = "Business" /> <PHONE extension = "154" number = "801-226-2255" type = "Other" /> <PHONE number = "801-226-2254" type = "Cell" /> </CONTACTMETHODS> <MORTGAGES> <MORTGAGE loanNum = "123456" mortgagee = "DA BANK" /> </MORTGAGES> </CONTACT> </CONTACTS> <PROJECT_INFO> <NOTES>Instructions: Tree removal services needed,  Examiner Name: Charlina Vega,  Examiner Phone: 813-880-7000,  Examiner Email: CVega@aiiflorida.com,  Description of Loss: Windstorm-N.I Susan states tree was hit by lightning during a storm. it fell broke porch fence and fell into neighbors yard.</NOTES> </PROJECT_INFO> </XACTDOC>';
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/XactWebService'; 
        req.httpMethod = 'Post';
        req.addHeader('Content', '1'); 
        req.addHeader('Username', label.XactApiUserName); 
        req.addHeader('Password', label.XactApiPassword); 
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        RestContext.response = res; 
        Test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        XactWebService.updateJobTypeInXact(String.valueof(cs.Id) , '234567', '@tweuywdu');
        XactWebService.doPost();
        body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO transactionId = "04L0PMY" recipientsXNAddress = "MILLER.CARPENTRY" recipientsXM8UserId = "TMILLER" origTransactionId = "04FRLL0"  rotationTrade="Delivered" > <CONTROL_POINTS> <CONTROL_POINT stamp = "2021-04-14T14:57:32" type = "Client Rejected" /> </CONTROL_POINTS> </XACTNET_INFO> <CONTACTS> <CONTACT type = "ClaimRep" name = "Ted Miller" > <CONTACTMETHODS> <PHONE type = "SMS" number = "801-555-7003" extension = "1234" /> <EMAIL address = "tmiller@email.com" /> </CONTACTMETHODS> <ADDRESSES> <ADDRESS type = "Office" street = "1100 West Traverse Pkwy" street2 = "" city = "Lehi" state = "UT" postal = "84043" country = "US" /> </ADDRESSES> <COMPANY name = "Ted Miller Caprentry Repair" /> </CONTACT> </CONTACTS> <ADM> <TYPESOFLOSS> <TYPEOFLOSS claimNumber = "GSD-3252021" /> </TYPESOFLOSS> </ADM> </XACTDOC>';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        XactWebService.doPost();
        req.requestURI = '/services/apexrest/AssignmentStatus'; 
        RestContext.request = req;
        XactStatusUpdate.doPost();
        body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO transactionId = "04L0PMY" recipientsXNAddress = "MILLER.CARPENTRY" recipientsXM8UserId = "TMILLER" origTransactionId = "04FRLL0"  rotationTrade="Delivered" > <CONTROL_POINTS> <CONTROL_POINT stamp = "2021-04-14T14:57:32" type = "Job Started" /> </CONTROL_POINTS> </XACTNET_INFO> <CONTACTS> <CONTACT type = "ClaimRep" name = "Ted Miller" > <CONTACTMETHODS> <PHONE type = "SMS" number = "801-555-7003" extension = "1234" /> <EMAIL address = "tmiller@email.com" /> </CONTACTMETHODS> <ADDRESSES> <ADDRESS type = "Office" street = "1100 West Traverse Pkwy" street2 = "" city = "Lehi" state = "UT" postal = "84043" country = "US" /> </ADDRESSES> <COMPANY name = "Ted Miller Caprentry Repair" /> </CONTACT> </CONTACTS> <ADM> <TYPESOFLOSS> <TYPEOFLOSS claimNumber = "GSD-3252021" /> </TYPESOFLOSS> </ADM> </XACTDOC>';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        XactWebService.doPost();
        req.requestURI = '/services/apexrest/AssignmentStatus'; 
        RestContext.request = req;
        XactStatusUpdate.doPost();
        body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO transactionId = "04L0PMY" recipientsXNAddress = "MILLER.CARPENTRY" recipientsXM8UserId = "TMILLER" origTransactionId = "04FRLL0"  rotationTrade="Delivered" > <CONTROL_POINTS> <CONTROL_POINT stamp = "2021-04-14T14:57:32" type = "Drying Completed" /> </CONTROL_POINTS> </XACTNET_INFO> <CONTACTS> <CONTACT type = "ClaimRep" name = "Ted Miller" > <CONTACTMETHODS> <PHONE type = "SMS" number = "801-555-7003" extension = "1234" /> <EMAIL address = "tmiller@email.com" /> </CONTACTMETHODS> <ADDRESSES> <ADDRESS type = "Office" street = "1100 West Traverse Pkwy" street2 = "" city = "Lehi" state = "UT" postal = "84043" country = "US" /> </ADDRESSES> <COMPANY name = "Ted Miller Caprentry Repair" /> </CONTACT> </CONTACTS> <ADM> <TYPESOFLOSS> <TYPEOFLOSS claimNumber = "GSD-3252021" /> </TYPESOFLOSS> </ADM> </XACTDOC>';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        XactWebService.doPost();
        req.requestURI = '/services/apexrest/AssignmentStatus'; 
        RestContext.request = req;
        XactStatusUpdate.doPost();
        body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO transactionId = "04L0PMY" recipientsXNAddress = "MILLER.CARPENTRY" recipientsXM8UserId = "TMILLER" origTransactionId = "04FRLL0"  rotationTrade="Delivered" > <CONTROL_POINTS> <CONTROL_POINT stamp = "2021-04-14T14:57:32" type = "Drying Started" /> </CONTROL_POINTS> </XACTNET_INFO> <CONTACTS> <CONTACT type = "ClaimRep" name = "Ted Miller" > <CONTACTMETHODS> <PHONE type = "SMS" number = "801-555-7003" extension = "1234" /> <EMAIL address = "tmiller@email.com" /> </CONTACTMETHODS> <ADDRESSES> <ADDRESS type = "Office" street = "1100 West Traverse Pkwy" street2 = "" city = "Lehi" state = "UT" postal = "84043" country = "US" /> </ADDRESSES> <COMPANY name = "Ted Miller Caprentry Repair" /> </CONTACT> </CONTACTS> <ADM> <TYPESOFLOSS> <TYPEOFLOSS claimNumber = "GSD-3252021" /> </TYPESOFLOSS> </ADM> </XACTDOC>';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        XactWebService.doPost();
        req.requestURI = '/services/apexrest/AssignmentStatus'; 
        RestContext.request = req;
        XactStatusUpdate.doPost();
        body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO transactionId = "04L0PMY" recipientsXNAddress = "MILLER.CARPENTRY" recipientsXM8UserId = "TMILLER" origTransactionId = "04FRLL0"  rotationTrade="Delivered" > <CONTROL_POINTS> <CONTROL_POINT stamp = "2021-04-14T14:57:32" type = "Not Sold" /> </CONTROL_POINTS> </XACTNET_INFO> <CONTACTS> <CONTACT type = "ClaimRep" name = "Ted Miller" > <CONTACTMETHODS> <PHONE type = "SMS" number = "801-555-7003" extension = "1234" /> <EMAIL address = "tmiller@email.com" /> </CONTACTMETHODS> <ADDRESSES> <ADDRESS type = "Office" street = "1100 West Traverse Pkwy" street2 = "" city = "Lehi" state = "UT" postal = "84043" country = "US" /> </ADDRESSES> <COMPANY name = "Ted Miller Caprentry Repair" /> </CONTACT> </CONTACTS> <ADM> <TYPESOFLOSS> <TYPEOFLOSS claimNumber = "GSD-3252021" /> </TYPESOFLOSS> </ADM> </XACTDOC>';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        XactWebService.doPost();
        req.requestURI = '/services/apexrest/AssignmentStatus'; 
        RestContext.request = req;
        XactStatusUpdate.doPost();
        body = '<?xml version=\'1.0\' encoding=\'UTF-8\' ?> <XACTDOC> <XACTNET_INFO transactionId = "04L0PMY" recipientsXNAddress = "MILLER.CARPENTRY" recipientsXM8UserId = "TMILLER" origTransactionId = "04FRLL0"  rotationTrade="Delivered" > <CONTROL_POINTS> <CONTROL_POINT stamp = "2021-04-14T14:57:32" type = "Job Completed" /> </CONTROL_POINTS> </XACTNET_INFO> <CONTACTS> <CONTACT type = "ClaimRep" name = "Ted Miller" > <CONTACTMETHODS> <PHONE type = "SMS" number = "801-555-7003" extension = "1234" /> <EMAIL address = "tmiller@email.com" /> </CONTACTMETHODS> <ADDRESSES> <ADDRESS type = "Office" street = "1100 West Traverse Pkwy" street2 = "" city = "Lehi" state = "UT" postal = "84043" country = "US" /> </ADDRESSES> <COMPANY name = "Ted Miller Caprentry Repair" /> </CONTACT> </CONTACTS> <ADM> <TYPESOFLOSS> <TYPEOFLOSS claimNumber = "GSD-3252021" /> </TYPESOFLOSS> </ADM> </XACTDOC>';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        XactWebService.doPost();
        req.requestURI = '/services/apexrest/AssignmentStatus'; 
        RestContext.request = req;
        XactStatusUpdate.doPost();
        XactWebService.updateServiceProviderInXact(String.valueof(cs.Id) , '234567', '@tweuywdu');
        XactWebService.updateServiceProviderInXact(String.valueof(cs.Id) , '234567', '');
        XactWebService.createNoteInXact(String.valueof(cs.Id) , '234567', '@tweuywdu');
        XactWebService.cancelClaimInXact(String.valueof(cs.Id) , '234567');
        XactWebService.sendFileToXact(String.valueof(cs.Id), objCntNote.Id);
        Test.stopTest();  
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            String body = '<?xml version="1.0" encoding="UTF-8" ?> <ASSIGNMENT_CONFIRMATION transactionId = "0080X58" claimNumber = "TEST 12345" federalTIN = "" thirdPartyId = "" recipientsId = "" recipientsXNAddress = "WPALMER.GEOMNI" recipientsXM8UserId = "" recipientsCompanyName = "" recipientsUsersName = "wpalmer" carrierId = "3250106" priceList = "FLMI8X_SEP21" cancellation = "0" errorCode = "" errorDescription = "" />';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(201);
            return res;
        }
    }
}