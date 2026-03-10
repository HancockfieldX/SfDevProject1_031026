@RestResource(urlMapping='/vendorportal/*')
global with sharing class Restresource_VendorPortal {


    @HttpPost
    global static void doPost() {
        RestRequest req = RestContext.request;
        String path = RestContext.request.requestURI;
        String action = path.substringAfterLast('/');

        if (action == 'updateContentNotes') {
            updateContentNotes(req);
        }
    }
 
    public static void updateContentNotes(RestRequest req) {
        try{
            Map<String, Object> requestBody = (Map<String, Object>) JSON.deserializeUntyped(req.requestBody.toString());
            List<Object> versionIds = (List<Object>) requestBody.get('versionIds');

            List<String> versionIdsList = new List<String>();
            for (Object versionId : versionIds) {
                versionIdsList.add((String) versionId);
            }
            System.debug('versionIdsList---'+ versionIdsList);
            System.debug('requestBody---'+ requestBody);
            List<ContentVersion> versions = [SELECT Id, Read_By_Vendor__c FROM ContentVersion WHERE Id IN :versionIdsList];
            for (ContentVersion v : versions) {
                v.Read_By_Vendor__c = true;
            }
            update versions;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in updateContentNotes: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
}