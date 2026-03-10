@RestResource(urlMapping='/RejecttheCase/*')
global with sharing  class TitanRejectCase {
    
    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String caseId = (String) mapOfReq.get('caseId');
        String rejectReason = (String) mapOfReq.get('rejectReason');
        VendorComponentController.rejectTheCase(caseId,rejectReason);
        return 'success';
    }
}