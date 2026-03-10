@isTest
global class InvoiceBatchMock implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
             '"QueryResponse": {'+
            '"Invoice": [{'+
            '"Id": "123",'+
            '"DocNumber": "20638",'+
            '"TotalAmt": 100,'+
            '"Balance": 50,'+
            '"TxnDate": "2020-02-02",'+
            '"CustomerRef": {' +
            '"name":"Customer Name, Inc"},'+ 
            '"LinkedTxn": [{' +
            '"TxnId": "123"'+
            '}],'+
            '"Line" : [{' +
            '"Description": "Program Fee"'+
            '}]'+            
            '}]'+
            '}}');
        res.setStatusCode(200);
        return res;
    }
}