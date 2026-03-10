public class HancockService {
    
    public static String createClaimBody(String caseId) {
        Case cs = [SELECT Id,Claim__c,Claim_Number__c,Claim_Job_type__c,Claim_Subcategory_Job_Type__c,Record_Type_Name__c,Account_Name__c,Policyholder_Owner_Name__c,
                   Policyholder_Phone__c,Policyholder_Work_Phone__c,Policyholder_Point_of_Contact_Phone_Numb__c,Policyholder_Mobile_Phone__c,
                   Policyholder_Point_of_Contact_Email__c,Street_Address__c,City__c,Zip_code__c,State__c,Adjuster_Name__c,Adjuster_Phone__c,Adjuster_Email__c,
                   Date_and_Time_of_Inspection__c
                   FROM Case WHERE Id=:caseId];
        String claimNumber = '';
        if(cs.Record_Type_Name__c != 'Managed Repair Network' ) {
            claimNumber = cs.Claim_Number__c;
        }
        else 
        {
            claimNumber = cs.Claim__c;
        }
         String serviceType = '';  
        if(cs.Record_Type_Name__c != 'Managed Repair Network' ) {
            if( cs.Claim_Job_type__c != null && cs.Claim_Job_type__c.equalsIgnoreCase('Roof Condition Report') ) {
                serviceType = '129';
            }
            else {
                serviceType = getServiceType(cs.Claim_Subcategory_Job_Type__c);
            }
            
        }
        else {
            serviceType = getServiceType(cs.Claim_Job_type__c);
        }
        String companyName = cs.Account_Name__c;
        String policyHolderFirstName = '';
        String policyHolderLastName = '';
        if( cs.Policyholder_Owner_Name__c != null &&  cs.Policyholder_Owner_Name__c.contains(' ') ) {
            list<String> namelist = cs.Policyholder_Owner_Name__c.split(' ');
            policyHolderFirstName = namelist[0];
            policyHolderLastName = namelist[1];
        }
        else
        {
            policyHolderLastName = cs.Policyholder_Owner_Name__c;
        }
        String policyHolderphoneNumber  = '';
        if( cs.Policyholder_Phone__c != null ) {
           policyHolderphoneNumber  = cs.Policyholder_Phone__c; 
        }
        else if( cs.Policyholder_Work_Phone__c   != null ) {
           policyHolderphoneNumber  = cs.Policyholder_Work_Phone__c; 
        }
        else if( cs.Policyholder_Point_of_Contact_Phone_Numb__c   != null ) {
           policyHolderphoneNumber  = cs.Policyholder_Point_of_Contact_Phone_Numb__c; 
        }
        String policyHoldermobileNumber  = cs.Policyholder_Mobile_Phone__c;
        String policyHolderemailAddress  = cs.Policyholder_Point_of_Contact_Email__c;
        String policyHolderstreetAddress  = cs.Street_Address__c;
        String policyHoldercity  = cs.City__c;
        String policyHolderpostalCode  = cs.Zip_code__c;
        String policyHolderstate  = cs.State__c;
        String adjusterInformationFirstName = '';
        String adjusterInformationLastName = '';
        if( cs.Adjuster_Name__c != null &&  cs.Adjuster_Name__c.contains(' ') ) {
            list<String> namelist = cs.Adjuster_Name__c.split(' ');
            adjusterInformationFirstName = namelist[0];
            adjusterInformationLastName = namelist[1];
        }
        else
        {
            adjusterInformationLastName = cs.Adjuster_Name__c;
        }
        String adjusterInformationphoneNumber  = cs.Adjuster_Phone__c;
        String adjusterInformationmobileNumber  = cs.Adjuster_Phone__c;
        String adjusterInformationemailAddress  = cs.Adjuster_Email__c;
        String inspectionDate  = '';
        String inspectionTime  = '';
        if(  cs.Date_and_Time_of_Inspection__c != null ) {
            inspectionDate  = cs.Date_and_Time_of_Inspection__c.format('yyyy/MM/dd');
            inspectionTime  = cs.Date_and_Time_of_Inspection__c.format('HH.mm');
        }
        
        
        
        
        String body = '{ '+
            '  \"adjusterProjectNumber\": 70212,'+
            '  \"claimNumber\": \"'+claimNumber+'\",'+
            '  \"companyName\": \"'+companyName+' \",'+
            '  \"prnCompanyId\": 881,'+
            '  \"serviceType\": \"'+serviceType+'\",'+
            '  \"policyHolderInformation\": {'+
            '    \"firstName\": \"'+policyHolderFirstName+'\",'+
            '    \"lastName\": \"'+policyHolderLastName+'\",'+
            '    \"phoneNumber\": \"'+policyHolderphoneNumber+'\",'+
            '    \"mobileNumber\": \"'+policyHoldermobileNumber+'\",'+
            '    \"emailAddress\": \"'+policyHolderemailAddress+'\",'+
            '    \"streetAddress\": \"'+policyHolderstreetAddress+'\",'+
            '    \"city\": \"'+policyHoldercity+'\",'+
            '    \"postalCode\": \"'+policyHolderpostalCode+'\",'+
            '    \"state\": \"'+policyHolderstate+'\"'+
            '  },'+
            '  \"adjusterInformation\": {'+
            ' '+
            '    \"firstName\": \"'+adjusterInformationFirstName+'\",'+
            '    \"lastName\": \"'+adjusterInformationLastName+'\",'+
            '    \"mobileNumber\": \"'+adjusterInformationmobileNumber+'\",'+
            '    \"phoneNumber\": \"'+adjusterInformationphoneNumber+'\",'+
            '    \"emailAddress\": \"'+adjusterInformationemailAddress+'\"'+
            '  },'+
            '  '+
            '  \"inspectionDate\": \"'+inspectionDate+'\",'+
            '  \"InspectionTime\": \"'+inspectionTime+'\" '+
            '}';   
         body = body.replaceAll( '"null"', '""');
        
        return body;
    }
    
    @future(callout=true)
    public static void createClaim(String caseId) {
        
        Hancock_API_History__c history = new Hancock_API_History__c();
        history.Request_Name__c = 'createClaim';
        String historyResponse = '';
        String statusCode = '';
        try {
            String endPoint = label.Hancock_Endpoint  + '/claim' ;
            String prn_access_key_id = label.Hancock_prn_access_key_id;
            String prn_secret_access_key = label.Hancock_prn_secret_access_key;
            String body = createClaimBody(caseId);
            System.debug('body=>'+body);
            history.API_Request__c = body;
            HttpRequest httpReq = new HttpRequest();
            HttpResponse httpRes = new HttpResponse();
            Http http = new Http();
            httpReq.setMethod('POST');
            httpReq.setEndPoint(endPoint);
            httpReq.setTimeout(40000);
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
                        String reponseCode = createClaimComments(projectNumber,notes,caseId);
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
                cs.Send_request_to_Hancock__c = true;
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
            Case cs = new Case(); cs.Id = caseId; cs.Send_request_to_Hancock__c = true;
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
    
    
    public static HancockClaim getClaim(String claimId) { 
        list<String> claimIds = new list<String>();
        String endPoint = label.Hancock_Endpoint  + '/claim-details' ;
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(25000);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
        httpReq.setBody('{ "ProjectNumber": '+claimId+' }');
        httpRes = http.send(httpReq);
        System.debug('httpRes=>'+httpRes.getStatusCode());
        String jsonMap = httpRes.getBody();
        
        System.debug('ProjectNumber=>'+claimId);
        System.debug('jsonMap=>'+jsonMap);
        if(httpRes.getStatusCode() == 200){
            System.JSONParser parser = System.JSON.createParser(jsonMap);
            HancockClaim claimResponse = new HancockClaim(parser); 
            return claimResponse;
        }
        return null;
        
        
    }
    
    
    public static String getClaimDetailsByClaimNumber(String claimNumber) { 
        String endPoint = label.Hancock_Endpoint  + '/claim-details-by-claim-number' ;
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(25000);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
        httpReq.setBody('{ "claimNumber": "'+claimNumber+'" }');
        httpRes = http.send(httpReq);
        System.debug('httpRes=>'+httpRes.getStatusCode());
        String jsonMap = httpRes.getBody();
        
        System.debug('jsonMap=>'+jsonMap);
       
        return jsonMap;
        
        
    }
    
    
    public static String getClaimComments(String claimId) {
        String response = '';
        list<String> claimIds = new list<String>();
        String endPoint = label.Hancock_Endpoint  + '/claim-comments?ProjectNumber='+claimId ;
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(25000);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
       // httpReq.setBody('{ "ProjectNumber": '+claimId+' }');
        httpRes = http.send(httpReq);
        System.debug('httpRes=>'+httpRes.getStatusCode());
        String jsonMap = httpRes.getBody();
        
        System.debug('jsonMap=>'+jsonMap);
        if(httpRes.getStatusCode() == 200) {
            response = jsonMap;
        }
        else {
          response = null;  
        }
        return response;
    }
    
    public static String getClaimAssets(String claimId) {
        String response = '';
        list<String> claimIds = new list<String>();
        String endPoint = label.Hancock_Endpoint  + '/claim-assets?ProjectNumber='+claimId ;
        System.debug('endPoint=>'+endPoint);
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(25000);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
       // httpReq.setBody('{ "ProjectNumber": '+claimId+' }');
        httpRes = http.send(httpReq);
        System.debug('httpRes=>'+httpRes.getStatusCode());
        String jsonMap = httpRes.getBody();
        
        System.debug('jsonMap=>'+jsonMap);
        if(httpRes.getStatusCode() == 200) {
            response = jsonMap;
        }
        else {
          response = null;  
        }
        return response;
    }

    public static Blob getClaimAssetFile(String AssetId) {
        Blob response = null;
        list<String> claimIds = new list<String>();
        String endPoint = label.Hancock_Endpoint  + '/claim-asset?AssetId='+AssetId ;
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(25000);
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
        httpRes = http.send(httpReq);
        System.debug('httpRes=>'+httpRes.getStatusCode());
        Blob body = httpRes.getBodyAsBlob();
        
        if(httpRes.getStatusCode() == 200) {
            response = body;
        }
        else {
            response = null;  
        }
        return response;
    }

    
    public static Set<String> getAllClaims() {
        Set<String> claimIds = new Set<String>();
        String endPoint = label.Hancock_Endpoint  + '/claims' ;
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(25000);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
        httpRes = http.send(httpReq);
        System.debug('httpRes=>'+httpRes.getStatusCode());
        String jsonMap = httpRes.getBody();
        
        System.debug('jsonMap=>'+jsonMap);
        if(httpRes.getStatusCode() == 200){
            list<Object> objs =  (list<Object>)JSON.deserializeUntyped(jsonMap);
            for(Object obj: objs ) {
                Map<String,Object> mapOfClaim = (Map<String,Object>)obj;
                String ClaimId = String.valueOf( mapOfClaim.get('ClaimId') );
                claimIds.add(ClaimId);
            }
            
        }
        return claimIds;
        
        
    }
    
    @future(callout=true)
    public static void updateInspectionDateTime(String claimId,DateTime inspectionDateTime) { 
        
        String endPoint = label.Hancock_Endpoint  + '/claims-inspection-date/'+claimId ;
        System.debug('endPoint=>'+endPoint); 
        String prn_access_key_id = label.Hancock_prn_access_key_id;
        String prn_secret_access_key = label.Hancock_prn_secret_access_key;
       
        
        String inspectionDate  = '';
        String inspectionTime  = '';
        if( inspectionDateTime != null ) {
            inspectionDate  = inspectionDateTime.format('yyyy-MM-dd');
            inspectionTime  = inspectionDateTime.format('HH:mm');
        }
        
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('PATCH');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setTimeout(25000);
        
        httpReq.setHeader('prn_access_key_id', prn_access_key_id);
        httpReq.setHeader('prn_secret_access_key', prn_secret_access_key);
        httpReq.setBody('{ "inspectionDate": "'+inspectionDate+'", "InspectionTime": "'+inspectionTime+'" }');
        httpRes = http.send(httpReq);
        String jsonMap = httpRes.getBody();
        
       
        if(httpRes.getStatusCode() == 200){ 
            System.debug('success=>'+jsonMap);
        }
        
    }
    
    
    public static String getServiceType(String claimJobType) {
        Map<String,String> mapOfServices = new Map<String,String>();
        mapOfServices.put('Ladder Assist', '37');
        mapOfServices.put('Direct Inspect', '39');
        mapOfServices.put('Peer / Comp', '40');
        mapOfServices.put('Tarp removal Re-set - Original Tarp', '41');
        mapOfServices.put('Tarp removal Re-set - New Tarp', '41');
        mapOfServices.put('EMS Board/Tarp', '43');
        mapOfServices.put('Engineering Ladder Assist', '37');
        mapOfServices.put('Engineer Ladder Assist', '37');
        mapOfServices.put('Customer Direct - Roof Inspection', '37');
        mapOfServices.put('Roof Inspection Report', '129');
        
        if( mapofServices.containsKey(claimJobType) ) {
           return mapofServices.get(claimJobType);
        }
        
        
        return null;
        
        
    }
    
    public static String createClaimComments(String pNumber, String notes,String caseId) {
        
        Hancock_API_History__c history = new Hancock_API_History__c();
        history.Request_Name__c = 'createClaimComments';
        String historyResponse = '';
        String statusCode = '';
            String body = '{ "ProjectNumber": '+pNumber+', "commentText": "'+notes+'", "isSeenByOthers": 0 }';
        try {
            String endPoint = label.Hancock_Endpoint  + '/claim-comment' ;
            String prn_access_key_id = label.Hancock_prn_access_key_id;
            String prn_secret_access_key = label.Hancock_prn_secret_access_key;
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
            if(httpRes.getStatusCode() == 200 || httpRes.getStatusCode() == 201) {
                historyResponse = String.valueOf(httpRes.getStatusCode());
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
        
        return historyResponse;
        
    }
    
    
}