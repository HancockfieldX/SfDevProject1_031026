/**
* @File Name : IONAPIServiceExecute.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : February 19, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 19, 2025 |   | Initial Version
**/

public class IONAPIServiceExecute {
    
    @InvocableMethod(label='Dispatch to ION' description='Send API request to ION for a MRN record.')
    public static List<ResponseParams> dispatchForm(List<RequestParams> requestParamsList) {
        System.debug('RESULTT:: '+JSON.Serialize(requestParamsList));
        
        List<ResponseParams> response = new List<ResponseParams>();
        ResponseParams responseObject = new ResponseParams();
        
        if (requestParamsList.isEmpty()){
            throw new IllegalArgumentException('Request parameters cannot be empty.');
        }
        if (requestParamsList[0].ManagedRepairNetworkId == null || requestParamsList[0].Username == null) {
            throw new IllegalArgumentException('ManagedRepairNetworkId, Username, and FormType are required.');
        }
        
        List<ResponseParams> responses = new List<ResponseParams>();
        for (RequestParams req : requestParamsList) {
            responses.add(dispatch(req));
        }
        return responses;
    }
    
    private static ResponseParams dispatch(RequestParams requestParams) {
        System.debug('HId: '+requestParams.ManagedRepairNetworkId);
        //System.debug('HId2: '+createChildRecords(requestParams.ManagedRepairNetworkId));
        ResponseParams response = new ResponseParams();
        try {
            // Internal Callout to create Form Records
            String formResponseId = createChildRecords(requestParams.ManagedRepairNetworkId);
            System.debug('HId2: '+formResponseId);
            Map<String, Object> requestBody = buildRequestBody(requestParams, formResponseId);
            System.debug('DATAA: '+JSON.serialize(requestBody));
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:ION_API/api/1.1/data/dispatch'); 
            req.setMethod('POST');
            req.setHeader('Content-type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            System.debug('SUCCODE: '+res.getStatusCode());
            
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                UpdateOldFormStatusToVoided(res.getBody(), requestParams.ManagedRepairNetworkId);
                response.ResponseFromION = '<span style="background-color:#28a745; color:white; padding:5px 10px; border-radius:4px;">Tree Removal Form has been successfully dispatched.</span><br><br><b>Status:</b> Success<br>'+
                    '<b>Code:</b> '+res.getStatusCode()+'<br><b>Response:</b> '+res.getBody();          
            } else {
                DeleteFailedIONForm(requestParams.ManagedRepairNetworkId);
                response.ResponseFromION = '<span style="background-color:#dc3545; color:white; padding:5px 10px; border-radius:4px;">The tree removal dispatch has failed.</span><br><br><b>Status:</b> Failed<br>'+
                    '<b>Code:</b> '+res.getStatusCode()+'<br><b>Response:</b> '+res.getBody(); 
            }  
        } catch (Exception e) {
            response.ResponseFromION = '<span style="background-color:#dc3545; color:white; padding:5px 10px; border-radius:4px;">The tree removal dispatch has failed.</span><br><br><b>Status:</b> Execution Failed<br>'+
                '<br><b>Response:</b> '+e.getMessage();
            System.debug('Exception:*** ' + e.getMessage());
        }
        return response;
        //System.enqueueJob(new IONAPIServiceQueueable(requestParamsList[0].ManagedRepairNetworkId, requestParamsList[0].Username, requestParamsList[0].FormType));
    }
    
    
    public static void dispatchFormFromApex(Id managedRepairNetworkId, String username, String userIdOrGroupId) {
        RequestParams req = new RequestParams();
        req.ManagedRepairNetworkId = managedRepairNetworkId;
        req.Username = username;
        req.UserIdORGroupId = userIdOrGroupId;
        System.debug('Sid: '+managedRepairNetworkId+''+username+''+userIdOrGroupId);
        
        
        dispatch(req); 
    }
    
    
    private static Id createChildRecords(Id MRNId){
        HttpRequest req0 = new HttpRequest();
        req0.setEndpoint('callout:ION_Self_Callout/services/apexrest/IONFormCallout');
        req0.setHeader('Content-Type', 'application/json');
        req0.setMethod('POST');
        req0.setBody(JSON.serialize(new Map<String, String>{'MRNId' => MRNId}));
        
        Http http0 = new Http();
        HttpResponse res0 = http0.send(req0);
        
        if (res0.getStatusCode() == 200 || res0.getStatusCode() == 201) {
            return res0.getBody().replaceAll('"', '');
        } else {
            System.debug('TESTING:'+ res0.getStatusCode());
            System.debug('Response Body:' + res0.getBody());
            return null;
        }
    }
    
