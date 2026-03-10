@isTest
global class MockQbPaymentScenario2 implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{'+
        '"QueryResponse": {'+
        '"Payment": [{'+
        '}]}}');
        res.setStatusCode(200);
        return res;
    }
}