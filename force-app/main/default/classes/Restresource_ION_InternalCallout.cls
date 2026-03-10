@RestResource(urlMapping='/IONFormCallout/*')
global class Restresource_ION_InternalCallout {
    
    @HttpPost
    global static Id createFormData() {
        RestRequest req = RestContext.request;
        
        try {
            Map<String, Object> requestBody = (Map<String, Object>) JSON.deserializeUntyped(req.requestBody.toString());
            String mrnId = (String) requestBody.get('MRNId');
            if (String.isBlank(mrnId)) {
                throw new AuraHandledException('MRNId is required.');
            }
            Managed_Repair_Network__c mrn = [SELECT Id, Service_Provider__c
                							 FROM Managed_Repair_Network__c
                                             WHERE Id = :mrnId
                                             LIMIT 1];
            ION_Form__c newIonForm = new ION_Form__c(
                Managed_Repair_Network__c = mrnId,
                Service_Provider__c = mrn.Service_Provider__c,
                Status__c = 'Dispatched',
                ION_Form_Dispatch_TimeStamp__c = System.Now()
            );
            insert newIonForm;
            
            Form_Response__c newFormResponse = new Form_Response__c(
                ION_Form__c = newIonForm.Id
            );
            insert newFormResponse;
            
            return newFormResponse.Id;
        } catch (Exception e) {
            System.debug('Error in IONFormCallout: ' + e.getMessage());
            return null;
        }
    }
    
    
}