    private static Map<String, Object> buildRequestBody(RequestParams requestParams, Id formResponseId) {
        
        Form_Response__c formData = new Form_Response__c();
        ION_GlobalConfig__c config = ION_GlobalConfig__c.getInstance();
        
        List<Managed_Repair_Network__c> MRNRecord = [SELECT Id, TreeRemovalWorkAuthReceived__c, TreeRemoveCOSReceived__c, Special_Circumstances_Approval_Received__c, Claim__c,
                                                     Service_Provider__c, Service_Provider__r.Company_Name__c, Date_of_Loss__c, Policy_Number__c, Policyholder_Owner_Name__c, 
                                                     Policyholder_Phone__c, Policyholder_Point_of_Contact_Email__c, Street_Address__c,Service_Provider__r.Name, 
                                                     City__c, State__c, County__c, Zip_Code__c, Accounts__c, Accounts__r.Name
                                                     FROM Managed_Repair_Network__c
                                                     WHERE Id =: requestParams.ManagedRepairNetworkId LIMIT 1];
        List<ION_Form__c> IONForm = [SELECT Id FROM ION_Form__c WHERE Managed_Repair_Network__c =: requestParams.ManagedRepairNetworkId AND Service_Provider__c =: MRNRecord[0].Service_Provider__c
                                     AND Status__c = 'Submitted'
                                     ORDER BY CreatedDate Desc LIMIT 1];
        if(!IONForm.isEmpty()){
            List<Form_Response__c> formDispatch = [SELECT Id, Trees_on_Primary_Dwelling__c, Dwelling_Description__c, Tree_removal_description__c, Trees_already_removed__c, 
                                                   Is_mobile_home__c, Mobile_home_description__c, Any_special_circumstances__c, Circumstances_descritpion__c
                                                   FROM Form_Response__c WHERE ION_Form__c =: IONForm[0].Id ORDER BY CreatedDate Desc LIMIT 1];
            if(!formDispatch.isEmpty()){
                formData = formDispatch[0];
            } 
        }
        String formattedAddress = (
            (String.isNotBlank(MRNRecord[0].Street_Address__c) ? MRNRecord[0].Street_Address__c + ', ' : '') +
            (String.isNotBlank(MRNRecord[0].State__c) ? MRNRecord[0].State__c + ', ' : '') +
            (String.isNotBlank(MRNRecord[0].Zip_Code__c) ? MRNRecord[0].Zip_Code__c : '')).trim();
        if (formattedAddress.endsWith(', ')) {
            formattedAddress = formattedAddress.substring(0, formattedAddress.length() - 2);
        }
        Map<String, Object> requestBody = new Map<String, Object>{
            'formId' => config.Form_Id__c,
                requestParams.UserIdORGroupId == 'UserId' ? 'userId' : 'groupId' => requestParams.Username};
                    
                    List<Map<String, Object>> collectionData = new List<Map<String, Object>>{
                        createDataEntry('MRNId', requestParams.ManagedRepairNetworkId),
                            createDataEntry('FRId', formResponseId),
                            createDataEntry('haveWorkAuth', MRNRecord[0].TreeRemovalWorkAuthReceived__c),
                            createDataEntry('haveCOS', MRNRecord[0].TreeRemoveCOSReceived__c),
                            createDataEntry('haveApproval', MRNRecord[0].Special_Circumstances_Approval_Received__c),
                            createDataEntry('claimNum',MRNRecord[0].Claim__c),
                            createDataEntry('vendorName',MRNRecord[0].Service_Provider__r.Name != NULL ? MRNRecord[0].Service_Provider__r.Name : ''),
                            createDataEntry('insuredName',MRNRecord[0].Policyholder_Owner_Name__c != NULL ? MRNRecord[0].Policyholder_Owner_Name__c : ''),
                            createDataEntry('insuredPhone',MRNRecord[0].Policyholder_Phone__c != NULL ? MRNRecord[0].Policyholder_Phone__c : ''),
                            createDataEntry('lossLocation',formattedAddress != NULL ? formattedAddress : ''),
                            createDataEntry('addressCounty',MRNRecord[0].County__c != NULL ? MRNRecord[0].County__c : ''),
                            createDataEntry('noTreesInfo',formData.Dwelling_Description__c != NULL ? formData.Dwelling_Description__c : ''),
                            createDataEntry('refuseInfo',formData.Tree_removal_description__c != NULL ? formData.Tree_removal_description__c : ''),
                            createDataEntry('mobileHomeInfo',formData.Mobile_home_description__c != NULL ? formData.Mobile_home_description__c : ''),
                            createDataEntry('excessPriceInfo',formData.Circumstances_descritpion__c != NULL ? formData.Circumstances_descritpion__c : ''),
                            createDataEntry('zipcode',MRNRecord[0].Zip_Code__c != NULL ? MRNRecord[0].Zip_Code__c : '') 
                            };
                                if (MRNRecord[0].Date_of_Loss__c != NULL) {
                                    collectionData.add(createDataEntry('dateOfLoss', MRNRecord[0].Date_of_Loss__c));
                                }
        if (MRNRecord[0].Accounts__c != NULL) {
            collectionData.add(createDataEntry('insuranceCo',MRNRecord[0].Accounts__r.Name != NULL ? MRNRecord[0].Accounts__r.Name : ''));
        }if (MRNRecord[0].Policyholder_Point_of_Contact_Email__c != NULL) {
            collectionData.add(createDataEntry('insuredEmail', MRNRecord[0].Policyholder_Point_of_Contact_Email__c));
        }if(formData.Trees_on_Primary_Dwelling__c != NULL){
            collectionData.add(createDataEntry('treeOnDwelling',formData.Trees_on_Primary_Dwelling__c));
        }if(formData.Trees_already_removed__c != NULL){
            collectionData.add(createDataEntry('insuredRefuse',formData.Trees_already_removed__c));
        }if(formData.Is_mobile_home__c != NULL){
            collectionData.add(createDataEntry('mobileHome',formData.Is_mobile_home__c));
        }if(formData.Any_special_circumstances__c != NULL){
            collectionData.add(createDataEntry('excessPricing',formData.Any_special_circumstances__c));
        }
        requestBody.put('data', collectionData);
        return requestBody;
    }
    private static Map<String, Object> createDataEntry(String label, Object value) {
        return new Map<String, Object>{
            'label' => label,
                'answer' => value
                };
                    }
    
