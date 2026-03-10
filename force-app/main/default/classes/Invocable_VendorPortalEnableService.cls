public with sharing class Invocable_VendorPortalEnableService {

    @InvocableMethod(
        label='Enable Vendor Portal'
        description='Enable the Vendor Portal for given Contacts'
    )
    public static void enableVendorPortal(List<RequestParams> requests) {
        try {
            if (requests == null || requests.isEmpty()) {
                System.debug(LoggingLevel.ERROR, 'Error in enableVendorPortal: Request parameters are required');
                return;
            }
            List<Id> contactIds = new List<Id>();
            for (RequestParams request : requests) {
                contactIds.add(request.contactId);
            }
            VendorPortalComponentController.enablePortalAccessService(contactIds);  
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in enableVendorPortal: ' + e.getMessage());
        }
    }

    public class RequestParams {
        @InvocableVariable(label='Contact ID' description='Contact ID to enable portal access' required=true)
        public Id contactId;
    }
}