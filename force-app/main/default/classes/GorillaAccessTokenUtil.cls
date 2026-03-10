public class GorillaAccessTokenUtil {
    
    @future(callout=true)
    public static void updateGorillaProfileToken()
    {
        String profileGorrilaUsername = label.profileGorrilaUsername;
        String profileGorrilaPassword = label.profileGorrilaPassword;
        String url = 'https://app.profilegorilla.com/api/token';
        String payLoad = 'grant_type='+EncodingUtil.urlEncode('password','UTF-8'); 
        payLoad = payLoad +  '&username='+EncodingUtil.urlEncode(profileGorrilaUsername,'UTF-8');
        payLoad = payLoad +  '&password='+EncodingUtil.urlEncode(profileGorrilaPassword,'UTF-8'); 
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setHeader('Accept', 'application/json');
        req.setBody(payLoad);
        HttpResponse res = new HttpResponse();
        res =  http.send(req);
        System.debug('res'+res.getBody());
        Map<String,Object> response = (Map<String,Object>)JSON.deserializeUntyped(res.getBody());
        String accessToken = String.valueOf(response.get('access_token'));
        List<MetadataService1.Metadata> allMetadataList = new List<MetadataService1.Metadata>();
        MetadataService1.MetadataPort  service= new MetadataService1.MetadataPort();
        service.SessionHeader = new MetadataService1.SessionHeader_element();
        service.SessionHeader.sessionId = UserInfo.getSessionId();
        MetadataService1.CustomLabel csLabel = new MetadataService1.CustomLabel();
        csLabel.fullName = 'profileGorillaAccessToken';
        csLabel.language = 'en_US';
        csLabel.protected_x  = false;
        csLabel.shortDescription  = 'profileGorillaAccessToken';
        csLabel.value= accessToken;
        allMetadataList.add(csLabel);
        List<MetadataService1.SaveResult> results = service.updateMetadata(allMetadataList);
       
    }
    
}