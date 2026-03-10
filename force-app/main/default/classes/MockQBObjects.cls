@isTest
global class MockQBObjects implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        if(req.getEndpoint().contains('query')) {
            res.setBody('{'+
             '"QueryResponse": {'+
            '"Item": [{'+
            '"Id": "123",'+
            '"name": "Electornics"'+
            '}]'+
            '}}');
            if(req.getEndpoint().containsignorecase('account'))
            {
                 res.setBody('{'+
             '"QueryResponse": {'+
            '"Account": [{'+
            '"Id": "123",'+
            '"name": "Electornics"'+
            '}]'+
            '}}');
            }
        } else if(req.getEndpoint().contains('customer')) {
            res.setBody('{'+
             '"Customer": {'+
            '"PrimaryEmailAddr": {'+
            '"Address": "test@test.com"'+
            '}'+
            '}}');
        } else if(req.getEndpoint().contains('send')) {
            res.setBody('{'+
             '"Invoice": {'+
             '"DeliveryInfo": {'+
             '"DeliveryTime": "2020-12-07T23:44:26-08:00"'+
             '}'+
            '}}');
        } else if(req.getEndpoint().contains('invoice')) {
            res.setBody('{'+
             '"Invoice": {'+
             '"Id": "123"'+
            '}}');
        } else if(req.getEndpoint().contains('bill')) {
            res.setBody('{'+
             '"Bill": {'+
             '"Id": "123"'+
            '}}');
        }
        res.setStatusCode(200);
        return res;
    }
}