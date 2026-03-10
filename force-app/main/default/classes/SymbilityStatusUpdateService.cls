public class SymbilityStatusUpdateService {
    
    @InvocableMethod(label='Update Status in Symbility' description='Collect the Status from PRN and update back to Symbility')
    public Static void UpdateStatusBackToSymbility(List<RequestParams> RequestList){
        String url, method, body;
        if(RequestList[0].status == 'Ready to pay'){
            url = label.Symbility_BaseURL+'/claims/'+RequestList[0].UniqueClaimId+'/claim-status'; 
            method = 'PUT';
            body = '"Closed"';
        }else{
            url = label.Symbility_BaseURL+'/claims/'+RequestList[0].UniqueClaimId+'/assignments/'+RequestList[0].AssignmentId+'/update-status'; 
            if(RequestList[0].status == 'Job in progress'){
                body = '{"ClaimAssignmentStatus": "MitigationWorkStarted"}';  
            }else{
                body = '{"ClaimAssignmentStatus": "MitigationWorkCompleted"}';   
            }
            method = 'POST';
        }
        CalloutToSymbility(url, method, body);
    }
    @future(callout=true)
    public static void CalloutToSymbility(String url, String method, String body){
        String token = SymbilityWebServiceHelper.getToken();
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod(method);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer ' + token);
        req.setBody(body);
        HttpResponse res = new HttpResponse();
        try {
            res = http.send(req);
            System.debug('Response Status: ' + res.getStatus());
        } catch (Exception e) {
            System.debug('Error during callout: ' + e.getMessage());
        }
    }
    
    public class RequestParams{
        @InvocableVariable(label='SymbilityClaimId' required=true)
        public String UniqueClaimId;
        @InvocableVariable(label='Status' required=true)
        public String status;
        @InvocableVariable(label='AssignmentId')
        public String AssignmentId;
    }
}