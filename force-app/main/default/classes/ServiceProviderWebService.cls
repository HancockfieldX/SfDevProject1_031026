@RestResource(urlMapping='/ServiceProviderWebService')
global class ServiceProviderWebService {
    Public Static String ServiceTypeAPIId = '';
    @HttpPost
    global static void doPost(){
        try{
            Map<String,String> paramsMap = RestContext.request.params;
            Map<String,String> getHeaders = RestContext.request.headers;
            String body = RestContext.request.requestBody.toString();
            Boolean authenticated = false; //change to false
            if( getHeaders.keySet().contains('Username') )
            {
                if( getHeaders.keySet().contains('Password') )
                {
                    String UserName = getHeaders.get('Username');
                    String Password = getHeaders.get('Password');
                    String originalUserName = label.ServiceProviderAPIUsername;
                    String originalPassword = label.ServiceProviderAPIPassword;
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
                    //RestContext.response.statuscode = 200;
                    RestContext.response.responsebody= Blob.valueOf('Password is missing');
                    //return 'Password is missing';
                    return;
                }
            }
            else
            {
                RestContext.response.statuscode = 401;   RestContext.response.responsebody= Blob.valueOf('Credentials are missing');   return;
                //return 'Credentials are missing';
            }
            
            if(authenticated == true && body != null && body != ''){
                Map<String,Object> mapOfResponse =  (Map<String,Object>) JSON.deserializeUntyped(body);
                String ZipCode = String.valueOf( mapOfResponse.get('ZipCode') );
                String ServiceType = String.valueOf( mapOfResponse.get('ServiceType') );
                String clientName = String.valueOf( mapOfResponse.get('ClientName') );

                String adjusterFirstName = String.valueOf( mapOfResponse.get('AdjusterFirstName') );
                String adjusterLastName = String.valueOf( mapOfResponse.get('AdjusterLastName') );
                String adjusterEmail = String.valueOf( mapOfResponse.get('AdjusterEmail') );
                String claimNumber = String.valueOf( mapOfResponse.get('ClaimNumber') );
                
                if(ZipCode!=null){
                    String resp = searchServiceProvider(ZipCode,ServiceType,clientName,adjusterFirstName,adjusterLastName,adjusterEmail,claimNumber);
                    RestContext.response.statuscode = 200;
                    RestContext.response.responsebody= Blob.valueOf(resp);
                    //updateServiceRequest(ServiceTypeAPIId,resp);
                    return;
                }
            }else{
                //updateServiceRequest(ServiceTypeAPIId,'Invalid Request');
                RestContext.response.statuscode = 401;  RestContext.response.responsebody= Blob.valueOf('Invalid Request');   return;
                //return 'Invalid Request';
            }
        }catch(Exception e){ //updateServiceRequest(ServiceTypeAPIId,'Invalid Request'); 
            RestContext.response.statuscode = 401; RestContext.response.responsebody= Blob.valueOf('Invalid Request');    return;
            //return 'Invalid Request';
        }
        //updateServiceRequest(ServiceTypeAPIId,'no result');
        RestContext.response.statuscode = 401; RestContext.response.responsebody= Blob.valueOf('no result');   return;
    }
    
    global static string searchServiceProvider(String zipCode, String serviceType,String clientName, String adjusterFirstName,String adjusterLastName,String adjusterEmail,String claimNumber){

        Boolean serviceTypeNotBlank = false;
        List<Service_Provider_Questionnaire__c> spList = new List<Service_Provider_Questionnaire__c>();
        List<Services_Provided_Mapping__mdt> spMapping = new List<Services_Provided_Mapping__mdt>();
        
        Map<String,String> reslist = new Map<String,String>();
        try{
            spList = [Select Id,Provider_Type__c,Service_Territory_Zip__c,Service_Territory_Zip2__c,Services_Performed__c,Profile__r.SPR_ServicesPerformed__c,Qualifed__c from Service_Provider_Questionnaire__c where Status__c = 'Active' AND Profile_Status__c = 'Compliant' limit 9999];
        }catch(QueryException e){}

        if(spList.size() > 0){
            Set<String> zipsList = new Set<String>();
            
            String IsCoverageAvailable = 'No';
            if(String.isNotBlank(serviceType)){
                serviceTypeNotBlank = true;
                spMapping = [SELECT Services_Provided__c FROM Services_Provided_Mapping__mdt WHERE Service_Type__c =:serviceType];
                IsCoverageAvailable = 'No';
            }else{
                IsCoverageAvailable = 'No';
                reslist.put('ALE',IsCoverageAvailable);
                reslist.put('Appraisal',IsCoverageAvailable);
                reslist.put('Building Consultant',IsCoverageAvailable);
                reslist.put('Contents',IsCoverageAvailable);
                reslist.put('EMS Mitigation Only',IsCoverageAvailable);
                reslist.put('Engineer',IsCoverageAvailable);
                reslist.put('Full Service GC',IsCoverageAvailable);
                reslist.put('Roofing',IsCoverageAvailable);
                reslist.put('Specialty Services',IsCoverageAvailable);
                reslist.put('Tarping',IsCoverageAvailable);
                reslist.put('Textile',IsCoverageAvailable);
            }

            for(Service_Provider_Questionnaire__c sp:spList){
                system.debug('sp>>>'+sp.Id);
                if(sp.Service_Territory_Zip__c != null && sp.Service_Territory_Zip__c != '' && sp.Provider_Type__c != null){
                    zipsList = new Set<String>();
                    zipsList = new Set<String>(sp.Service_Territory_Zip__c.split(','));
                    if(sp.Service_Territory_Zip2__c != null && sp.Service_Territory_Zip2__c != ''){
                        Set<String> zipsList2 = new Set<String>();
                        zipsList2 = new Set<String>(sp.Service_Territory_Zip2__c.split(','));
                        zipsList.addAll(zipsList2);
                    }
                    if(zipsList.contains(zipCode)){

                        if(serviceTypeNotBlank == true && reslist.containsKey(serviceType) == false)
                        {
                            if(serviceType == sp.Provider_Type__c)
                            {
                                if(clientName != null && clientName != '' ){//&& isQualified(sp.Qualifed__c,clientName)){
                                    system.debug('res1>>>'+sp.Id);
                                    reslist.put(sp.Provider_Type__c,'Yes');
                                    break;
                                }else if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName) == false){
                                	//reslist.put(sp.Provider_Type__c,'No');
                                }else{
                                    system.debug('res2>>>'+sp.Id);
                                	reslist.put(sp.Provider_Type__c,'Yes');
                                    break;
                                }
                            }
                            else{
                                
                                for(Services_Provided_Mapping__mdt spmObj:spMapping){
                                    //search in services performed of service provider
                                    if(sp.Services_Performed__c != null){
                                        String servicePerformed = String.valueOf(sp.Services_Performed__c);
                                        if(servicePerformed.contains(spmObj.Services_Provided__c)){
                                            if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName)){
                                                reslist.put(serviceType,'Yes');
                                                break;
                                            }else if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName) == false){
                                                //reslist.put(serviceType,'No');
                                            }else{
                                            	reslist.put(serviceType,'Yes');
                                                break;
                                            }
                                        }
                                    }
                                    //search in services performed of profile
                                    if(sp.Profile__r.SPR_ServicesPerformed__c != null){
                                        String sprServicePerformed = String.valueOf(sp.Profile__r.SPR_ServicesPerformed__c);
                                        if(sprServicePerformed.contains(spmObj.Services_Provided__c)){
                                            if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName)){
                                                reslist.put(serviceType,'Yes');
                                                break;
                                            }else if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName) == false){
                                                //reslist.put(serviceType,'No');
                                            }else{
                                            	reslist.put(serviceType,'Yes');
                                                break;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        else if(serviceType == null || serviceType == '')
                        {
                            if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName)){
                                reslist.put(sp.Provider_Type__c,'Yes');
                                break;
                            }else if(clientName != null && clientName != ''){// && isQualified(sp.Qualifed__c,clientName) == false){
                                //reslist.put(sp.Provider_Type__c,'No');
                            }else{
                            	reslist.put(sp.Provider_Type__c,'Yes');
                                break;
                            }
                        }
                    }else If(serviceType == 'ALE'){
                        reslist.put('ALE','Yes');
                        break;
                    }
                }
            }
            if(reslist.size() == 0){
                ServiceTypeAPIId = saveServiceRequest(ServiceType,ZipCode,clientName,adjusterFirstName,adjusterLastName,adjusterEmail,claimNumber,getHtmlRes(reslist,serviceType));
            }
            return getHtmlRes(reslist,serviceType);
        }
        return '';   
    }

    
    global static String getHtmlRes(Map<String,String> vallist,String sType){
        String res = '<table>';
            res += '<tbody>';
            res += '<tr>';
            res += '<td>Service</td>';
            res += '<td>Availablility</td>';
            res += '</tr>';
            //res += '<tr><td>ALE</td><td>Yes</td></tr>';
        if(vallist.size() > 0){
            for(String ser:vallist.keyset()){
                res += '<tr>';
                res += '<td>'+ser+'</td>';
                res += '<td>'+vallist.get(ser)+'</td>';
                res += '</tr>';
            }
        }else{
            res += '<tr><td>'+sType+'</td><td>No</td></tr>';
        }
        res += '</tbody>';
        res += '</table>';
        
        return res;
    }
    
    public static String saveServiceRequest(String ServiceType, String ZipCode, String cName,String adjusterFirstName,String adjusterLastName,String adjusterEmail,String claimNumber,String resp){
        Service_Type_API__c st = new Service_Type_API__c();
        try{
            st.Service_Type__c = ServiceType;
            st.ZipCode__c = ZipCode;
            st.Request_Date__c = system.now();
            st.Client_Name__c = cName;
            st.Response__c = resp;
            st.Adjuster_First_Name__c = adjusterFirstName;
            st.Adjuster_Last_Name__c = adjusterLastName;
            st.Adjuster_Email__c = adjusterEmail;
            st.Claim_Number__c = claimNumber;
            insert st;
            
            return st.Id;
        }catch(DMLException e){}
        return null;
    }
    
    public static boolean isQualified(String qualifiedValues,String clientName){
        if(qualifiedValues != null){
            Set<String> qualfiedVals = new Set<String>(qualifiedValues.split(';'));
            for(String val:qualfiedVals){
                if(val.contains(clientName)){
                    return true;
                }
            }
        }
        return false;
    }
    
    /*public static void updateServiceRequest(String stId,String Res){
        if(stId != null && stId != ''){
            Service_Type_API__c st = new Service_Type_API__c();
            try{
                st = [Select Id from Service_Type_API__c where Id = :stId limit 1];
            }catch(QueryException e){}
            try{
                st.Response__c = Res;
                update st;
            }catch(DMLException e){}
        }
    }*/
}