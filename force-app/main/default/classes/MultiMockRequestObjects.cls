@isTest
public class MultiMockRequestObjects implements HttpCalloutMock {
    Map<String, HttpCalloutMock> requests;
 
    public MultiMockRequestObjects(Map<String, HttpCalloutMock> requests) {
        this.requests = requests;
    }

    public HTTPResponse respond(HTTPRequest req) {
        String ep='';
        if(req.getEndpoint().contains('query') || req.getEndpoint().contains('customer') || req.getEndpoint().contains('invoice') || req.getEndpoint().contains('send') || req.getEndpoint().contains('bill') ){
            ep = 'object';
        } else if(req.getEndpoint().contains('tokens')){
            ep = 'token';
        }
        system.debug('--'+ep);
        HttpCalloutMock mock = requests.get(ep);
        return mock.respond(req);
    }
 
    public void addRequestMock(String url, HttpCalloutMock mock) {
        requests.put(url, mock);
    }
}