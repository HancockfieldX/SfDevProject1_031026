public class IONAPIUserDeleteService {
    
    public static List<ResponseParams> responseCollection = new List<ResponseParams>();
    public static ResponseParams response = new ResponseParams();
    
    @InvocableMethod(label='Delete users in ION' description='Accepts a List of Contacts from Flow, processes it, and returns an output.')
    public static List<ResponseParams> processString(List<RequestParams> requestList) {
        
        if(requestList[0].ContactRecordIds == NULL || requestList[0].ContactRecordIds.isEmpty()){
            throw new IllegalArgumentException('Contacts cannot be empty.');
        }
        if(requestList[0].Stage == NULL || requestList[0].Stage == ''){
            throw new IllegalArgumentException('Stage cannot be empty.');
        }
        try{
            List<Contact> contactRecords = [SELECT Id, FirstName, LastName, Is_Deleted__c, Active__c, ION_UserId__c 
                                            FROM Contact WHERE Id IN:(requestList[0].ContactRecordIds)];
            
            // STEP 1 : CHECK if any exisitng dispatched form are there
            if(requestList[0].Stage == 'step1'){
                responseCollection = checkDispatchedFormsInfo(contactRecords[0]);
            }
            // STEP 2 : CHECK if we can able to delete the Users
            else if(requestList[0].Stage == 'step2'){
                responseCollection = processReassignForm(contactRecords[0], requestList[0].collectJSON);
            }
            
        }catch(Exception e){
            response.outputResponse = 'Failed: '+e.getMessage();
        }
        return responseCollection;
    }
    
    // STEP 1
    public static List<ResponseParams> checkDispatchedFormsInfo(Contact ct){
        List<String> formIds = new List<String>();
        calloutResponse resp = HttpCallout('callout:ION_API/api/1.1/data?uids='+ct.ION_UserId__c+'&workflowState=Dispatched', 'GET','NA');
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(resp.response);
        
        if (responseMap.containsKey('pageData')) {
            List<Object> pageDataList = (List<Object>) responseMap.get('pageData');
            
            for (Object item : pageDataList) {
                Map<String, Object> record = (Map<String, Object>) item;
                if (record.containsKey('identifier')) {
                    formIds.add((String) record.get('identifier'));
                }
            }
        }
        if(!formIds.isEmpty()){
            response.outputResponse = '<p style="font-size: 14px; text-align: Center; font-weight: bold;"> This user has associated forms. Do you want to delete the user?, '+
                'If you proceed, the forms will be moved back to the group, but all entered data — including text, photos, and uploaded documents will be permanently lost. '+
                'Are you sure you want to continue?. </p><br/>'+
                '<table border="1" style="border-collapse: collapse; width: 100%;">'+
                '<tr style="background-color: #f2f2f2; font-weight: bold;">' +
                '<th style="padding: 8px; text-align: left;">Form Reference ID</th>' +
                '<th style="padding: 8px; text-align: left;">Status</th>' +
                '</tr>';
            for(String eachFormId : formIds){
                response.outputResponse += '<tr>' +
                    '<td style="padding: 8px; text-align: left;">' + eachFormId + '</td>' +
                    '<td style="padding: 8px; text-align: left;">' + 'Dispatched' + '</td>' +
                    '</tr>';
            }
            response.outputResponse += '</table>';
            response.nextScreenRequired = 'Yes';
            response.outputJSON = resp.response;
            responseCollection.add(response);
        }else{
            responseCollection = DeleteUserRecord(ct); 
        } 
        return responseCollection;
    }
    
    // STEP 2
    public static List<ResponseParams> processReassignForm(Contact ct, String collectJSON){
        List<String> formIds = new List<String>();
        try{
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(collectJSON); 
            
            if (responseMap.containsKey('pageData')) {
                List<Object> pageDataList = (List<Object>) responseMap.get('pageData');
                
                for (Object item : pageDataList) {
                    Map<String, Object> record = (Map<String, Object>) item;
                    if (record.containsKey('identifier')) {
                        formIds.add((String) record.get('identifier'));
                    }
                }
            }
            if(!formIds.isEmpty()){
                String errorText = '<table border="1" style="border-collapse: collapse; width: 100%;">'+
                    '<tr style="background-color: #f2f2f2; font-weight: bold;">' +
                    '<th style="padding: 8px; text-align: left;">Form Reference ID</th>' +
                    '</tr>';
                Boolean errorFound = false;
                for(String eachFormId : formIds){
                    String body = '{ "scope": "Group","groupId": "'+getGroupId(ct)+'"}';
                    calloutResponse resp = HttpCallout('callout:ION_API/api/1.1/data/'+eachFormId+'/rescope', 'POST', body);
                    if(resp.responseCode == 200 || resp.responseCode == 201){
                        calloutResponse resp2 = HttpCallout('callout:ION_API/api/1.1/data/'+eachFormId+'/unassign', 'POST','NA');
                        if(resp2.responseCode != 200 && resp2.responseCode != 201){
                            errorFound = true;
                            errorText += '<tr>' +
                                '<td style="padding: 8px; text-align: left;">' + eachFormId + '</td>' +
                                '</tr>';   
                        }
                    }else{
                        errorFound = true;
                        errorText += '<tr>' +
                            '<td style="padding: 8px; text-align: left;">' + eachFormId + '</td>' +
                            '</tr>'+resp.response;  
                    } 
                }
                if(errorFound){ 
                    response.outputResponse = '<p style="font-size: 14px; text-align: Center; color: #D32F2F; font-weight: bold;">⚠ The form below failed to move back to the group. Please contact the IT team for manual review.</p><br/>' +  errorText;
                    responseCollection.add(response);
                }
                else{
                    responseCollection = DeleteUserRecord(ct); 
                }
            }
        }catch(Exception e){
            System.debug('Failed to UnAssign:: '+e.getMessage());
        }      
        return responseCollection;        
    }
    // STEP 3
    public static List<ResponseParams> DeleteUserRecord(Contact ct){
        List<WrapperTable> wrapperTableCollection = new List<WrapperTable>();
        List<Contact> UpdateContacts = new List<Contact>();
        WrapperTable wt = new WrapperTable();
        wt.ContactName = ct.FirstName+' '+ct.LastName;
        calloutResponse resp = HttpCallout('callout:ION_API/api/1.1/users/'+ct.ION_UserId__c , 'DELETE', 'NA');
        if(resp.responseCode == 200 || resp.responseCode == 201){
            ct.Is_Deleted__c = true;
            //ct.Active__c = false;
            ct.ION_UserId__c = '';
            UpdateContacts.add(ct);
            wt.Status = 'Success';
            wt.response = 'User Deleted Successfully';
        }else{  
            wt.Status = 'Failed';
            wt.response = resp.response;
        }
        wrapperTableCollection.add(wt);                
        
        String tableResponse = '<table border="1" style="border-collapse: collapse; width: 100%;">';
        tableResponse += '<tr style="background-color: #f2f2f2; font-weight: bold;">' +
            '<th style="padding: 8px; text-align: left;">Contact Name</th>' +
            '<th style="padding: 8px; text-align: left;">Status</th>' +
            '<th style="padding: 8px; text-align: left;">Response</th>' +
            '</tr>';
        
        for (WrapperTable rp : wrapperTableCollection) {
            tableResponse += '<tr>' +
                '<td style="padding: 8px; text-align: left;">' + rp.ContactName + '</td>' +
                '<td style="padding: 8px; text-align: left; color: ' + 
                (rp.Status == 'Success' ? 'green' : 'red') + ';">' + rp.Status + '</td>' +
                '<td style="padding: 8px; text-align: left;">' + rp.response + '</td>' +
                '</tr>';
        }
        tableResponse += '</table>';
        response.outputResponse = tableResponse;
        responseCollection.add(response);
        
        if(!UpdateContacts.isEmpty()){
            UPDATE UpdateContacts;
        }
        return responseCollection; 
    }
    public static String getGroupId(Contact ct){
        return [SELECT Service_Provider__r.ION_GroupId__c FROM Contact WHERE Id =: ct.Id].Service_Provider__r.ION_GroupId__c;
    }
    
    public static calloutResponse HttpCallout(String endpointURL, String methodName, String body){
        calloutResponse resp = new calloutResponse();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpointURL); 
        req.setMethod(methodName);
        if(body != 'NA'){
            req.setBody(body);
        }
        req.setHeader('Content-Type', 'application/json');
        Http http = new Http();
        HttpResponse res = http.send(req);
        resp.response = res.getBody();
        resp.responseCode = res.getStatusCode();
        return resp;
    }
    public class calloutResponse{
        public String response;
        public Integer responseCode;
    }
    
    public class RequestParams {
        @InvocableVariable(label='Contact records' required=true)
        public List<String> ContactRecordIds;
        @InvocableVariable(label='Enter Stage' required=true)
        public String Stage;
        @InvocableVariable(label='collectJSON')
        public String collectJSON;
    }
    
    public class WrapperTable {
        public String ContactName;
        public String Status;
        public String response;  
    }
    
    public class ResponseParams {
        @InvocableVariable(label='Response')
        public String outputResponse;
        @InvocableVariable(label='NextScreenRequired')
        public String nextScreenRequired;
        @InvocableVariable(label='outputJSON')
        public String outputJSON;
    }
}