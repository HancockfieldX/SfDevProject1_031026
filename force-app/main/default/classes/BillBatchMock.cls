@isTest
global class BillBatchMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
                    '"QueryResponse":{'+
                    '"Bill": [{'+
                    '"Id": "888",' +
                    '"DocNumber": "test",'+
                    '"Balance": 500,' +
                    '"TotalAmt": 1000,' +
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