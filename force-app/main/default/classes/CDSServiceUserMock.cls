@isTest
global class CDSServiceUserMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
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
        res.setBody(json);
        res.setStatusCode(200);
        return res;
    }
}