@isTest
global class MockQbPayment implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
            '"QueryResponse": {'+
            '"Payment": [{'+
            '"Id": "12345",'+
            '"TxnDate": "2020-10-06",'+
            '"Line": [{'+
            '"Amount": "123",'+
            '"LinkedTxn": [{'+
                '"TxnId": "234",'+
                '"TxnType": "Invoice"'+
                         '}]'+
                '}]'+
            '}]}}');
        res.setStatusCode(200);
        return res;
    }
}