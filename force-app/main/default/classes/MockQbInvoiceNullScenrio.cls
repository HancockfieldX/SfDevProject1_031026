@isTest
global class MockQbInvoiceNullScenrio implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
            '"QueryResponse": {'+
            '"Invoice": [{'+
            '"Id": "123",'+
            '"DocNumber": "20638",'+
            '"TotalAmt": 150,'+
            '"Balance": 200,'+
            '"TxnDate": "2020-02-02",'+ 
            '"LinkedTxn": [{' +
            '"TxnId": "123"'+
            '}]'+            
            '}]'+
        '}}');
        res.setStatusCode(200);
        return res;
    }
}