@RestResource(urlMapping='/SymbilityWebService/*')
global without sharing  class SymbilityWebService {
    global static Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
    
    
    @HttpPost
    global static String doPost() {
        Map<String,String> paramsMap = RestContext.request.params;
        String description = JSON.serialize(paramsMap);
        String body = RestContext.request.requestBody.toString();
        String SymbilityAccountId = '', SymbilityAccountName ='';
        
        Map<String,Object> mapOfResponse =  (Map<String,Object>) JSON.deserializeUntyped(body);
        Hancock_API_History__c logAPI = new Hancock_API_History__c();
        logAPI.API_Request__c = 'RECEIVED FROM SYMIBILITY';
        logAPI.API_Response__c = body;
        logAPI.Status_Code__c = String.valueOf(mapOfResponse.get('UniqueID'));
        insert logAPI;
        
        if (mapOfResponse.containsKey('OriginatorCompany') && mapOfResponse.get('OriginatorCompany') != null) {
            Object originatorRaw = mapOfResponse.get('OriginatorCompany');
            if (originatorRaw instanceof Map<String, Object>) {
                Map<String, Object> originatorData = (Map<String, Object>) originatorRaw;
                if (originatorData.containsKey('CompanyID')) {
                    SymbilityAccountId = (String) originatorData.get('CompanyID');
                }
                if (originatorData.containsKey('CompanyName')) {
                    SymbilityAccountName = (String) originatorData.get('CompanyName');
                }
            }
        }
        
        
        if(mapOfResponse.keySet().contains('Events'))
        {
            list<Object> objs = (list<Object>)mapOfResponse.get('Events');
            if(objs.size()>0)
            {
                Map<String,Object> mapOfResponse1 =  (Map<String,Object>)objs[0];
                String Status = String.valueOf( mapOfResponse1.get('Status') );
                
                if(mapOfResponse1.keySet().contains('AssignmentID'))
                {
                    System.debug('Status Value:: '+Status);
                    //if( Status == 'AssignmentSent' )
                    if( Status == 'AssignmentSent' )
                    {
                        String assignmentID = String.valueOf(mapOfResponse1.get('AssignmentID'));
                        String ParentAssignmentID =  String.valueOf(mapOfResponse1.get('ParentAssignmentID'));
                        String claimId =   String.valueOf(mapOfResponse.get('UniqueID'));
                        System.debug('ClaimID:: '+claimId+' AsignId:: '+assignmentID+' parentId:: '+ParentAssignmentID);
                        SymbilityWebServiceHelper.createCase(assignmentID, ParentAssignmentID, claimId, SymbilityAccountId, SymbilityAccountName);
                        
                    } else 
                    {
                        String assignmentID = String.valueOf(mapOfResponse1.get('AssignmentID'));
                        String Notes = String.valueOf(mapOfResponse1.get('Notes'));
                        String UniqueID = String.valueOf(mapOfResponse.get('UniqueID'));
                        System.debug('UPDATEW::' +assignmentID+' assignmentID +' +Notes+ '+ Notes+'+ UniqueID+'+  UniqueID');
                        SymbilityWebServiceHelper.updateCase(assignmentID,Status,Notes,UniqueID, SymbilityAccountId, SymbilityAccountName);
                    }
                }
                
            }
            
        }
        
        
        
        return 'success';
    }
    
    @future(callout=true)
    public static void createNote(String note,String claimId,String contentVersionId) {
        String body = '{ "Entry": "'+note+'", "NotifyParticipants": false, "IntendedForInsured": false }';
        String length = String.valueOf(body.length());
        String url = Label.SymbilityEndPoint +'claims/'+claimId + '/journal-entries' ;
        String token =  SymbilityWebServiceHelper.getToken();
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer '+token);
        req.setBody(body);
        HttpResponse res = new HttpResponse();
        res =  http.send(req);
        if(res.getStatusCode() == 201) {
            ContentVersion cv = new ContentVersion(Id = contentVersionId, Sent_to_Symbility__c = true);
            UPDATE cv;
        }else{
            Hancock_API_History__c logAPI = new Hancock_API_History__c ();
            logAPI.Request_Name__c = 'Failed to createNote in Symbility';
            logAPI.API_Request__c = 'URL: ' + url + ' Body: ' + body;
            logAPI.API_Response__c = 'ERROR Message: ' + res.getBody();
            logAPI.Status_Code__c = String.valueOf(res.getStatusCode());
            INSERT logAPI;
        }
    }   
}