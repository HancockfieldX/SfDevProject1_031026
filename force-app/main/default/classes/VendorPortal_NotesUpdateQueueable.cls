public class VendorPortal_NotesUpdateQueueable implements Queueable, Database.AllowsCallouts {
    private List<String> versionIds;

    public VendorPortal_NotesUpdateQueueable(List<String> versionIds) {
        this.versionIds = versionIds;
    }

    public void execute(QueueableContext context) {

            if(versionIds == null || versionIds.isEmpty()){
                return;
            }
            System.debug('versionIds---'+ versionIds);
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint('callout:ION_Self_Callout/services/apexrest/vendorportal/updateContentNotes');
                request.setMethod('POST');
                request.setHeader('Content-Type', 'application/json');
                Map<String, Object> payload = new Map<String, Object>{
                    'versionIds' => versionIds
                };
                request.setBody(JSON.serialize(payload));
                request.setTimeout(20000);
                HttpResponse response = http.send(request);

                if(response.getStatusCode() < 200 || response.getStatusCode() >= 300){
                    throw new CustomException(response.getBody());
                }
    
            System.debug('response---'+ response);
        
    }

    public class CustomException extends Exception {}
}