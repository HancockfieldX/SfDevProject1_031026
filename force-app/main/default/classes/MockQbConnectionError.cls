@isTest
global class MockQbConnectionError implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {                
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        
        res.setBody('{'+
                    '"access_token": "41421320698",'+
                    '"x_refresh_token_expires_in": 8705824,'+
                    '"refresh_token": "AB11615619355FKmZu1YP8xB9fLbLsZ9hFWxPOl0ehp0mLAjN6",'+
                    '"token_type": "bearer",'+
                    '"expires_in": 3600'+
                    '}');
        res.setStatusCode(401);
        return res;
    }
}