public class QBCallout {
    
    public static List <Quickbooks_API_History__c> api_History = new List<Quickbooks_API_History__c>();
    /**
* Wrapper for callouts to QBO. Uses
* 1. Named credential to handle auth
* 2. takes realm / company id for the endpoint url
* 3. minor version of qbo api
* @param endpoint QBO endpoint to callout to
* @param method Http method (needs to be all caps)
* @param body http body. Should be null if no body is provided
* @return HttpResponse object from the
*/
    
    public static HttpResponse calloutHelper(String endpoint,String method, String body) {
        String url ;
        HTTPResponse res;
        HttpRequest req = new HttpRequest();
        Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'QBCallout';
        
        try{QB_Credential__mdt credentials;
            if (Test.isRunningTest()) {
                credentials = QBTestHelper.getCredential();
            } else {
                List<QB_Credential__mdt> creds = [SELECT Id, Realm_Id__c, MinorVersion__c
                                                  FROM QB_Credential__mdt
                                                  WHERE DeveloperName = 'QBAuth'
                                                 ];
                if (creds.size() > 0) {
                    credentials = creds[0];
                } else {
                    throw new QBException('Please ensure your auth provider has the Developer Name: \'QBAuth\'');
                }
            }
            String minorVersion = credentials.MinorVersion__c;
            try {
                Integer minorVersionInt = Integer.valueOf(minorVersion);
                if (minorVersionInt < 70) {
                    minorVersion = String.ValueOf(70);
                }
            } catch (Exception e) {
                minorVersion = String.ValueOf(70);
            }
            url = 'v3/company/' + credentials.Realm_Id__c + '/' + endpoint;
            if (!url.contains('?')) {
                url += '?minorversion=' + minorVersion;
            } else {
                url += '&minorversion=' + minorVersion;
            }
            req.setEndpoint('callout:QBNamedCred/' + url);
            req.setMethod(method);
            if (body != null) {
                System.debug(body);
                req.setBody(body);
            }
            req.setheader('Accept', 'application/json');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer {!$Credential.OAuthToken}');
            
            if (endpoint.contains('query')) {
                req.setHeader('Content-Type', 'application/text');
            }
            
            Http http = new Http();
            try {
                res = http.send(req);
            } catch (Exception e) {
                System.debug(e.getMessage());
                throw new QBException(e.getMessage());
            }
            if (res.getStatusCode() >= 500 || res.getStatusCode() == 401) {
                throw new QBException(
                    'An authorization error ocurred. Please ensure QIME is configured correctly before syncing: ' +
                    res.getBody()
                );
            }
            if (res.getStatusCode() == 301) {
                throw new QBException(
                    'URL permanently moved. Please ensure the correct base url is used in the named credential.'
                );
            }
            System.debug(res.getBody());
            handleResponseError(res.getBody());
            history.Status__c = 'Success';
            return res;
           }catch(Exception ex){
               history.Status__c = 'Error';
               history.Error_Message__c = ex.getMessage();
           }finally{
               
               history.API_Request__c = req.getBody();
               //history.Request_Id__c = reqId;               
               history.Endpoint__c = req.getEndpoint();
               history.API_Response__c = res.getBody();
               //log(JSON.serialize(history)); 
               api_History.add(history);       
           }
        return res;
    }
    
    @future
    public static void log(String data){
        Quickbooks_API_History__c history = (Quickbooks_API_History__c)JSON.deserializeStrict(data,Quickbooks_API_History__c.class);
        insert history;
    }
    
    /**
* Throws exception if there is an error in the callout
* @param body The json response from the QB callout
*/
    private static void handleResponseError(String body) {
        QBErrorJSON error = QBErrorJSON.parse(body);
        if (error != null) {
            if (
                error.Fault != null &&
                error.Fault.Error != null &&
                error.Fault.Error.size() > 0
            )
                throw new QBException(String.valueOf(error.Fault.Error[0]));
        }
    }
    
    
    /**
* Create customer data in QBO based on QB Id
* @param customerJson Account data as a json
* @return The wrapped json response from the QB callout
*/
    public static QBCustomerResponseJSON createCustomer(String customerJson) {
        HttpResponse res = calloutHelper('customer', 'POST', customerJson);
        return QBCustomerResponseJSON.parse(res.getBody());
    }
    
    public static String createInvoice(String invoiceJson){
        HttpResponse res = calloutHelper('invoice','POST',invoiceJson);
        return res.getBody();
    }
    
}