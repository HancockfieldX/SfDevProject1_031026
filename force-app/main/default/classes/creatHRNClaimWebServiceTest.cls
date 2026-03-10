@isTest
public class creatHRNClaimWebServiceTest {
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String body = '{  "claimtype": "Managed Repair Network", "mfnid":"MFN123", "claimnumber": "CLM123456",  "policynumber": "POL987654",  "insurancecarrier": "Swyfft",  "servicesrequested": "Explosions",  "causeofloss": "Fire",  "dateofloss": "2025-06-15",  "descriptionofdamageareasimpacted": "Kitchen, Living Room",  "emergencyresponseneeded": true,  "deductibleamount": 1000.00,  "isthisaCATclaim": false,  "adjustername": "John Doe",  "adjusterphonenumber": "+1-555-123-4567",  "adjusteremailaddress": "johndoe@adjusters.com", "isthereapublicadjusterinvolvedinthisclaim": "No",  "policyholdername": "Jane Smith",  "policyholderemail": "jane.smith@email.com",  "policyholderprimaryphone": "+1-555-987-6543",  "policyholdersecondaryphone": "+1-555-000-1111",  "policyholdercity": "Springfield",  "policyholderzip": "12345",  "policyholderstate": "IL",  "policyholderstreet": "123 Elm Street"}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(201);
            return res;
        }
    }
    @isTest
    public static void testmethod1(){
        Account acc = New Account();
        acc.Name = 'TestAccount';
        acc.Exemplar_Account_Id__c = '2389642';
        Insert acc;
        String body = '{  "claimtype": "Managed Repair Network", "mfnid":"MFN123", "claimnumber": "CLM123456",  "policynumber": "POL987654",  "insurancecarrier": "Swyfft",  "servicesrequested": "Explosions",  "causeofloss": "Fire",  "dateofloss": "2025-06-15",  "descriptionofdamageareasimpacted": "Kitchen, Living Room",  "emergencyresponseneeded": true,  "deductibleamount": 1000.00,  "isthisaCATclaim": false,  "adjustername": "John Doe",  "adjusterphonenumber": "+1-555-123-4567",  "adjusteremailaddress": "johndoe@adjusters.com", "isthereapublicadjusterinvolvedinthisclaim": "No",  "policyholdername": "Jane Smith",  "policyholderemail": "jane.smith@email.com",  "policyholderprimaryphone": "+1-555-987-6543",  "policyholdersecondaryphone": "+1-555-000-1111",  "policyholdercity": "Springfield",  "policyholderzip": "12345",  "policyholderstate": "IL",  "policyholderstreet": "123 Elm Street"'
            +',"account":"2389642","claimjobtype":"298","projectnumber":"98786","addresscomments":"Test Case","billingpointcontactemail":"abc@gmail.com","billingpointcontactname":"Test ABC","billingpointcontactphonenumber":"869875667"}';
        Test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/creatHRNClaimWebService'; 
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        RestContext.response = res; 
        creatHRNClaimWebService.doPost();
        Test.stopTest();
    }
    @isTest
    public static void testmethod2(){
        String body = '{  "claimtype": "Managed Repair Network", "mfnid":"", "claimnumber": "",  "policynumber": "POL987654",  "insurancecarrier": "Swyfft",  "servicesrequested": "Explosions",  "causeofloss": "Fire",  "dateofloss": "2025-06-15",  "descriptionofdamageareasimpacted": "Kitchen, Living Room",  "emergencyresponseneeded": true,  "deductibleamount": 1000.00,  "isthisaCATclaim": false,  "adjustername": "John Doe",  "adjusterphonenumber": "+1-555-123-4567",  "adjusteremailaddress": "johndoe@adjusters.com", "isthereapublicadjusterinvolvedinthisclaim": "No",  "policyholdername": "",  "policyholderemail": "",  "policyholderprimaryphone": "",  "policyholdersecondaryphone": "+1-555-000-1111",  "policyholdercity": "",  "policyholderzip": "",  "policyholderstate": "",  "policyholderstreet":""}';
        Test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/creatHRNClaimWebService'; 
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        RestContext.response = res; 
        creatHRNClaimWebService.doPost();
        Test.stopTest();
    }
    @isTest
    public static void testmethod3(){
        Account acc = New Account();
        acc.Name = 'TestAccount';
        acc.Exemplar_Account_Id__c = '2389642';
        Insert acc;
        String body = '{  "claimtype": "Engineering", "mfnid":"MFN123", "claimnumber": "CLM123456",  "policynumber": "POL987654",  "insurancecarrier": "Swyfft",  "servicesrequested": "Explosions",  "causeofloss": "Fire",  "dateofloss": "2025-06-15",  "descriptionofdamageareasimpacted": "Kitchen, Living Room",  "emergencyresponseneeded": true,  "deductibleamount": 1000.00,  "isthisaCATclaim": false,  "adjustername": "John Doe",  "adjusterphonenumber": "+1-555-123-4567",  "adjusteremailaddress": "johndoe@adjusters.com", "isthereapublicadjusterinvolvedinthisclaim": "No",  "policyholdername": "Jane Smith",  "policyholderemail": "jane.smith@email.com",  "policyholderprimaryphone": "+1-555-987-6543",  "policyholdersecondaryphone": "+1-555-000-1111",  "policyholdercity": "Springfield",  "policyholderzip": "12345",  "policyholderstate": "IL",  "policyholderstreet": "123 Elm Street"'
            +',"account":"2389642","claimjobtype":"Tree Removal","projectnumber":"98786","addresscomments":"Test Case","billingpointcontactemail":"abc@gmail.com","billingpointcontactname":"Test ABC","billingpointcontactphonenumber":"869875667","exemplarprojectId":"1234"}';
        Test.startTest();
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/creatHRNClaimWebService'; 
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        RestContext.response = res; 
        creatHRNClaimWebService.doPost();
        Test.stopTest();
    }
}