    private static void DeleteFailedIONForm(Id MRNId){
        List<ION_Form__c> IONForm = [SELECT Id FROM ION_Form__c WHERE Managed_Repair_Network__c =: MRNId ORDER BY CreatedDate Desc LIMIT 1];
        if(!IONForm.isEmpty()){
            DELETE IONForm[0];
        }
    }
    private static void UpdateOldFormStatusToVoided(String responseBody, Id MRNId){
        String IONFormRef = NULL;
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        if (responseMap != null && responseMap.containsKey('dataId')) {
            IONFormRef = (String) responseMap.get('dataId');
        }
        
        List<ION_Form__c> formsToVoid = [SELECT Id, Status__c FROM ION_Form__c WHERE Managed_Repair_Network__c = : MRNId AND Status__c = 'Dispatched' ORDER BY CreatedDate Desc OFFSET 1];
        if (!formsToVoid.isEmpty()) {
            for (ION_Form__c form : formsToVoid) {
                form.Status__c = 'Inactive';
            }
            update formsToVoid;
        }
        List<ION_Form__c> formRefUpdate = [SELECT Id, Form_Reference_Id__c FROM ION_Form__c WHERE Managed_Repair_Network__c = : MRNId AND Status__c = 'Dispatched' ORDER BY CreatedDate Desc LIMIT 1];
        if (!formRefUpdate.isEmpty()) {
            formRefUpdate[0].Form_Reference_Id__c = IONFormRef;
            update formRefUpdate[0]; 
        }
    }
    
    public class RequestParams {
        @InvocableVariable(label='MRN Id' required=true)
        public Id ManagedRepairNetworkId;
        
        @InvocableVariable(label='Username' required=true)
        public String Username;
        
        @InvocableVariable(label='UserIdORGroupId' required=true)
        public String UserIdORGroupId;        
    }
    
    public class ResponseParams {
        @InvocableVariable(label='Response')
        public String ResponseFromION;
    }
}