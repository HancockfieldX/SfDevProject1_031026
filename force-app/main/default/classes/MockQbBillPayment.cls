@isTest
global class MockQbBillPayment implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
              '"QueryResponse":{'+      
             '"BillPayment": [{'+
                    '"VendorRef": {'+
                    	'"name": "Bobs Burger Joint"'+
                    + '},' +
            '"TxnDate": "2015-07-14",'+
            '"PayType": "Check",'+
            '"PrivateNote": "Acct.1JK90",'+
            '"Id": "236",'+
            '"Line": [{'+
            '"Amount": 123.00,'+
            '"LinkedTxn": [{'+
            '"TxnId": "500",'+
            '"TxnType": "Bill"'+
            '}]'+
            '}]'+
                    '}]}}');
        res.setStatusCode(200);
        return res;
    }
}