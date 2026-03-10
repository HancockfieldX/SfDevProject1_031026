global class HancockRequestsBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{

    global list<Case> start(Database.BatchableContext BC) {
        String Hancock_Service_Provider = label.Hancock_Service_Provider;
        String Hancock_Engineering_Firm = label.Hancock_Engineering_Firm; 
        
        list<Case> cases = [SELECT Id, CaseNumber, Send_request_to_Hancock__c FROM Case WHERE Send_request_to_Hancock__c=true AND
                            (Selected_Engineering_Firm__c=:Hancock_Engineering_Firm OR Service_Provider__c=:Hancock_Service_Provider)];
        
        if(Test.isRunningTest()) {
            cases = [SELECT Id, CaseNumber, Send_request_to_Hancock__c FROM Case WHERE Send_request_to_Hancock__c=true ];
        }
        
        return cases;
    }
    
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        for(Case cs : caseList) {
            createClaim(cs.Id);
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
    
    public static void createClaim(String caseId) {
        
        Hancock_API_History__c history = new Hancock_API_History__c();
        history.Request_Name__c = 'HancockRequestsBatch';
        String historyResponse = '';
        String statusCode = '';
        try {
            String endPoint = label.Hancock_Endpoint  + '/claim' ;
            String prn_access_key_id = label.Hancock_prn_access_key_id;
            String prn_secret_access_key = label.Hancock_prn_secret_access_key;
            String body = HancockService.createClaimBody(caseId);
            System.debug('body=>'+body);
            history.API_Request__c = body;
            HttpRequest httpReq = new HttpRequest();
            HttpResponse httpRes = new HttpResponse();
            Http http = new Http();
            httpReq.setMethod('POST');
            httpReq.setEndPoint(endPoint);
            httpReq.setTimeout(25000);
            httpReq.setHeader('Content-Type', 'application/json');
            httpReq.setHeader('prn_access_key_id', prn_access_key_id);
            httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
            httpReq.setBody(body);
            httpRes = http.send(httpReq);
            System.debug('httpRes=>'+httpRes.getStatusCode());
            String jsonMap = httpRes.getBody();
            historyResponse = jsonMap;
            statusCode = String.valueOf(httpRes.getStatusCode());
            System.debug('jsonMap=>'+jsonMap);
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201){
                Map<String, Object> responseMap =  (Map<String,Object>)JSON.deserializeUntyped(jsonMap);
                String result = String.valueOf( responseMap.get('result') );
                if( result == 'success'  ) {
                    list<Case> cases = [SELECT Id,Record_Type_Name__c,PRN_Claim_Status__c,Status,Policyholder_Owner_Name__c, Policyholder_Work_Phone__c,
                                        Policyholder_Point_of_Contact_Phone_Numb__c, Policyholder_Point_of_Contact_Email__c,Policyholder_Phone__c,Policyholder_Mobile_Phone__c
                                        FROM Case WHERE Id=:caseId];
                    if( cases != null && cases.size() > 0 ) {
                        Map<String, Object> response =  (Map<String,Object>) responseMap.get('data');
                        String ClaimId = String.valueOf( response.get('Claim ID') );
                        String projectNumber = String.valueOf( response.get('Project Number') );
                        String phoneNumber = '';
                        if( cases[0].Policyholder_Phone__c != null ) {
                            phoneNumber =  cases[0].Policyholder_Phone__c;
                        }
                        else if( cases[0].Policyholder_Point_of_Contact_Phone_Numb__c    != null ) {
                            phoneNumber =  cases[0].Policyholder_Point_of_Contact_Phone_Numb__c ;
                        }
                        else if( cases[0].Policyholder_Work_Phone__c     != null ) {
                            phoneNumber =  cases[0].Policyholder_Work_Phone__c  ;
                        }
                        else if( cases[0].Policyholder_Mobile_Phone__c   != null ) {
                            phoneNumber =  cases[0].Policyholder_Mobile_Phone__c    ;
                        }
                        String notes = 'Please contact the customer directly to set up the inspection with them - customer '+cases[0].Policyholder_Owner_Name__c+' Phone number '+phoneNumber;
                        String reponseCode = HancockService.createClaimComments(projectNumber,notes,caseId);
                        Case cs = cases[0];
                        
                        if(cs.Record_Type_Name__c != 'Managed Repair Network' ) {
                            cs.Status = 'Accepted';
                        }
                        else {
                            cs.PRN_Claim_Status__c = 'Contractor Accepted';
                        }
                        cs.Hancock_Claim_Id__c = String.valueOf( response.get('Claim ID') );
                        cs.Hancock_Project_Number__c = String.valueOf( response.get('Project Number') );
                        update cs;
                    }
                    
                }
                
                
            }
            else {
                String errorDescription = httpRes.getBody();
                Case cs = new Case(); cs.Id = caseId;
                if( errorDescription != null && errorDescription.length() > 255 ) {
                    cs.Hancock_Error_Description__c = errorDescription.substring(0, 254);
                }
                else {
                    cs.Hancock_Error_Description__c = errorDescription;  
                }    
                update cs;
            }
            
            
        }
        catch( Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            historyResponse = 'Line '+ e.getLineNumber() + ',  ' + 'Exception: ' + e.getMessage();
            Case cs = new Case(); cs.Id = caseId;
            if( historyResponse != null && historyResponse.length() > 255 ) {
                cs.Hancock_Error_Description__c = historyResponse.substring(0, 254);  
            }
            else {
                cs.Hancock_Error_Description__c = historyResponse;  
            }
            update cs;
        }
        
        history.Case_Id__c = caseId;
        history.Status_Code__c = statusCode;
        history.API_Response__c = historyResponse;
        insert history;
        
        
        
    }
}