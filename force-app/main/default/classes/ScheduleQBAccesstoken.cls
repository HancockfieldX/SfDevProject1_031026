global class ScheduleQBAccesstoken   implements Schedulable {
    
    global void execute(SchedulableContext SC)
    {
        list<Quickbooks_Connect__c>  tokens =  [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        ScheduleQBAccesstoken.refreshToken( tokens[0].refresh_token__c );
        
        
    }
    
    @future(callout=true)
    public static void refreshToken(String refreshToken)
    {
        String client_Id = Label.client_id;
        String consumer_Secret = Label.consumer_Secret;
        String redirect_URI = Label.Qbo_Redirect_Uri;
        String encodedString = EncodingUtil.base64Encode(Blob.valueOf(client_Id+':'+consumer_Secret));
        String endPoint = 'https://oauth.platform.intuit.com/oauth2/v1/tokens/bearer';        
        String requestBody = 'grant_type=refresh_token&refresh_token='+refreshToken;
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Host', 'oauth.platform.intuit.com');
        httpReq.setHeader('Accept', 'application/json');
        httpReq.setHeader('Authorization' , 'Basic '+encodedString);
        httpReq.setHeader('Cache-Control', 'no-cache');
        httpReq.setHeader('Content-Type' , 'application/x-www-form-urlencoded');
        httpReq.setBody(requestBody);        
        httpRes= http.send(httpReq);
        System.debug('getBody'+httpRes.getBody());  
        if(httpRes.getStatusCode() == 200)
        {
            System.debug(httpRes.getBody());            
            Map<String, Object> refreshResults = (Map<String, Object>) JSON.deserializeUntyped(httpRes.getBody());   
            list<Quickbooks_Connect__c>  tokens =  [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
            String access_token = String.valueOf(refreshResults.get('access_token'));
            String refresh_token = String.valueOf(refreshResults.get('refresh_token'));
            Quickbooks_Connect__c token = tokens[0];
            token.Access_Token__c = access_token;
            token.refresh_token__c = refresh_token;
            update token;
            
        }
        
    }
}