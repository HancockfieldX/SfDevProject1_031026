@isTest
global class MockQbBill implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
            '"QueryResponse":{'+
            '"Bill": [{'+
            '"Id": "500",' +
            '"TotalAmt":150,'+
            '"Balance": 50,'+
            '"LinkedTxn": [{'+
            '"TxnId": "999",'+
            '"TxnType": "BillPaymentCheck"'+
            '}]}],'+
            '"VendorRef": {'+
            '"name": "Bobs Burger Joint"'+
            + '}' +
        '}}}');
        res.setStatusCode(200);
        return res;
    }
}