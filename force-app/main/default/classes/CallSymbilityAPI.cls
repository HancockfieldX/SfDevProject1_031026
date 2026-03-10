public class CallSymbilityAPI {
    
    public static String callGet(String url,String auth)
    {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Authorization', 'Bearer '+auth);
        HttpResponse res = new HttpResponse();
        // Send the request, and return a response
        
        res =  http.send(req);
        if(res.getStatusCode() == 200)
        {
            return res.getBody();
        }else
        {
            return 'sorry error';
        }
    }
}