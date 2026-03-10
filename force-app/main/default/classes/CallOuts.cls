public class CallOuts {
    
    public static String callGet(String url)
    {
        Http http = new Http();
        String accessToken =  Label.profileGorillaAccessToken;
        // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Authorization', 'Bearer '+accessToken);
        HttpResponse res = new HttpResponse();
        // Send the request, and return a response
        
        res =  http.send(req);
        System.debug('res='+res);
        if(res.getStatusCode()==200)
        {
            return res.getBody();
        }
        else
        {
            return res.getBody();
        }
        
    }
}