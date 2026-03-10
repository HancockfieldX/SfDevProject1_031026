public with sharing class DeleteFileFromOneDrive implements Database.batchable<sObject>,Database.Stateful,Database.AllowsCallouts{
    
    String accessToken;
    String providerId;
    Map<String, String> errorsOnDelete = new Map<String, String>();
    
    public DeleteFileFromOneDrive(String providerId){
        this.providerId = providerId;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        return Database.getQueryLocator('SELECT Id, XFILES__Content_UID__c FROM XFILES__External_Content_Detail__c WHERE XFILES__Content_Local_Path__c = null AND XFILES__Content_UID__c != null');
    }
    
    public void execute(Database.BatchableContext BC, List<sobject> recordList){
        sObject obj = recordList[0];
        accessToken =  accessToken == null ? XFILES.XfileUploadComponentController.getAccessTokenUsingRefreshToken(providerId) : accessToken;
        deleteFilesFromOD(obj);
    }
    
    public void finish(Database.BatchableContext BC){
        if(errorsOnDelete.size() > 0){
            XFILES__Application_Exception_Audit__c excAud = new XFILES__Application_Exception_Audit__c();
            excAud.XFILES__Error_Class_Method__c = 'DeleteFileFromOneDrive';
            System.debug('errorsOnDelete :'+errorsOnDelete); 
            if(!test.isRunningTest()){
                excAud.XFILES__Error_Message__c = (JSON.serialize(errorsOnDelete)).subString(0,9999);
            }
            excAud.XFILES__Error_Type__c = 'Delete File';
            if(Schema.sObjectType.XFILES__Application_Exception_Audit__c.isCreateable()){
                Insert excAud;
            }
        }
       
    }
    
    public void deleteFilesFromOD(sObject obj){
        String uId = String.valueOf(obj.get('XFILES__Content_UID__c'));
        
        Http htps = new Http();    
        HttpRequest reqs1 = new HttpRequest();
        reqs1.setEndpoint('https://graph.microsoft.com/v1.0/me/drive/items/'+uId);
        reqs1.setMethod('DELETE');
        reqs1.setHeader('Accept','application/json');
        reqs1.setHeader('Authorization','Bearer '+ accessToken);
        HttpResponse resp = new HttpResponse();
        String responseBody = '';
        
        if(!test.isRunningTest()){
            resp = htps.send(reqs1);
        }else{
            resp.setBody('body');               
            resp.setStatusCode(204); 
            resp.setStatus('No Content');
            errorsOnDelete.put(obj.Id, resp.getBody());
        }
        
        if(resp != null && resp.getStatusCode() == 204 && resp.getStatus() == 'No Content'){
            System.debug('Deleted successfully'+resp.getBody());
            Delete [SELECT Id FROM XFILES__External_Content_Detail__c WHERE Id =: obj.Id];
        }else if(resp.getStatusCode() == 401 && resp.getStatus() == 'Unauthorized'){
            accessToken =  XFILES.XfileUploadComponentController.getAccessTokenUsingRefreshToken(providerId);
            deleteFilesFromOD(obj);
        }
        else{
            if(errorsOnDelete.keySet().size() < 100){
                errorsOnDelete.put(obj.Id, resp.getBody());
            }    
        }
    }
    
}