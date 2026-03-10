@isTest
public class CDSMultiCallRequest implements HttpCalloutMock {
    Map<String, HttpCalloutMock> requests;
 
    public CDSMultiCallRequest(Map<String, HttpCalloutMock> requests) {
        this.requests = requests;
    }

    public HTTPResponse respond(HTTPRequest req) {
        String ep = '';
        if(req.getEndpoint().contains('UserAuthentication')){
            ep = 'UserAuthentication';
        }if(req.getEndpoint().contains('AcceptVClaimAssignment')){
            ep = 'AcceptVClaimAssignment';
        }
        HttpCalloutMock mock = requests.get(ep);
        return mock.respond(req);
    }

    public void addRequestMock(String url, HttpCalloutMock mock) {
        requests.put(url, mock);
    }
}