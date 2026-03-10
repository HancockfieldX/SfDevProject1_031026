@RestResource(urlMapping='/CanceltheCase/*')
global with sharing   class TitanCancelCase {
   
    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String caseId = (String) mapOfReq.get('caseId');
        String rejectReason = (String) mapOfReq.get('rejectReason');
        VendorComponentController.cancelCaseAssignment(caseId,rejectReason);
        return 'success';
    }
}