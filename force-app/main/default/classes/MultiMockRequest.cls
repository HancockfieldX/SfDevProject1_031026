@isTest
public class MultiMockRequest implements HttpCalloutMock {
    Map<String, HttpCalloutMock> requests;
 
    public MultiMockRequest(Map<String, HttpCalloutMock> requests) {
        this.requests = requests;
    }

    public HTTPResponse respond(HTTPRequest req) {
        String ep = 'invoice';
        if(req.getEndpoint().contains('payment')){
            ep = 'payment';
        }if(req.getEndpoint().contains('tokens')){
            ep = 'token';
        }if(req.getEndpoint().contains('bill')){
            ep = 'bill';
        }if(req.getEndpoint().contains('billpayment')){
            ep = 'billpayment';
        }
        HttpCalloutMock mock = requests.get(ep);
        return mock.respond(req);
    }
 
    public void addRequestMock(String url, HttpCalloutMock mock) {
        requests.put(url, mock);
    }
}