@RestResource(urlMapping='/AssignmentStatus/*')
global class XactStatusUpdate {
    
    @HttpPost
    global static void doPost() 
    {
        Map<String,String> paramsMap = RestContext.request.params;
        Map<String,String> getHeaders = RestContext.request.headers;
        String description = JSON.serialize(paramsMap);
        String body = RestContext.request.requestBody.toString();
        
        System.debug('getHeaders='+getHeaders);
        Boolean authenticated = true; //change to false
        /**
if( getHeaders.keySet().contains('Username') )
{
if( getHeaders.keySet().contains('Password') )
{
String UserName = getHeaders.get('Username');
String Password = getHeaders.get('Password');
String originalUserName = label.XactApiUserName;
String originalPassword = label.XactApiPassword;
if(UserName == originalUserName && Password == originalPassword )
{
authenticated = true;
}
else
{
authenticated = false;
}

}
else
{
RestContext.response.statuscode = 401;
return 'Password is missing';
}
}
else
{
RestContext.response.statuscode = 401;
return 'Credentials are missing';
}
**/
        Xact_API_History__c history = new Xact_API_History__c();
        history.Request_Name__c = 'XactStatusUpdate';
        
        history.Status__c = 'Sucess';
        if( body.length() < 50000 ) {
            history.API_Request__c = body;  
        }
        else {
            history.API_Request__c = body.substring(0, 50000);
        }
        try{
        	insert history;
        }catch(DMLException e){}
        if(authenticated)
        {
            Map<String,String> statusMapping = new Map<String,String>{'In Assignment Queue'=>'New','Delivered'=>'Contractor Accepted',  'Customer Contacted'=>'Customer Contacted' ,'Site Inspected'=>'Inspected',
                'Estimate Received'=>'Estimate in QA', 'Correction Received'=>'Estimate in QA',  'Canceled'=>'Closed' ,'Reassigned'=>'New','QA Rejected'=>'QA Rejected', 'QA Approved'=>'Estimate Approved',
                'Client Approved'=>'Estimate Approved' ,'Client Rejected'=>'QA Rejected','File Closed'=>'Closed','Job Started'=>'Job in Progress'};
                    XactAssignmentWrapper assignWrap  = XactXMLtoObject.xmlToJson(body); 
            String transactionId =  assignWrap.transactionId; 
            list<Case> cases = [SELECT Id, CaseNumber, MFN__c FROM Case WHERE MFN__c=:transactionId];
            if( cases.size()>0 )
            {
                if( assignWrap.claimStatus !=null )
                {
                    Case cs = cases[0];
                    String xactStatus = assignWrap.claimStatus; 
                    if( statusMapping.keySet().contains( xactStatus ) )
                    {
                        cs.PRN_Claim_Status__c = statusMapping.get(xactStatus); 
                        update cs;  
                    }else{
                        history.Case_Id__c = cs.Id;
                        history.Status__c = 'Error';
                        history.API_Response__c = 'Status mapping not found.';
                        try{
                            update history;
                        }catch(DMLException e){}
                    }
                    
                    RestContext.response.statuscode = 200;
                    RestContext.response.responsebody= Blob.valueOf( '<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>0</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );
                    
                }
                else
                {
                    RestContext.response.statuscode = 501;
                    RestContext.response.responsebody= Blob.valueOf( '<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>1</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );
                    
                }
                
                
            }
            else
            {
                RestContext.response.responsebody= Blob.valueOf( '<?xml version="1.0" encoding="UTF-8"?><XactAnalysisExportResponse><XactAnalysisExportResult><errorCode>1</errorCode><errorDescription/></XactAnalysisExportResult></XactAnalysisExportResponse>' );
                    RestContext.response.statuscode = 404;
            }
            
        }
    }
}