public class IONAPIFormDeleteService{
    
    @InvocableMethod(label='Delete Form in ION' description='Accepts a MRN ID, processes it, and returns an output.')
    public static void processDelete(List<RequestParams> requestList) {
        execute(requestList[0].ManagedRepairNetworkId);
    }
    
    @future(callout = true)
    public static void execute(Id managedRepairNetworkId) {
        
        List<ION_Form__c> UpdateForms_IsDeleted = new List<ION_Form__c>();
        try { 
            List<ION_Form__c> IONForms = [SELECT Id, Form_Reference_Id__c, Is_Deleted__c FROM ION_Form__c WHERE Managed_Repair_Network__c =: managedRepairNetworkId AND Status__c IN ('Dispatched','Inactive')];
            if(!IONForms.isEmpty()){
                for(ION_Form__c eachForm : IONForms){
                    
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint('callout:ION_API/api/1.1/data/' + eachForm.Form_Reference_Id__c); 
                    req.setMethod('DELETE');
                    req.setHeader('Content-type', 'application/json');
                    Http http = new Http();
                    HttpResponse res = http.send(req);
                    
                    if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                        System.debug('Tree Removal Form deleted successfully: ' + res.getBody());
                        eachForm.Is_Deleted__c = True;
                        UpdateForms_IsDeleted.add(eachForm);
                    } else {
                        System.debug('ERROR: ' + res.getStatusCode() + ' ::: ' + res.getBody());
                    }
                }
                UPDATE UpdateForms_IsDeleted;
            }
        }catch(Exception e){
        }
    }
    
    public class RequestParams {
        @InvocableVariable(label='MRN Id' required=true)
        public Id ManagedRepairNetworkId;
    }
}