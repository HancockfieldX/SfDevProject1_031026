public class SymbilityWebServiceHelper {
    
    @future (callout=true)
    public static void createCase(String assignId,String parentId,String claimId, String SymbilityAccountId, String SymbilityAccountName)
    {
        List<Hancock_API_History__c> logAPIResponseList = new List<Hancock_API_History__c> ();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Id enggRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        list<Account> accounts = [SELECT id,Name FROM Account WHERE Name = 'Swyfft' LIMIT 1];
        list<Account> otherAccount = [SELECT id,Name FROM Account WHERE Name = 'Other' LIMIT 1];
        String sym_AccountId= getAccountId(SymbilityAccountId);
        String token = getToken();
        System.debug('1st TOKEN:: '+token);
        String SymbilityEndPoint = Label.SymbilityEndPoint;
        String Security_First_Id = label.Security_First_Id;
        String Openly_AccountId = label.Openly_AccountId;
        String assignment_companyName = '';String parent_companyName = '';String description = '';
        String assignment_Name = '';String parent_Name = '';String parent_FriendlyName = '';
        String parent_AssignedByCompanyName = '';
        // creating a map for service providers so that can be automatically filled
        Map<String,Service_Provider_Questionnaire__c>  mapOfService = new Map<String,Service_Provider_Questionnaire__c>();
        list<Service_Provider_Questionnaire__c> services = [SELECT Id,Name, Symbility_ID__c,Company_Name__c  FROM Service_Provider_Questionnaire__c];
        for(Service_Provider_Questionnaire__c  service:services)
        {
            mapOfService.put(service.Symbility_ID__c,service); 
        }
        
        //making callout for assignment
        String url = SymbilityEndPoint +'claims/'+claimId + '/assignments/' + assignId;
        System.debug('1st URL:: '+url);
        String respons = CallSymbilityAPI.callGet(url, token);
        description = description + respons;
        String trimmedResponse = respons.length() > 131072 ? respons.substring(0, 131072) : respons;
        logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse, API_Request__c = url));
        System.debug('respons121:::: '+respons);
        Map<String,Object> assigment_response = (Map<String,Object>)JSON.deserializeUntyped(respons);
        assignment_Name  = String.valueOf( assigment_response.get('Name') );
        if(  assigment_response.get('Assignee') != null )
        {
            Map<String,Object> assignee = (Map<String,Object>)assigment_response.get('Assignee');
            assignment_companyName  = String.valueOf( assignee.get('CompanyName') );
        }
        if(  assigment_response.get('AssignedBy') != null )
        {
            Map<String,Object> assignee = (Map<String,Object>)assigment_response.get('AssignedBy');
            parent_companyName  = String.valueOf( assignee.get('CompanyName') );
        }
        if(parentId != null && parentId != '0')
        {
            String parenturl = SymbilityEndPoint +'claims/'+claimId + '/assignments/' + parentId;
            String respons1 = CallSymbilityAPI.callGet(parenturl, token);
            String trimmedResponse2 = respons1.length() > 131072 ? respons1.substring(0, 131072) : respons1;
            logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse2, API_Request__c = parenturl));
            System.debug('respons1'+respons1);
            if( respons1 != 'sorry error'  )
            {
                Map<String,Object> parent_response = (Map<String,Object>)JSON.deserializeUntyped(respons1);
                parent_Name  = String.valueOf( parent_response.get('Name') );
                parent_FriendlyName  = String.valueOf( parent_response.get('FriendlyName') );
                if(  parent_response.get('AssignedBy') != null )
                {
                    Map<String,Object> assignee = (Map<String,Object>)parent_response.get('AssignedBy');
                    parent_AssignedByCompanyName  = String.valueOf( assignee.get('CompanyName') );
                }
            }
            
        }
        
        if( assignment_companyName == 'Preferred Repair Network, LLC' ||  parent_companyName == 'Preferred Repair Network, LLC'  )
        {
            
            Boolean isparent = checkForParent( assignment_Name, parent_FriendlyName);
            System.debug('parentId='+ parentId);
            if( isparent)
            {
                String mfn = claimId+parentId;
                list<Case> parentCases = [SELECT id,Claim_Job_type__c,Symbility_Assignment_Note__c FROM Case WHERE  MFN__c=:mfn];
                System.debug('parentCases='+ parentCases);
                if(parentCases.size()>0)
                {
                    Case parentCase = parentCases[0]; 
                    if(assignment_Name == 'Engineer' || assignment_Name == 'Appraisal')
                    { 
                        parentCase.RecordTypeId =  enggRecordTypeId;
                        parentCase.Insurance_Carrier__c = 'Swyfft';
                        /*if(accounts.size()>0)
                        {
                            parentCase.AccountId = accounts[0].Id;
                        }*/
                        if(sym_AccountId != NULL && sym_AccountId != ''){
                            parentCase.AccountId = sym_AccountId;
                        }else{
                            parentCase.AccountId = otherAccount[0].Id;
                            parentCase.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                        }
                        
                    }
                    else
                    {
                        parentCase.RecordTypeId =  mrnRecordTypeId;
                        if(sym_AccountId != NULL && sym_AccountId != ''){
                            parentCase.AccountId = sym_AccountId;
                        }else{
                            parentCase.AccountId = otherAccount[0].Id;
                            parentCase.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                        }
                        if( assignment_companyName == 'Preferred Repair Network, LLC' )
                        {
                            if( assigment_response.get('AssignmentSentDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                                parentCase.Created_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                            if( assigment_response.get('AssignmentReceivedDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                                parentCase.PRN_Accepted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                        }else
                        {
                            if( assigment_response.get('AssignmentSentDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                                parentCase.Contractor_Assignment_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                            if( assigment_response.get('AssignmentReceivedDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                                parentCase.Date_and_Time_Vendor_Accepted__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                        }
                        if( assigment_response.get('InspectionScheduledDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionScheduledDate') +'Z').replaceAll('/','-');
                            parentCase.Scheduled_Inspection_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionScheduledUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionScheduledUserDate') +'Z').replaceAll('/','-');
                            parentCase.InspectionScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionAppointmentDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionAppointmentDate') +'Z').replaceAll('/','-');
                            parentCase.Date_and_Time_of_Inspection__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionPerformedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionPerformedDate') +'Z').replaceAll('/','-');
                            parentCase.Date_Inspected__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionPerformedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionPerformedUserDate') +'Z').replaceAll('/','-');
                            parentCase.InspectionPerformedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkStartedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkStartedDate') +'Z').replaceAll('/','-');
                            parentCase.MitigationWorkStartedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkStartedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkStartedUserDate') +'Z').replaceAll('/','-');
                            parentCase.MitigationWorkStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedDate') +'Z').replaceAll('/','-');
                            parentCase.MitigationWorkCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkCompletedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedUserDate') +'Z').replaceAll('/','-');
                            parentCase.MitigationWorkCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        
                        if( assigment_response.get('EstimateCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('EstimateCompletedDate') +'Z').replaceAll('/','-');
                            parentCase.QA_Review_Completion__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }               
                        
                        if( assigment_response.get('JobScheduledUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobScheduledUserDate') +'Z').replaceAll('/','-');
                            parentCase.JobScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobNotSoldDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobNotSoldDate') +'Z').replaceAll('/','-');
                            parentCase.Job_Not_Sold_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobStartedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobStartedDate') +'Z').replaceAll('/','-');
                            parentCase.Job_Started_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobStartedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobStartedUserDate') +'Z').replaceAll('/','-');
                            parentCase.JobStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobCompletedDate') +'Z').replaceAll('/','-');
                            parentCase.Job_Completed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobCompletedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobCompletedUserDate') +'Z').replaceAll('/','-');
                            parentCase.JobCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobScheduledJobStartDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobScheduledJobStartDate') +'Z').replaceAll('/','-');
                            parentCase.JobScheduledJobStartDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobScheduledJobCompleteDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobScheduledJobCompleteDate') +'Z').replaceAll('/','-');
                            parentCase.JobScheduledJobCompleteDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentCompletedDate') +'Z').replaceAll('/','-');
                            parentCase.AssignmentCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentCancelledDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentCancelledDate') +'Z').replaceAll('/','-');
                            parentCase.Date_and_Time_Cancelled__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentReopenedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentReopenedDate') +'Z').replaceAll('/','-');
                            parentCase.AssignmentReopenedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InsuredContactedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InsuredContactedDate') +'Z').replaceAll('/','-');
                            parentCase.Insured_Contacted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('EstimateReadyForReviewDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('EstimateReadyForReviewDate') +'Z').replaceAll('/','-');
                            parentCase.Estimate_Ready_For_Review_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        } 
                        if( assigment_response.get('CustomFields') != null)
                        {
                            List<Object> customFields = (List<Object>) assigment_response.get('CustomFields');
                            List<Map<String, Object>> myMaps = new List<Map<String, Object>>();
                            for (Object obj : customFields) {
                                myMaps.add((Map<String, Object>)obj);
                                Map<String, Object> mymap = (Map<String, Object>)obj;
                                if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && (mymap.get('Name') == 'To Be Answered: Question 1' || mymap.get('Name') == 'To Be Answered: Question 4')){
                                    parentCase.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Description of Loss/Area(s) Impacted'){
                                    parentCase.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Budget'){
                                    parentCase.Is_there_a_pre_approved_budget__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                                    parentCase.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'ROM'){
                                    parentCase.ROM__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Mitigation Estimate'){
                                    parentCase.Mitigation_Estimate__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Photographs'){
                                    parentCase.Photographs__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Drying Logs'){
                                    parentCase.Drying_Logs__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Negotiate Settlement'){
                                    parentCase.Negotiate_Settlement__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                                    parentCase.Symbility_Assignment_Note__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Assignment Instructions'){
                                    parentCase.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                                }
                            }
                        }
                    }
					
                    if( parent_FriendlyName!= null && parent_FriendlyName.containsIgnoreCase('Engineer') ) {
                            parentCase.RecordTypeId =  enggRecordTypeId;
                     }
                    
                    /*if( parent_companyName == 'Security First' || ( parent_companyName == 'Preferred Repair Network, LLC' && parent_AssignedByCompanyName == 'Security First' )  ) {
                        parentCase.AccountId = Security_First_Id;
                        if( parent_FriendlyName!= null && parent_FriendlyName.containsIgnoreCase('Engineer') ) {
                            parentCase.RecordTypeId =  enggRecordTypeId;
                        }
                    }
                    else if(  ( parent_companyName != null && parent_companyName.containsIgnoreCase('Openly') ) || 
                            (  parent_companyName == 'Preferred Repair Network, LLC' &&  parent_AssignedByCompanyName != null && parent_AssignedByCompanyName.containsIgnoreCase('Openly') )  ) {
                        parentCase.AccountId = Openly_AccountId;
                    }*/
                    
                    if(sym_AccountId != NULL && sym_AccountId != ''){
                        parentCase.AccountId = sym_AccountId;
                    }else{
                        parentCase.AccountId = otherAccount[0].Id;
                        parentCase.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                    }
                    
                    
                    
                    parentCase.Symbility_Claim_Id__c = claimId;
                    parentCase.Symbility_Assignment_Id__c = assignId;
                    parentCase.MFN__c = claimId+assignId;
                    parentCase.Symbility_ParentAssignmentID__c = parentId;
                    parentCase.Symbility_Claim_Job_type__c = String.valueOf( assigment_response.get('Name') );
                    parentCase.Symbility_Assignment_Status__c = String.valueOf( assigment_response.get('Status') );
                    String Notes = String.valueOf( assigment_response.get('Notes') );
                    if( Notes != null && Notes  != parentCase.Symbility_Assignment_Note__c ) {
                        if( parentCase.Symbility_Assignment_Note__c == null ) {
                            parentCase.Symbility_Assignment_Note__c = '';
                        }
                        parentCase.Symbility_Assignment_Note__c = parentCase.Symbility_Assignment_Note__c + ' ' + Notes;
                    }
                    //parentCase.Symbility_Assignment_Note__c = String.valueOf( assigment_response.get('Notes') );
                    if( parentCase.Symbility_Claim_Job_type__c == 'Water Mitigation') {  parentCase.Claim_Job_type__c = 'EMS Water';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Fire Mitigation') {  parentCase.Claim_Job_type__c = 'EMS Water';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Roof Response') {  parentCase.Claim_Job_type__c = 'EMS Water';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Tree Removal') {  parentCase.Claim_Job_type__c = 'Tree Removal';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Tarping/Board Up') {  parentCase.Claim_Job_type__c = 'EMS Board/Tarp';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Tarping') {  parentCase.Claim_Job_type__c = 'EMS Board/Tarp';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Rebuild Estimate') {  parentCase.Claim_Job_type__c = 'Default';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Fire Restoration') {  parentCase.Claim_Job_type__c = 'EMS Fire';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Temporary Hotel') {  parentCase.Claim_Job_type__c = 'ALE';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'HVAC Inspection') {  parentCase.Claim_Job_type__c = 'HVAC';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Mold Remediation') {  parentCase.Claim_Job_type__c = 'Mold Remediation';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Restoration') {  parentCase.Claim_Job_type__c = 'General Contractor';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Appraisal') {  parentCase.Claim_Job_type__c = 'Appraisal';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'Pack Out/Pack Back') {  parentCase.Claim_Job_type__c = 'Packout/Cleaning';   }
                    if( parentCase.Symbility_Claim_Job_type__c == 'EMS Biohazard') {  parentCase.Claim_Job_type__c = 'EMS Biohazard';   }
                    if( parentCase.Claim_Job_type__c == '' || parentCase.Claim_Job_type__c == null) {  parentCase.Claim_Job_type__c = 'Default';   }
                    
                   
                    
                    
                    if( parent_companyName == 'Security First'   || ( parent_companyName == 'Preferred Repair Network, LLC' && parent_AssignedByCompanyName == 'Security First' ) ) {
                        
                        parentCase.Symbility_Claim_Job_type__c = String.valueOf( assigment_response.get('FriendlyName') );
                        
                        if( parentCase.Symbility_Claim_Job_type__c == 'Board Up and Site Securing CAT') {  parentCase.Claim_Job_type__c = 'Tree Removal';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Contents CAT') {  parentCase.Claim_Job_type__c = 'Packout/Cleaning';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Inspection Roofing CAT') {  parentCase.Claim_Job_type__c = 'Inspection Only';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Loss of Use CAT') {  parentCase.Claim_Job_type__c = 'ALE';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Mold Engineers CAT') {  parentCase.Claim_Job_type__c = 'Engineering';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Mold Remediation CAT') {  parentCase.Claim_Job_type__c = 'Mold Remediation';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Roof Engineers CAT') {  parentCase.Claim_Job_type__c = 'Engineering';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Roof Tarping and Securing CAT' || parentCase.Symbility_Claim_Job_type__c == 'Roof Inspection and/or Tarping CAT') {  parentCase.Claim_Job_type__c = 'EMS Board/Tarp';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Roofing CAT') {  parentCase.Claim_Job_type__c = 'Managed Repair'; parentCase.Claim_Subcategory_Job_Type__c = 'Roofing';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Structural Engineers CAT') {  parentCase.Claim_Job_type__c = 'Engineering';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Tree Mitigation CAT') {  parentCase.Claim_Job_type__c = 'Tree Removal';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Water Mitigation CAT') {  parentCase.Claim_Job_type__c = 'Water EMS';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Appraisal') {  parentCase.Claim_Job_type__c = 'Appraisal';   }
                        if( parentCase.Symbility_Claim_Job_type__c == 'Pack Out/Pack Back') {  parentCase.Claim_Job_type__c = 'Packout/Cleaning';   }
                    	if( parentCase.Symbility_Claim_Job_type__c == 'EMS Biohazard') {  parentCase.Claim_Job_type__c = 'EMS Biohazard';   }
                        if( parentCase.Claim_Job_type__c == '' || parentCase.Claim_Job_type__c == null) {  parentCase.Claim_Job_type__c = 'Default';   }
                    }
                    
                    
                    if( assigment_response.get('Status') == 'AssignmentSent' )
                    {
                        parentCase.PRN_Claim_Status__c = 'New';
                    }
                    if( assigment_response.get('Status') == 'AssignmentRecieved' )
                    {
                        parentCase.PRN_Claim_Status__c = 'Contractor Accepted';
                    }
                    
                    
                    if(assigment_response.get('Assignee') != null && parentCase.Symbility_ParentAssignmentID__c != '0' &&  parentCase.Symbility_ParentAssignmentID__c != null)
                    {
                        Map<String,Object> mapOfAssignee =  (Map<String,Object>) assigment_response.get('Assignee');
                        parentCase.Symbility_Assignee_CompanyId__c = String.valueOf( mapOfAssignee.get('CompanyID') );
                        parentCase.Symbility_Account_Contact_First_Name__c = String.valueOf( mapOfAssignee.get('ContactFirstName') );
                        parentCase.Symbility_Account_Contact_Last_Name__c = String.valueOf( mapOfAssignee.get('ContactLastName') );
                        parentCase.symbility_account_contact_phone_number__c = String.valueOf( mapOfAssignee.get('Phone') );
                        parentCase.symbility_account_contact_mobile_number__c = String.valueOf( mapOfAssignee.get('MobilePhone') );
                        parentCase.symbility_account_contact_email__c = String.valueOf( mapOfAssignee.get('Email') );
                        String companyid = String.valueOf( mapOfAssignee.get('CompanyID') );
                        if(mapOfService.keySet().contains(companyid))
                        {
                            Service_Provider_Questionnaire__c  service = mapOfService.get(companyid);
                            parentCase.Service_Provider__c = service.Id;
                            parentCase.Contractor__c = service.Name;
                        }
                    }
                    
                    
                    String claimUrl =     SymbilityEndPoint +'claims/'+claimId;  
                    String respons2 = CallSymbilityAPI.callGet(claimUrl, token);
                    String trimmedResponse3 = respons2.length() > 131072 ? respons2.substring(0, 131072) : respons2;
                    logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse3, API_Request__c = claimUrl));
                    description = description + respons2;
                    Map<String,Object> claimResponse = (Map<String,Object>)JSON.deserializeUntyped(respons2);
                    
                    if( claimResponse.get('ClosedDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('ClosedDate') +'Z').replaceAll('/','-');
                        parentCase.Symbility_Claim_Closed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( claimResponse.get('CreationDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('CreationDate') +'Z').replaceAll('/','-');
                        parentCase.Symbility_Claim_Creation_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    
                    parentCase.Symbility_Claim_Status__c = String.valueOf(claimResponse.get('Status'));
                    if( claimResponse.get('LossDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('LossDate') +'Z').replaceAll('/','-');
                        parentCase.Date_of_Loss__c = Date.valueOf( dt.replaceAll('T',' ')); 
                    }
                    if(parentCase.RecordTypeId ==  enggRecordTypeId)
                    {
                        parentCase.Claim_Number__c = String.valueOf(claimResponse.get('Number'));  
                    }else
                    {
                        parentCase.Claim__c =  String.valueOf(claimResponse.get('Number'));
                    }
                    
                   if(String.valueOf(claimResponse.get('LossType')) == 'Break-In') { parentCase.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Deodorization') { parentCase.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Fire Damage') { parentCase.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Puff Back') { parentCase.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Sewer BackUp') { parentCase.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Smoke Damage') { parentCase.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Soot Damage') { parentCase.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Storm Damage') { parentCase.Type_of_Loss__c = 'Wind'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Vandalism') { parentCase.Type_of_Loss__c = 'Vandalism'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Water Damage') { parentCase.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Windstorm Damage') { parentCase.Type_of_Loss__c = 'Hurricane'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'WINDSTORM') { parentCase.Type_of_Loss__c = 'Hurricane'; }
                    else { parentCase.Type_of_Loss__c = 'Other'; }
                    
                    parentCase.CAT_CODE__C = String.valueOf(claimResponse.get('CatastropheNumber'));
                    parentCase.Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName')) +' '+String.valueOf(claimResponse.get('InsuredLastName'));
                    parentCase.Secondary_Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName2')) +' '+String.valueOf(claimResponse.get('InsuredLastName2'));
                    parentCase.Policyholder_Phone__c = String.valueOf(claimResponse.get('InsuredHomePhone'));
                    parentCase.Policyholder_Mobile_Phone__c = String.valueOf(claimResponse.get('InsuredMobilePhone'));
                    parentCase.Policyholder_Point_of_Contact_Email__c = String.valueOf(claimResponse.get('InsuredEmail'));
                    
                    
                    
                    
                    Map<String,Object> insuredContactResponse = (Map<String,Object>)claimResponse.get('InsuredContact');           
                    if( insuredContactResponse != null )
                    {
                        if(insuredContactResponse.keySet().contains('User') )
                        {
                            Map<String,Object> userResponse = (Map<String,Object>)insuredContactResponse.get('User');
                            if( userResponse != null  )
                            {
                                String Adjuster_Name = '';  
                                if( userResponse.get('FirstName')!=null  )  
                                {   
                                    Adjuster_Name = String.valueOf(userResponse.get('FirstName')) +' '; 
                                }   
                                if( userResponse.get('LastName')!=null  )   
                                {   
                                    Adjuster_Name = Adjuster_Name + String.valueOf(userResponse.get('LastName'));   
                                }   
                                parentCase.Adjuster_Name__c = Adjuster_Name;
                                //parentCase.Adjuster_Name__c = String.valueOf(userResponse.get('FirstName')) +' '+ String.valueOf(userResponse.get('LastName'));
                                parentCase.Adjuster_Phone__c = String.valueOf(  userResponse.get('Phone') );
                                parentCase.Adjuster_Email__c = String.valueOf(  userResponse.get('Email') );
                            }
                            
                        }
                        
                    }
                    
                    if( claimResponse.get('LossAddress') != null )
                    {
                        Map<String,Object> lossAddress = (Map<String,Object>)claimResponse.get('LossAddress');
                        
                        parentCase.Street_Address__c = String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) ;
                        parentCase.City__c = String.valueOf(lossAddress.get('City'));
                        parentCase.State__c = String.valueOf(lossAddress.get('State'));
                        parentCase.Zip_code__c = String.valueOf(lossAddress.get('ZipCode'));
                        
                        String address =  String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) + ' ' ;
                        address = address +  String.valueOf(  lossAddress.get('City') )+ ' '+String.valueOf(  lossAddress.get('State') ) + ' ';
                        address = address +  String.valueOf(  lossAddress.get('Country') )+ ', '+String.valueOf(  lossAddress.get('ZipCode') );
                        parentCase.Loss_Address__c = address;
                    }
                    else if(  claimResponse.get('InsuredAddress') != null ) {
                         Map<String,Object> addressResponse = (Map<String,Object>)claimResponse.get('InsuredAddress');
                        
                        parentCase.Street_Address__c = String.valueOf(  addressResponse.get('Line1') ) + ' '+String.valueOf(  addressResponse.get('Line2') ) ;
                        parentCase.City__c = String.valueOf(addressResponse.get('City'));
                        parentCase.State__c = String.valueOf(addressResponse.get('State'));
                        parentCase.Zip_code__c = String.valueOf(addressResponse.get('ZipCode'));
                        
                    }
                    parentCase.Loss_Address__c = String.valueOf(claimResponse.get('LossAddress'));
                    parentCase.Details_of_loss__c = String.valueOf(claimResponse.get('Cause'));
                    parentCase.Description_of_Loss_Area_s_Impacted__c = String.valueOf(claimResponse.get('Cause'));
                    parentCase.Policy_Number__c = String.valueOf(claimResponse.get('PolicyNumber'));
                    if(claimResponse.get('Type') !=null)
                    {
                        list<Object> types = (list<Object>) claimResponse.get('Type') ;
                        if( types.size()>0 )
                        {
                            parentCase.Policy_Type__c = String.valueOf(types[0]);
                        }
                    }
                    
                    if( claimResponse.get('PolicyStartDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('PolicyStartDate') +'Z').replaceAll('/','-');
                        parentCase.Effective_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                    }
                    if( claimResponse.get('PolicyEndDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('PolicyEndDate') +'Z').replaceAll('/','-');
                        parentCase.Expiration_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                    }
                    parentCase.Deductible_Amount__c = Double.valueOf(claimResponse.get('FlatDeductible'));
                    
                    
                    parentCase.Assignment_Updated__c  =  DateTime.now();
                    parentCase.Case_Origins__c = 'Symbility API';
                    //parentCase.Description = description;
                    update parentCase;
                }
                else
                {
                    Case cs = new Case();
                    if(assignment_Name == 'Engineer')
                    {
                        cs.RecordTypeId =  enggRecordTypeId;
                        cs.Insurance_Carrier__c = 'Swyfft';
                        /*if(accounts.size()>0)
                        {
                            cs.AccountId = accounts[0].Id;
                        }*/
                        if(sym_AccountId != NULL && sym_AccountId != ''){
                            cs.AccountId = sym_AccountId;
                        }else{
                            cs.AccountId = otherAccount[0].Id;
                            cs.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                        }
                    }
                    else
                    {
                        cs.RecordTypeId =  mrnRecordTypeId;
                        if( assignment_companyName == 'Preferred Repair Network, LLC' )
                        {
                            if( assigment_response.get('AssignmentSentDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                                cs.Created_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                            if( assigment_response.get('AssignmentReceivedDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                                cs.PRN_Accepted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                        }else
                        {
                            if( assigment_response.get('AssignmentSentDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                                cs.Contractor_Assignment_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                            if( assigment_response.get('AssignmentReceivedDate') != null  )
                            {
                                String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                                cs.Date_and_Time_Vendor_Accepted__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                            }
                        }
                        
                        
                        if( assigment_response.get('InspectionScheduledDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionScheduledDate') +'Z').replaceAll('/','-');
                            cs.Scheduled_Inspection_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionScheduledUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionScheduledUserDate') +'Z').replaceAll('/','-');
                            cs.InspectionScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionAppointmentDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionAppointmentDate') +'Z').replaceAll('/','-');
                            cs.Date_and_Time_of_Inspection__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionPerformedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionPerformedDate') +'Z').replaceAll('/','-');
                            cs.Date_Inspected__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InspectionPerformedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InspectionPerformedUserDate') +'Z').replaceAll('/','-');
                            cs.InspectionPerformedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkStartedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkStartedDate') +'Z').replaceAll('/','-');
                            cs.MitigationWorkStartedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkStartedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkStartedUserDate') +'Z').replaceAll('/','-');
                            cs.MitigationWorkStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedDate') +'Z').replaceAll('/','-');
                            cs.MitigationWorkCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('MitigationWorkCompletedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedUserDate') +'Z').replaceAll('/','-');
                            cs.MitigationWorkCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        
                        if( assigment_response.get('EstimateCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('EstimateCompletedDate') +'Z').replaceAll('/','-');
                            cs.QA_Review_Completion__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }               
                        
                        if( assigment_response.get('JobScheduledUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobScheduledUserDate') +'Z').replaceAll('/','-');
                            cs.JobScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobNotSoldDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobNotSoldDate') +'Z').replaceAll('/','-');
                            cs.Job_Not_Sold_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobStartedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobStartedDate') +'Z').replaceAll('/','-');
                            cs.Job_Started_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobStartedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobStartedUserDate') +'Z').replaceAll('/','-');
                            cs.JobStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobCompletedDate') +'Z').replaceAll('/','-');
                            cs.Job_Completed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobCompletedUserDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobCompletedUserDate') +'Z').replaceAll('/','-');
                            cs.JobCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobScheduledJobStartDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobScheduledJobStartDate') +'Z').replaceAll('/','-');
                            cs.JobScheduledJobStartDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('JobScheduledJobCompleteDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('JobScheduledJobCompleteDate') +'Z').replaceAll('/','-');
                            cs.JobScheduledJobCompleteDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentCompletedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentCompletedDate') +'Z').replaceAll('/','-');
                            cs.AssignmentCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentCancelledDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentCancelledDate') +'Z').replaceAll('/','-');
                            cs.Date_and_Time_Cancelled__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentReopenedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentReopenedDate') +'Z').replaceAll('/','-');
                            cs.AssignmentReopenedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('InsuredContactedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('InsuredContactedDate') +'Z').replaceAll('/','-');
                            cs.Insured_Contacted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('EstimateReadyForReviewDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('EstimateReadyForReviewDate') +'Z').replaceAll('/','-');
                            cs.Estimate_Ready_For_Review_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('CustomFields') != null)
                        {
                            List<Object> customFields = (List<Object>) assigment_response.get('CustomFields');
                            List<Map<String, Object>> myMaps = new List<Map<String, Object>>();
                            for (Object obj : customFields) {
                                myMaps.add((Map<String, Object>)obj);
                                Map<String, Object> mymap = (Map<String, Object>)obj;
                                if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && (mymap.get('Name') == 'To Be Answered: Question 1' || mymap.get('Name') == 'To Be Answered: Question 4')){
                                    cs.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Description of Loss/Area(s) Impacted'){
                                    cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Budget'){
                                    cs.Is_there_a_pre_approved_budget__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                                    cs.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'ROM'){
                                    cs.ROM__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Mitigation Estimate'){
                                    cs.Mitigation_Estimate__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Photographs'){
                                    cs.Photographs__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Drying Logs'){
                                    cs.Drying_Logs__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Negotiate Settlement'){
                                    cs.Negotiate_Settlement__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                                    cs.Symbility_Assignment_Note__c = String.valueOf(mymap.get('Value'));
                                }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Assignment Instructions'){
                                    cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                                }
                            }
                        }
                    }
                    
                    if( parent_FriendlyName!= null && parent_FriendlyName.containsIgnoreCase('Engineer') ) {
                        cs.RecordTypeId =  enggRecordTypeId;
                    }
                    
                    /*if( parent_companyName == 'Security First'    || ( parent_companyName == 'Preferred Repair Network, LLC' && parent_AssignedByCompanyName == 'Security First' )   ) {
                        cs.AccountId = Security_First_Id;
                        if( parent_FriendlyName!= null && parent_FriendlyName.containsIgnoreCase('Engineer') ) {
                            cs.RecordTypeId =  enggRecordTypeId;
                        }
                    }
                    else if(  parent_companyName != null && parent_companyName.containsIgnoreCase('Openly')  || 
                            (  parent_companyName == 'Preferred Repair Network, LLC' &&  parent_AssignedByCompanyName != null && parent_AssignedByCompanyName.containsIgnoreCase('Openly') ) ) {
                        cs.AccountId = Openly_AccountId;
                    }*/
                    
                    if(sym_AccountId != NULL && sym_AccountId != ''){
                        cs.AccountId = sym_AccountId;
                    }else{
                        cs.AccountId = otherAccount[0].Id;
                        cs.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                    }
                    
                    cs.Symbility_Claim_Id__c = claimId;
                    cs.Symbility_Assignment_Id__c = assignId;
                    cs.MFN__c = claimId+assignId;
                    cs.Case_Origins__c = 'Symbility API';
                    cs.Symbility_ParentAssignmentID__c = parentId;
                    cs.Symbility_Claim_Job_type__c = String.valueOf( assigment_response.get('Name') );
                    cs.Symbility_Assignment_Status__c = String.valueOf( assigment_response.get('Status') );
                    cs.Symbility_Assignment_Note__c = String.valueOf( assigment_response.get('Notes') );
                    
                    
                    if( cs.Symbility_Claim_Job_type__c == 'Water Mitigation') {  cs.Claim_Job_type__c = 'EMS Water';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Fire Mitigation') {  cs.Claim_Job_type__c = 'EMS Water';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Roof Response') {  cs.Claim_Job_type__c = 'EMS Water';   } 
                    if( cs.Symbility_Claim_Job_type__c == 'Tree Removal') {  cs.Claim_Job_type__c = 'Tree Removal';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Tarping/Board Up') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Tarping') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Rebuild Estimate') {  cs.Claim_Job_type__c = 'Default';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Fire Restoration') {  cs.Claim_Job_type__c = 'EMS Fire';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Temporary Hotel') {  cs.Claim_Job_type__c = 'ALE';   }
                    if( cs.Symbility_Claim_Job_type__c == 'HVAC Inspection') {  cs.Claim_Job_type__c = 'HVAC';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Mold Remediation') {  cs.Claim_Job_type__c = 'Mold Remediation';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Restoration') {  cs.Claim_Job_type__c = 'General Contractor';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Appraisal') {  cs.Claim_Job_type__c = 'Appraisal';   }
                    if( cs.Symbility_Claim_Job_type__c == 'Pack Out/Pack Back') {  cs.Claim_Job_type__c = 'Packout/Cleaning';   }
                    if( cs.Symbility_Claim_Job_type__c == 'EMS Biohazard') {  cs.Claim_Job_type__c = 'EMS Biohazard';   }
                    if( cs.Claim_Job_type__c == ''  || cs.Claim_Job_type__c == null) {  cs.Claim_Job_type__c = 'Default';   }
                    
                    if( parent_companyName == 'Security First'   || ( parent_companyName == 'Preferred Repair Network, LLC' && parent_AssignedByCompanyName == 'Security First' ) ) {
                        
                        cs.Symbility_Claim_Job_type__c = String.valueOf( assigment_response.get('FriendlyName') );
                        
                        if( cs.Symbility_Claim_Job_type__c == 'Board Up and Site Securing CAT') {  cs.Claim_Job_type__c = 'Tree Removal';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Contents CAT') {  cs.Claim_Job_type__c = 'Packout/Cleaning';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Inspection Roofing CAT') {  cs.Claim_Job_type__c = 'Inspection Only';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Loss of Use CAT') {  cs.Claim_Job_type__c = 'ALE';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Mold Engineers CAT') {  cs.Claim_Job_type__c = 'Engineering';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Mold Remediation CAT') {  cs.Claim_Job_type__c = 'Mold Remediation';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Roof Engineers CAT') {  cs.Claim_Job_type__c = 'Engineering';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Roof Tarping and Securing CAT' || cs.Symbility_Claim_Job_type__c =='Roof Inspecton and/or Tarping CAT') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Roofing CAT') {  cs.Claim_Job_type__c = 'Managed Repair'; cs.Claim_Subcategory_Job_Type__c = 'Roofing';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Structural Engineers CAT') {  cs.Claim_Job_type__c = 'Engineering';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Tree Mitigation CAT') {  cs.Claim_Job_type__c = 'Tree Removal';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Water Mitigation CAT') {  cs.Claim_Job_type__c = 'Water EMS';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Appraisal') {  cs.Claim_Job_type__c = 'Appraisal';   }
                        if( cs.Symbility_Claim_Job_type__c == 'Pack Out/Pack Back') {  cs.Claim_Job_type__c = 'Packout/Cleaning';   }
                    	if( cs.Symbility_Claim_Job_type__c == 'EMS Biohazard') {  cs.Claim_Job_type__c = 'EMS Biohazard';   }
                        if( cs.Claim_Job_type__c == '' || cs.Claim_Job_type__c == null) {  cs.Claim_Job_type__c = 'Default';   }
                    }
                    
                    
                    
                    if( assigment_response.get('Status') == 'AssignmentSent' )
                    {
                        cs.PRN_Claim_Status__c = 'New';
                    }
                    if( assigment_response.get('Status') == 'AssignmentRecieved' )
                    {
                        cs.PRN_Claim_Status__c = 'Contractor Accepted';
                    }
                    
                    
                    if(assigment_response.keySet().contains('Assignee') && cs.Symbility_ParentAssignmentID__c != '0' &&  cs.Symbility_ParentAssignmentID__c != null)
                    {
                        Map<String,Object> mapOfAssignee =  (Map<String,Object>) assigment_response.get('Assignee');
                        cs.Symbility_Assignee_CompanyId__c = String.valueOf( mapOfAssignee.get('CompanyID') );
                        cs.Symbility_Account_Contact_First_Name__c = String.valueOf( mapOfAssignee.get('ContactFirstName') );
                        cs.Symbility_Account_Contact_Last_Name__c = String.valueOf( mapOfAssignee.get('ContactLastName') );
                        cs.symbility_account_contact_phone_number__c = String.valueOf( mapOfAssignee.get('Phone') );
                        cs.symbility_account_contact_mobile_number__c = String.valueOf( mapOfAssignee.get('MobilePhone') );
                        cs.symbility_account_contact_email__c = String.valueOf( mapOfAssignee.get('Email') );
                        String companyid = String.valueOf( mapOfAssignee.get('CompanyID') );
                        if(mapOfService.keySet().contains(companyid))
                        {
                            Service_Provider_Questionnaire__c  service = mapOfService.get(companyid);
                            cs.Service_Provider__c = service.Id;
                            cs.Contractor__c = service.Name;
                        }
                    }
                    
                    
                    String claimUrl =     SymbilityEndPoint +'claims/'+claimId;  
                    String respons2 = CallSymbilityAPI.callGet(claimUrl, token);
                    String trimmedResponse4 = respons2.length() > 131072 ? respons2.substring(0, 131072) : respons2;
                    logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse4, API_Request__c = claimUrl));
                    description = description + respons2;
                    Map<String,Object> claimResponse = (Map<String,Object>)JSON.deserializeUntyped(respons2);
                    
                    
                    
                    if( claimResponse.get('ClosedDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('ClosedDate') +'Z').replaceAll('/','-');
                        cs.Symbility_Claim_Closed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( claimResponse.get('CreationDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('CreationDate') +'Z').replaceAll('/','-');
                        cs.Symbility_Claim_Creation_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    
                    cs.Symbility_Claim_Status__c = String.valueOf(claimResponse.get('Status'));
                    if( claimResponse.get('LossDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('LossDate') +'Z').replaceAll('/','-');
                        cs.Date_of_Loss__c = Date.valueOf( dt.replaceAll('T',' ')); 
                    }
                    
                    if(cs.RecordTypeId ==  enggRecordTypeId)
                    {
                        cs.Claim_Number__c = String.valueOf(claimResponse.get('Number'));  
                    }else
                    {
                        cs.Claim__c =  String.valueOf(claimResponse.get('Number'));
                    }
                    
                    
                    if(String.valueOf(claimResponse.get('LossType')) == 'Break-In') { cs.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Deodorization') { cs.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Fire Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Puff Back') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Sewer BackUp') { cs.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Smoke Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Soot Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Storm Damage') { cs.Type_of_Loss__c = 'Wind'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Vandalism') { cs.Type_of_Loss__c = 'Vandalism'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Water Damage') { cs.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Windstorm Damage') { cs.Type_of_Loss__c = 'Hurricane'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'WINDSTORM') { cs.Type_of_Loss__c = 'Hurricane'; }
                    else { cs.Type_of_Loss__c = 'Other'; }
                    
                    cs.CAT_CODE__C = String.valueOf(claimResponse.get('CatastropheNumber'));
                    cs.Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName')) +' '+String.valueOf(claimResponse.get('InsuredLastName'));
                    cs.Secondary_Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName2')) +' '+String.valueOf(claimResponse.get('InsuredLastName2'));
                    cs.Policyholder_Phone__c = String.valueOf(claimResponse.get('InsuredHomePhone'));
                    cs.Policyholder_Mobile_Phone__c = String.valueOf(claimResponse.get('InsuredMobilePhone'));
                    cs.Policyholder_Point_of_Contact_Email__c = String.valueOf(claimResponse.get('InsuredEmail'));
                    
                    
                    
                    Map<String,Object> insuredContactResponse = (Map<String,Object>)claimResponse.get('InsuredContact');   
                    
                    if( insuredContactResponse != null )
                    {
                        if(insuredContactResponse.keySet().contains('User') )
                        {
                            Map<String,Object> userResponse = (Map<String,Object>)insuredContactResponse.get('User');
                            if( userResponse != null )
                            {
                                String Adjuster_Name = '';  
                                if( userResponse != null && userResponse.get('FirstName')!=null  )  
                                {   
                                    Adjuster_Name = String.valueOf(userResponse.get('FirstName')) +' '; 
                                }   
                                if( userResponse != null &&  userResponse.get('LastName')!=null  )  
                                {   
                                    Adjuster_Name = Adjuster_Name + String.valueOf(userResponse.get('LastName'));   
                                }   
                                cs.Adjuster_Name__c = Adjuster_Name;
                                //cs.Adjuster_Name__c = String.valueOf(userResponse.get('FirstName')) +' '+ String.valueOf(userResponse.get('LastName'));
                                cs.Adjuster_Phone__c = String.valueOf(  userResponse.get('Phone') );
                                cs.Adjuster_Email__c = String.valueOf(  userResponse.get('Email') );
                            }
                            
                        }
                        
                    }
                    
                    if( claimResponse.get('LossAddress') != null )
                    {
                        Map<String,Object> lossAddress = (Map<String,Object>)claimResponse.get('LossAddress');
                        
                        
                        cs.Street_Address__c = String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) ;
                        cs.City__c = String.valueOf(lossAddress.get('City'));
                        cs.State__c = String.valueOf(lossAddress.get('State'));
                        cs.Zip_code__c = String.valueOf(lossAddress.get('ZipCode'));
                        
                        String address =  String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) + ' ' ;
                        address = address +  String.valueOf(  lossAddress.get('City') )+ ' '+String.valueOf(  lossAddress.get('State') ) + ' ';
                        address = address +  String.valueOf(  lossAddress.get('Country') )+ ', '+String.valueOf(  lossAddress.get('ZipCode') );
                        cs.Loss_Address__c = address;
                    }
                    else if(  claimResponse.get('InsuredAddress') != null ) {
                         Map<String,Object> addressResponse = (Map<String,Object>)claimResponse.get('InsuredAddress');
                        
                        cs.Street_Address__c = String.valueOf(  addressResponse.get('Line1') ) + ' '+String.valueOf(  addressResponse.get('Line2') ) ;
                        cs.City__c = String.valueOf(addressResponse.get('City'));
                        cs.State__c = String.valueOf(addressResponse.get('State'));
                        cs.Zip_code__c = String.valueOf(addressResponse.get('ZipCode'));
                        
                    }
                    cs.Details_of_loss__c = String.valueOf(claimResponse.get('Cause'));
                    cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(claimResponse.get('Cause'));
                    cs.Policy_Number__c = String.valueOf(claimResponse.get('PolicyNumber'));
                    if(claimResponse.get('Type') !=null)
                    {
                        list<Object> types = (list<Object>) claimResponse.get('Type') ;
                        if( types.size()>0 )
                        {
                            cs.Policy_Type__c = String.valueOf(types[0]);
                        }
                    }
                    if( claimResponse.get('PolicyStartDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('PolicyStartDate') +'Z').replaceAll('/','-');
                        cs.Effective_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                    }
                    if( claimResponse.get('PolicyEndDate') != null  )
                    {
                        String dt = String.valueOf( claimResponse.get('PolicyEndDate') +'Z').replaceAll('/','-');
                        cs.Expiration_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                    }
                    cs.Deductible_Amount__c = Double.valueOf(claimResponse.get('FlatDeductible'));
                    
                    
                    
                    cs.Assignment_Updated__c  =  DateTime.now();
                   // cs.Description = description;
                    insert cs;
                    System.debug('IDDD INSERT::: '+cs.Id);
                }
            }
            else
            {
                Case cs = new Case();
                if(assignment_Name == 'Engineer')
                {
                    cs.RecordTypeId =  enggRecordTypeId;
                    cs.Insurance_Carrier__c = 'Swyfft';
                    if(sym_AccountId != NULL && sym_AccountId != ''){
                       cs.AccountId = sym_AccountId;
                    }else{
                       cs.AccountId = otherAccount[0].Id;
                       cs.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                    }
                }
                else
                {
                    cs.RecordTypeId =  mrnRecordTypeId;
                    if( assignment_companyName == 'Preferred Repair Network, LLC' )
                    {
                        if( assigment_response.get('AssignmentSentDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                            cs.Created_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentReceivedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                            cs.PRN_Accepted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                    }
                    else
                    {
                        if( assigment_response.get('AssignmentSentDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                            cs.Contractor_Assignment_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                        if( assigment_response.get('AssignmentReceivedDate') != null  )
                        {
                            String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                            cs.Date_and_Time_Vendor_Accepted__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                        }
                    }
                    
                    if( assigment_response.get('InspectionScheduledDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('InspectionScheduledDate') +'Z').replaceAll('/','-');
                        cs.Scheduled_Inspection_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('InspectionScheduledUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('InspectionScheduledUserDate') +'Z').replaceAll('/','-');
                        cs.InspectionScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('InspectionAppointmentDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('InspectionAppointmentDate') +'Z').replaceAll('/','-');
                        cs.Date_and_Time_of_Inspection__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('InspectionPerformedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('InspectionPerformedDate') +'Z').replaceAll('/','-');
                        cs.Date_Inspected__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('InspectionPerformedUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('InspectionPerformedUserDate') +'Z').replaceAll('/','-');
                        cs.InspectionPerformedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('MitigationWorkStartedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('MitigationWorkStartedDate') +'Z').replaceAll('/','-');
                        cs.MitigationWorkStartedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('MitigationWorkStartedUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('MitigationWorkStartedUserDate') +'Z').replaceAll('/','-');
                        cs.MitigationWorkStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('MitigationWorkCompletedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedDate') +'Z').replaceAll('/','-');
                        cs.MitigationWorkCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('MitigationWorkCompletedUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedUserDate') +'Z').replaceAll('/','-');
                        cs.MitigationWorkCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    
                    if( assigment_response.get('EstimateCompletedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('EstimateCompletedDate') +'Z').replaceAll('/','-');
                        cs.QA_Review_Completion__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }               
                    
                    if( assigment_response.get('JobScheduledUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobScheduledUserDate') +'Z').replaceAll('/','-');
                        cs.JobScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobNotSoldDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobNotSoldDate') +'Z').replaceAll('/','-');
                        cs.Job_Not_Sold_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobStartedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobStartedDate') +'Z').replaceAll('/','-');
                        cs.Job_Started_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobStartedUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobStartedUserDate') +'Z').replaceAll('/','-');
                        cs.JobStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobCompletedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobCompletedDate') +'Z').replaceAll('/','-');
                        cs.Job_Completed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobCompletedUserDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobCompletedUserDate') +'Z').replaceAll('/','-');
                        cs.JobCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobScheduledJobStartDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobScheduledJobStartDate') +'Z').replaceAll('/','-');
                        cs.JobScheduledJobStartDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('JobScheduledJobCompleteDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('JobScheduledJobCompleteDate') +'Z').replaceAll('/','-');
                        cs.JobScheduledJobCompleteDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('AssignmentCompletedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('AssignmentCompletedDate') +'Z').replaceAll('/','-');
                        cs.AssignmentCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('AssignmentCancelledDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('AssignmentCancelledDate') +'Z').replaceAll('/','-');
                        cs.Date_and_Time_Cancelled__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('AssignmentReopenedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('AssignmentReopenedDate') +'Z').replaceAll('/','-');
                        cs.AssignmentReopenedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('InsuredContactedDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('InsuredContactedDate') +'Z').replaceAll('/','-');
                        cs.Insured_Contacted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('EstimateReadyForReviewDate') != null  )
                    {
                        String dt = String.valueOf( assigment_response.get('EstimateReadyForReviewDate') +'Z').replaceAll('/','-');
                        cs.Estimate_Ready_For_Review_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('CustomFields') != null)
                    {
                        List<Object> customFields = (List<Object>) assigment_response.get('CustomFields');
                        List<Map<String, Object>> myMaps = new List<Map<String, Object>>();
                        for (Object obj : customFields) {
                            myMaps.add((Map<String, Object>)obj);
                            Map<String, Object> mymap = (Map<String, Object>)obj;
                            if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && (mymap.get('Name') == 'To Be Answered: Question 1' || mymap.get('Name') == 'To Be Answered: Question 4')){
                                cs.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Description of Loss/Area(s) Impacted'){
                                cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Budget'){
                                cs.Is_there_a_pre_approved_budget__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                                cs.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'ROM'){
                                cs.ROM__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Mitigation Estimate'){
                                cs.Mitigation_Estimate__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Photographs'){
                                cs.Photographs__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Drying Logs'){
                                cs.Drying_Logs__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Negotiate Settlement'){
                                cs.Negotiate_Settlement__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                                cs.Symbility_Assignment_Note__c = String.valueOf(mymap.get('Value'));
                            }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Assignment Instructions'){
                                cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                            }
                        }
                    }
                    
                    
                }
                
                if(sym_AccountId != NULL && sym_AccountId != ''){
                    cs.AccountId = sym_AccountId;
                }else{
                    cs.AccountId = otherAccount[0].Id;
                    cs.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                }
                
                /*
                if( parent_companyName == 'Security First'   || ( parent_companyName == 'Preferred Repair Network, LLC' && parent_AssignedByCompanyName == 'Security First' ) ) {
                    cs.AccountId = Security_First_Id;
                }
                else if(  parent_companyName != null && parent_companyName.containsIgnoreCase('Openly')  || 
                        (  parent_companyName == 'Preferred Repair Network, LLC' &&  parent_AssignedByCompanyName != null && parent_AssignedByCompanyName.containsIgnoreCase('Openly') ) ) {
                            cs.AccountId = Openly_AccountId;
                        }
                */
                
                
                cs.Symbility_Claim_Id__c = claimId;
                cs.Symbility_Assignment_Id__c = assignId;
                cs.Case_Origins__c = 'Symbility API';
                cs.MFN__c = claimId+assignId;
                cs.Symbility_ParentAssignmentID__c = parentId;
                cs.Symbility_Claim_Job_type__c = String.valueOf( assigment_response.get('Name') );
                cs.Symbility_Assignment_Status__c = String.valueOf( assigment_response.get('Status') );
                cs.Symbility_Assignment_Note__c = String.valueOf( assigment_response.get('Notes') );
                
                
                
                if( cs.Symbility_Claim_Job_type__c == 'Water Mitigation') {  cs.Claim_Job_type__c = 'EMS Water';   }
                if( cs.Symbility_Claim_Job_type__c == 'Fire Mitigation') {  cs.Claim_Job_type__c = 'EMS Fire';   }
                if( cs.Symbility_Claim_Job_type__c == 'Roof Response') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   } 
                if( cs.Symbility_Claim_Job_type__c == 'Tree Removal') {  cs.Claim_Job_type__c = 'Tree Removal';   }
                if( cs.Symbility_Claim_Job_type__c == 'Tarping/Board Up') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
                if( cs.Symbility_Claim_Job_type__c == 'Tarping') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
                if( cs.Symbility_Claim_Job_type__c == 'Rebuild Estimate') {  cs.Claim_Job_type__c = 'Default';   }
                if( cs.Symbility_Claim_Job_type__c == 'Fire Restoration') {  cs.Claim_Job_type__c = 'EMS Fire';   }
                if( cs.Symbility_Claim_Job_type__c == 'Temporary Hotel') {  cs.Claim_Job_type__c = 'ALE';   }
                if( cs.Symbility_Claim_Job_type__c == 'HVAC Inspection') {  cs.Claim_Job_type__c = 'HVAC';   }
                if( cs.Symbility_Claim_Job_type__c == 'Mold Remediation') {  cs.Claim_Job_type__c = 'Mold Remediation';   }
                if( cs.Symbility_Claim_Job_type__c == 'Restoration') {  cs.Claim_Job_type__c = 'General Contractor';   }
                if( cs.Symbility_Claim_Job_type__c == 'Appraisal') {  cs.Claim_Job_type__c = 'Appraisal';   }
                if( cs.Symbility_Claim_Job_type__c == 'Pack Out/Pack Back') {  cs.Claim_Job_type__c = 'Packout/Cleaning';   }
                if( cs.Symbility_Claim_Job_type__c == 'EMS Biohazard') {  cs.Claim_Job_type__c = 'EMS Biohazard';   }
                if( cs.Claim_Job_type__c == ''  || cs.Claim_Job_type__c == null) {  cs.Claim_Job_type__c = 'Default';   }
                
                
                
                
                
                if( assigment_response.get('Status') == 'AssignmentSent' ) {  cs.PRN_Claim_Status__c = 'New'; }
                if( assigment_response.get('Status') == 'AssignmentRecieved' ) { cs.PRN_Claim_Status__c = 'Contractor Accepted';  }
                
                if(assigment_response.keySet().contains('Assignee') && cs.Symbility_ParentAssignmentID__c != '0' &&  cs.Symbility_ParentAssignmentID__c != null)
                {
                    Map<String,Object> mapOfAssignee =  (Map<String,Object>) assigment_response.get('Assignee');
                    cs.Symbility_Assignee_CompanyId__c = String.valueOf( mapOfAssignee.get('CompanyID') );
                    cs.Symbility_Account_Contact_First_Name__c = String.valueOf( mapOfAssignee.get('ContactFirstName') );
                    cs.Symbility_Account_Contact_Last_Name__c = String.valueOf( mapOfAssignee.get('ContactLastName') );
                    cs.symbility_account_contact_phone_number__c = String.valueOf( mapOfAssignee.get('Phone') );
                    cs.symbility_account_contact_mobile_number__c = String.valueOf( mapOfAssignee.get('MobilePhone') );
                    cs.symbility_account_contact_email__c = String.valueOf( mapOfAssignee.get('Email') );
                    String companyid = String.valueOf( mapOfAssignee.get('CompanyID') );
                    if(mapOfService.keySet().contains(companyid))
                    {
                        Service_Provider_Questionnaire__c  service = mapOfService.get(companyid);
                        cs.Service_Provider__c = service.Id;
                        cs.Contractor__c = service.Name;
                    }
                }
                
                
                String claimUrl =     SymbilityEndPoint +'claims/'+claimId;  
                String respons2 = CallSymbilityAPI.callGet(claimUrl, token);
                String trimmedResponse5 = respons2.length() > 131072 ? respons2.substring(0, 131072) : respons2;
                logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse5, API_Request__c = claimUrl));
                description = description + respons2;
                Map<String,Object> claimResponse = (Map<String,Object>)JSON.deserializeUntyped(respons2);
                
                if( claimResponse.get('ClosedDate') != null  )
                {
                    String dt = String.valueOf( claimResponse.get('ClosedDate') +'Z').replaceAll('/','-');
                    cs.Symbility_Claim_Closed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( claimResponse.get('CreationDate') != null  )
                {
                    String dt = String.valueOf( claimResponse.get('CreationDate') +'Z').replaceAll('/','-');
                    cs.Symbility_Claim_Creation_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                
                cs.Symbility_Claim_Status__c = String.valueOf(claimResponse.get('Status'));
                if( claimResponse.get('LossDate') != null  )
                {
                    String dt = String.valueOf( claimResponse.get('LossDate') +'Z').replaceAll('/','-');
                    cs.Date_of_Loss__c = Date.valueOf( dt.replaceAll('T',' ')); 
                }
                
                if(cs.RecordTypeId ==  enggRecordTypeId)
                {
                    cs.Claim_Number__c = String.valueOf(claimResponse.get('Number'));  
                }else
                {
                    cs.Claim__c =  String.valueOf(claimResponse.get('Number'));
                }
                
                if(String.valueOf(claimResponse.get('LossType')) == 'Break-In') { cs.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Deodorization') { cs.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Fire Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Puff Back') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Sewer BackUp') { cs.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Smoke Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Soot Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Storm Damage') { cs.Type_of_Loss__c = 'Wind'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Vandalism') { cs.Type_of_Loss__c = 'Vandalism'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Water Damage') { cs.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Windstorm Damage') { cs.Type_of_Loss__c = 'Hurricane'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'WINDSTORM') { cs.Type_of_Loss__c = 'Hurricane'; }
                    else { cs.Type_of_Loss__c = 'Other'; }
                
                cs.CAT_CODE__C = String.valueOf(claimResponse.get('CatastropheNumber'));
                cs.Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName')) +' '+String.valueOf(claimResponse.get('InsuredLastName'));
                cs.Secondary_Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName2')) +' '+String.valueOf(claimResponse.get('InsuredLastName2'));
                cs.Policyholder_Phone__c = String.valueOf(claimResponse.get('InsuredHomePhone'));
                cs.Policyholder_Mobile_Phone__c = String.valueOf(claimResponse.get('InsuredMobilePhone'));
                cs.Policyholder_Point_of_Contact_Email__c = String.valueOf(claimResponse.get('InsuredEmail'));
                
                
                
                Map<String,Object> insuredContactResponse = (Map<String,Object>)claimResponse.get('InsuredContact'); 
                if(insuredContactResponse != null)
                {
                    if(insuredContactResponse.keySet().contains('User') )
                    {
                        if(  insuredContactResponse.get('User') !=null )
                        {
                            Map<String,Object> userResponse = (Map<String,Object>)insuredContactResponse.get('User');
                            if( userResponse != null )
                            {
                                String Adjuster_Name = '';  
                                if(  userResponse.get('FirstName')!=null  ) 
                                {   
                                    Adjuster_Name = String.valueOf(userResponse.get('FirstName')) +' '; 
                                }   
                                if(  userResponse.get('LastName')!=null  )  
                                {   
                                    Adjuster_Name = Adjuster_Name + String.valueOf(userResponse.get('LastName'));   
                                }   
                                cs.Adjuster_Name__c = Adjuster_Name; 
                                //cs.Adjuster_Name__c = String.valueOf(userResponse.get('FirstName')) +' '+ String.valueOf(userResponse.get('LastName'));
                                cs.Adjuster_Phone__c = String.valueOf(  userResponse.get('Phone') );
                                cs.Adjuster_Email__c = String.valueOf(  userResponse.get('Email') );
                            }
                            
                        }
                        
                    }
                }
                
                
                if( claimResponse.get('LossAddress') != null )
                {
                    Map<String,Object> lossAddress = (Map<String,Object>)claimResponse.get('LossAddress');
                    
                    
                    cs.Street_Address__c = String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) ;
                    cs.City__c = String.valueOf(lossAddress.get('City'));
                    cs.State__c = String.valueOf(lossAddress.get('State'));
                    cs.Zip_code__c = String.valueOf(lossAddress.get('ZipCode'));
                    
                    String address =  String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) + ' ' ;
                    address = address +  String.valueOf(  lossAddress.get('City') )+ ' '+String.valueOf(  lossAddress.get('State') ) + ' ';
                    address = address +  String.valueOf(  lossAddress.get('Country') )+ ', '+String.valueOf(  lossAddress.get('ZipCode') );
                    cs.Loss_Address__c = address;
                }
                else if(  claimResponse.get('InsuredAddress') != null ) {
                    Map<String,Object> addressResponse = (Map<String,Object>)claimResponse.get('InsuredAddress');
                    
                    cs.Street_Address__c = String.valueOf(  addressResponse.get('Line1') ) + ' '+String.valueOf(  addressResponse.get('Line2') ) ;
                    cs.City__c = String.valueOf(addressResponse.get('City'));
                    cs.State__c = String.valueOf(addressResponse.get('State'));
                    cs.Zip_code__c = String.valueOf(addressResponse.get('ZipCode'));
                    
                }
                
                cs.Details_of_loss__c = String.valueOf(claimResponse.get('Cause'));
                cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(claimResponse.get('Cause'));
                cs.Policy_Number__c = String.valueOf(claimResponse.get('PolicyNumber'));
                if(claimResponse.get('Type') !=null)
                {
                    list<Object> types = (list<Object>) claimResponse.get('Type') ;
                    if( types.size()>0 )
                    {
                        cs.Policy_Type__c = String.valueOf(types[0]);
                    }
                }
                if( claimResponse.get('PolicyStartDate') != null  )
                {
                    String dt = String.valueOf( claimResponse.get('PolicyStartDate') +'Z').replaceAll('/','-');
                    cs.Effective_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                }
                if( claimResponse.get('PolicyEndDate') != null  )
                {
                    String dt = String.valueOf( claimResponse.get('PolicyEndDate') +'Z').replaceAll('/','-');
                    cs.Expiration_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                }
                cs.Deductible_Amount__c = Double.valueOf(claimResponse.get('FlatDeductible'));
                
                
                
                
                cs.Assignment_Updated__c  =  DateTime.now();
               // cs.Description = description;
               INSERT logAPIResponseList;
                insert cs;
                System.debug('ID INSERT:: '+ cs.Id);
            }
            
            
        }
        
        
    }
    
    public static Boolean checkForParent(String assignment_Name, String parent_FriendlyName)
    {
        Boolean isparent = false;
        if(assignment_Name =='Contents' && (parent_FriendlyName =='Contents Cleaning & Restoration' || parent_FriendlyName =='Contents Cleaning & Restoration - Contents Cleaning & Restoration') )
        {
            isparent = true;
        }
        else if(assignment_Name =='Fire Mitigation' && (parent_FriendlyName =='Fire Clean-Up and Restoration' || parent_FriendlyName =='Fire Restoration') )
        {
            isparent = true;
        }
        else if((assignment_Name =='Default' || assignment_Name =='Default - N/A') && (parent_FriendlyName =='Roof Inspection and/or Tarping CAT' || parent_FriendlyName =='Contents CAT' || parent_FriendlyName =='Inspection Roofing CAT' || parent_FriendlyName =='Loss of Use CAT' || parent_FriendlyName =='General Contractor for Repairs & Rebuild' || parent_FriendlyName =='General Contractor for Repairs & Rebuild - Contractor-Adjuster Referral') )
        {
            isparent = true;
        }
        else if((assignment_Name =='Restoration' || assignment_Name =='Restoration - N/A' || assignment_Name =='Restoration - Restoration') && (parent_FriendlyName =='MRP' || parent_FriendlyName =='MRP- Rebuild Estimate' || parent_FriendlyName == 'General Contractor for Repairs & Rebuild' || parent_FriendlyName =='Contractor' || parent_FriendlyName =='Roofing CAT') )
        {
            isparent = true;
        }
        else if((assignment_Name =='Contractor') && (parent_FriendlyName =='Restoration'))
        {
            isparent = true;
        }
        else if((assignment_Name =='Tarping' || assignment_Name =='Tarping - N/A') && (parent_FriendlyName =='Roof Tarping' || parent_FriendlyName =='Roof Tarping - Emergency Roof Response' || parent_FriendlyName =='EMS Board/ Tarp' || parent_FriendlyName =='Roof Tarping and Securing CAT' || parent_FriendlyName =='Roof Inspecton and/or Tarping CAT'))
        {
            isparent = true;
        }
        else if((assignment_Name =='Tree Removal' || assignment_Name =='Tree Removal - N/A') && (parent_FriendlyName =='Tree Mitigation CAT' || parent_FriendlyName =='Board Up and Site Securing CAT' || parent_FriendlyName =='Tree Removal' || parent_FriendlyName =='Tree Removal Service' || parent_FriendlyName =='Tree Removal Service - Tree/Debris Removal') )
        {
            isparent = true;
        }
        else if((assignment_Name =='Water Mitigation - Water Mitigation' || assignment_Name =='Water Mitigation') && (parent_FriendlyName =='Water Mitigation CAT' || parent_FriendlyName =='Water Mitigation' || parent_FriendlyName =='Water Dry-Out Service' || parent_FriendlyName =='Water Dry-Out Service - Water Mitigation' || parent_FriendlyName =='EMS Water') )
        {
            isparent = true;
        }
        else if( assignment_Name =='Mold Remediation'  &&  (parent_FriendlyName =='Mold & Asbestos Remediation' || parent_FriendlyName =='Mold Remediation CAT'))
        {
            isparent = true;
        }
        else if((assignment_Name =='Textile Restoration' || assignment_Name =='Electronics Restoration') && parent_FriendlyName =='Clothing or Electronic Restoration'  )
        {
            isparent = true;
        }
            
        return isparent;
    }
    
    
    public static String getAccountId(String symbilityAccountId) {
        String accountId = null;
        
        if (String.isNotBlank(symbilityAccountId)) {
            List<Account> acc = [SELECT Id FROM Account WHERE Symbility_AccountId__c = :symbilityAccountId LIMIT 1];
            if(!acc.isEmpty()){
                accountId = acc[0]?.Id;  
            }
        } else {
            List<Account> otherAcc = [SELECT Id FROM Account WHERE Name = 'Other' LIMIT 1];
            if(!otherAcc.isEmpty()){
                accountId = otherAcc[0]?.Id; 
            }
        }
        return accountId;
    }

    /*
    public static String getToken()
    {
        //String url = 'https://www.symbility.net/rest-api/authentication/token';
        String url = 'https://staging.symbility.net/rest-api/authentication/token';
        String SymbilitySecretKey = label.SymbilitySecretKey;
        String payLoad = 'grant_type='+EncodingUtil.urlEncode('client_credentials','UTF-8'); 
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Authorization', 'Basic '+SymbilitySecretKey);
        req.setBody(payLoad);
        HttpResponse res = new HttpResponse();
        res =  http.send(req);
        System.debug('res'+res.getBody());
        Map<String,Object> response = (Map<String,Object>)JSON.deserializeUntyped(res.getBody());
        String accessToken = String.valueOf(response.get('access_token')) ;
        return accessToken;
    }*/
    
    
    public static String getToken()
    {
        String url = label.SymbilityTokenEndPoint;
        String SymbilityClientId = label.SymbilityClientId;
        String SymbilitySecretKey = label.SymbilitySecretKey;
        /*		
        **** FOR STAGING ****
		String authString = SymbilityClientId+':'+SymbilitySecretKey;
		String encoded = EncodingUtil.base64Encode(Blob.valueOf(authString));
		System.debug(encoded);
		*/
        String authHeaderValue = label.SymbilityAuthHeader;
        String payLoad = 'grant_type='+EncodingUtil.urlEncode('client_credentials','UTF-8'); 
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Authorization', 'Basic '+authHeaderValue);
        req.setBody(payLoad);
        HttpResponse res = new HttpResponse();
        res =  http.send(req);
        System.debug('res'+res.getBody());
        Map<String,Object> response = (Map<String,Object>)JSON.deserializeUntyped(res.getBody());
        String accessToken = String.valueOf(response.get('access_token')) ;
        return accessToken;
    }
    
    @future (callout=true)
    public static void updateCase(String assignmentID,String status,String Notes,String claimId, String SymbilityAccountId, String SymbilityAccountName)
    {
        List<Hancock_API_History__c> logAPIResponseList = new List<Hancock_API_History__c> ();
        String SymbilityEndPoint = Label.SymbilityEndPoint;
        String description = '';
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Id enggRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        list<Account> accounts = [SELECT id,Name FROM Account WHERE Name='Swyfft' LIMIT 1];
        list<Account> otherAccount = [SELECT id,Name FROM Account WHERE Name = 'Other' LIMIT 1];
        String sym_AccountId= getAccountId(SymbilityAccountId);
        Map<String,Service_Provider_Questionnaire__c>  mapOfService = new Map<String,Service_Provider_Questionnaire__c>();
        list<Service_Provider_Questionnaire__c> services = [SELECT Id,Name, Symbility_ID__c,Company_Name__c  FROM Service_Provider_Questionnaire__c];
        for(Service_Provider_Questionnaire__c  service:services)
        {
            mapOfService.put(service.Symbility_ID__c,service);
        }
        String mfn = claimId+assignmentID;
        list<Case> cases = [SELECT id,Symbility_Assignment_Id__c,RecordTypeId,Symbility_ParentAssignmentID__c,Claim_Job_type__c,PRN_Claim_Status__c,Symbility_Assignment_Note__c FROM Case WHERE  MFN__c=:mfn];
        String url = SymbilityEndPoint +'claims/'+claimId + '/assignments/' + assignmentID;
        String token = getToken();
        
        String respons = CallSymbilityAPI.callGet(url, token);
        String trimmedResponse = respons.length() > 131072 ? respons.substring(0, 131072) : respons;
        logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse, API_Request__c = url));
        description = description + respons;
        System.debug('respons'+respons);
        Map<String,Object> assigment_response = (Map<String,Object>)JSON.deserializeUntyped(respons);

        if(cases.size()>0)
        {
            Case cs = cases[0];
            cs.Symbility_Assignment_Status__c = Status;
            cs.Case_Origins__c = 'Symbility API';
            if(Status == 'InsuredContacted' || Status == 'CustomerContacted') { cs.PRN_Claim_Status__c = 'Customer Contacted'; }
            else  if(Status == 'InspectionScheduled') {  cs.PRN_Claim_Status__c = 'Inspection Pending'; }
            else  if(Status == 'SubAssignmentRecieved')    {  cs.PRN_Claim_Status__c = 'Contractor Accepted'; }
            else  if(Status == 'InspectionPerformed' || Status == 'Inspected'){ cs.PRN_Claim_Status__c = 'Inspected'; }
            else  if(Status == 'EstimateReadyForReview' ||  Status == 'Estimate Ready for Review'){ cs.PRN_Claim_Status__c = 'Estimate in QA';}
            else  if(Status == 'EstimateCompleted' || Status == 'Estimate Completed') { cs.PRN_Claim_Status__c = 'Estimate Approved';}
            else  if( Status == 'AssignmentCancelled' || Status == 'AssignmentDeclined' )
            { cs.PRN_Claim_Status__c = 'Closed'; cs.Symbility_Declined_Cancelled_Reason__c = Notes ; }
            else  if( Status == 'ClaimAssignmentJobNotSold' && cs.PRN_Claim_Status__c != 'Closed' ) {
                cs.PRN_Claim_Status__c = 'Job Not Sold';
            }

            if(cs.RecordTypeId == mrnRecordTypeId )
            {
                if( assigment_response.get('InspectionScheduledDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('InspectionScheduledDate') +'Z').replaceAll('/','-');
                    cs.Scheduled_Inspection_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionScheduledUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('InspectionScheduledUserDate') +'Z').replaceAll('/','-');
                    cs.InspectionScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionAppointmentDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('InspectionAppointmentDate') +'Z').replaceAll('/','-');
                    cs.Date_and_Time_of_Inspection__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionPerformedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('InspectionPerformedDate') +'Z').replaceAll('/','-');
                    cs.Date_Inspected__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionPerformedUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('InspectionPerformedUserDate') +'Z').replaceAll('/','-');
                    cs.InspectionPerformedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkStartedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkStartedDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkStartedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkStartedUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkStartedUserDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkCompletedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkCompletedUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedUserDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                
                if( assigment_response.get('EstimateCompletedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('EstimateCompletedDate') +'Z').replaceAll('/','-');
                    cs.QA_Review_Completion__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }               
                
                if( assigment_response.get('JobScheduledUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobScheduledUserDate') +'Z').replaceAll('/','-');
                    cs.JobScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobNotSoldDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobNotSoldDate') +'Z').replaceAll('/','-');
                    cs.Job_Not_Sold_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobStartedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobStartedDate') +'Z').replaceAll('/','-');
                    cs.Job_Started_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobStartedUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobStartedUserDate') +'Z').replaceAll('/','-');
                    cs.JobStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobCompletedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobCompletedDate') +'Z').replaceAll('/','-');
                    cs.Job_Completed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobCompletedUserDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobCompletedUserDate') +'Z').replaceAll('/','-');
                    cs.JobCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobScheduledJobStartDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobScheduledJobStartDate') +'Z').replaceAll('/','-');
                    cs.JobScheduledJobStartDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobScheduledJobCompleteDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('JobScheduledJobCompleteDate') +'Z').replaceAll('/','-');
                    cs.JobScheduledJobCompleteDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('AssignmentCompletedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('AssignmentCompletedDate') +'Z').replaceAll('/','-');
                    cs.AssignmentCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('AssignmentCancelledDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('AssignmentCancelledDate') +'Z').replaceAll('/','-');
                    cs.Date_and_Time_Cancelled__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('AssignmentReopenedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('AssignmentReopenedDate') +'Z').replaceAll('/','-');
                    cs.AssignmentReopenedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InsuredContactedDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('InsuredContactedDate') +'Z').replaceAll('/','-');
                    cs.Insured_Contacted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('EstimateReadyForReviewDate') != null  )
                {
                    String dt = String.valueOf( assigment_response.get('EstimateReadyForReviewDate') +'Z').replaceAll('/','-');
                    cs.Estimate_Ready_For_Review_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('CustomFields') != null)
                {
                    List<Object> customFields = (List<Object>) assigment_response.get('CustomFields');
                    List<Map<String, Object>> myMaps = new List<Map<String, Object>>();
                    for (Object obj : customFields) {
                        myMaps.add((Map<String, Object>)obj);
                        Map<String, Object> mymap = (Map<String, Object>)obj;
                        if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && (mymap.get('Name') == 'To Be Answered: Question 1' || mymap.get('Name') == 'To Be Answered: Question 4')){
                            cs.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Description of Loss/Area(s) Impacted'){
                            cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Budget'){
                            cs.Is_there_a_pre_approved_budget__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                            cs.Please_outline_questions_you_would_like__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'ROM'){
                            cs.ROM__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Mitigation Estimate'){
                            cs.Mitigation_Estimate__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Photographs'){
                            cs.Photographs__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Drying Logs'){
                            cs.Drying_Logs__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Negotiate Settlement'){
                            cs.Negotiate_Settlement__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Additional Instructions'){
                            cs.Symbility_Assignment_Note__c = String.valueOf(mymap.get('Value'));
                        }else if(mymap.get('Name') != null && mymap.get('Name') != '' && mymap.get('Value') != null && mymap.get('Name') == 'Assignment Instructions'){
                            cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(mymap.get('Value'));
                        }
                    }
                }
                
            }
            else
            {
                
                /*cs.Insurance_Carrier__c = 'Swyfft';
                if(accounts.size()>0)
                {
                    cs.AccountId = accounts[0].Id;
                }*/
                
                if(sym_AccountId != NULL && sym_AccountId != ''){
                    cs.AccountId = sym_AccountId;
                }else{
                    cs.AccountId = otherAccount[0].Id;
                    cs.Other_Insurance_Carrier_Name__c = SymbilityAccountName;
                }
            }
            
            cs.Symbility_Claim_Job_type__c = String.valueOf( assigment_response.get('Name') );
            cs.Symbility_Assignment_Status__c = String.valueOf( assigment_response.get('Status') );
            
            String assigment = String.valueOf( assigment_response.get('Notes') );
            if( assigment != null && assigment  != cs.Symbility_Assignment_Note__c ) {
                if( cs.Symbility_Assignment_Note__c == null ) {
                    cs.Symbility_Assignment_Note__c = '';
                }
                cs.Symbility_Assignment_Note__c = cs.Symbility_Assignment_Note__c + ' ' + assigment;
            }
            //cs.Symbility_Assignment_Note__c = String.valueOf( assigment_response.get('Notes') );
            
            
            
            if( cs.Symbility_Claim_Job_type__c == 'Water Mitigation') {  cs.Claim_Job_type__c = 'EMS Water';   }
            if( cs.Symbility_Claim_Job_type__c == 'Fire Mitigation') {  cs.Claim_Job_type__c = 'EMS Fire';   }
            if( cs.Symbility_Claim_Job_type__c == 'Roof Response') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   } 
            if( cs.Symbility_Claim_Job_type__c == 'Tree Removal') {  cs.Claim_Job_type__c = 'Tree Removal';   }
            if( cs.Symbility_Claim_Job_type__c == 'Tarping/Board Up') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
            if( cs.Symbility_Claim_Job_type__c == 'Tarping') {  cs.Claim_Job_type__c = 'EMS Board/Tarp';   }
            if( cs.Symbility_Claim_Job_type__c == 'Rebuild Estimate') {  cs.Claim_Job_type__c = 'Default';   }
            if( cs.Symbility_Claim_Job_type__c == 'Fire Restoration') {  cs.Claim_Job_type__c = 'EMS Fire';   }
            if( cs.Symbility_Claim_Job_type__c == 'Temporary Hotel') {  cs.Claim_Job_type__c = 'ALE';   }
            if( cs.Symbility_Claim_Job_type__c == 'HVAC Inspection') {  cs.Claim_Job_type__c = 'HVAC';   }
            if( cs.Symbility_Claim_Job_type__c == 'Mold Remediation') {  cs.Claim_Job_type__c = 'Mold Remediation';   }
            if( cs.Symbility_Claim_Job_type__c == 'Restoration') {  cs.Claim_Job_type__c = 'General Contractor';   }
            if( cs.Symbility_Claim_Job_type__c == 'Appraisal') {  cs.Claim_Job_type__c = 'Appraisal';   }
            if( cs.Symbility_Claim_Job_type__c == 'Pack Out/Pack Back') {  cs.Claim_Job_type__c = 'Packout/Cleaning';   }
            if( cs.Symbility_Claim_Job_type__c == 'EMS Biohazard') {  cs.Claim_Job_type__c = 'EMS Biohazard';   }
            if( cs.Claim_Job_type__c == ''  || cs.Claim_Job_type__c == null) {  cs.Claim_Job_type__c = 'Default';   }
            
            
            
            
            
            if( assigment_response.get('Status') == 'AssignmentSent' ) {  cs.PRN_Claim_Status__c = 'New'; }
            if( assigment_response.get('Status') == 'AssignmentRecieved' ) { cs.PRN_Claim_Status__c = 'Contractor Accepted';  }
            
            if(assigment_response.keySet().contains('Assignee') && cs.Symbility_ParentAssignmentID__c != '0' &&  cs.Symbility_ParentAssignmentID__c != null)
            {
                Map<String,Object> mapOfAssignee =  (Map<String,Object>) assigment_response.get('Assignee');
                cs.Symbility_Assignee_CompanyId__c = String.valueOf( mapOfAssignee.get('CompanyID') );
                //cs.Contractor__c = String.valueOf( mapOfAssignee.get('CompanyName') );
                cs.Symbility_Account_Contact_First_Name__c = String.valueOf( mapOfAssignee.get('ContactFirstName') );
                cs.Symbility_Account_Contact_Last_Name__c = String.valueOf( mapOfAssignee.get('ContactLastName') );
                cs.symbility_account_contact_phone_number__c = String.valueOf( mapOfAssignee.get('Phone') );
                cs.symbility_account_contact_mobile_number__c = String.valueOf( mapOfAssignee.get('MobilePhone') );
                cs.symbility_account_contact_email__c = String.valueOf( mapOfAssignee.get('Email') );
                String companyid = String.valueOf( mapOfAssignee.get('CompanyID') );
                if(mapOfService.keySet().contains(companyid))
                {
                    Service_Provider_Questionnaire__c  service = mapOfService.get(companyid);
                    cs.Contractor__c = service.Name;
                }
                
            }
            String claimUrl =     SymbilityEndPoint +'claims/'+claimId;  
            String respons2 = CallSymbilityAPI.callGet(claimUrl, token);
            String trimmedResponse6 = respons2.length() > 131072 ? respons2.substring(0, 131072) : respons2;
            logAPIResponseList.add(new Hancock_API_History__c(API_Response__c = trimmedResponse6, API_Request__c = claimUrl));
            description = description + respons2;
            Map<String,Object> claimResponse = (Map<String,Object>)JSON.deserializeUntyped(respons2);
            
            if( claimResponse.get('ClosedDate') != null  )
            {
                String dt = String.valueOf( claimResponse.get('ClosedDate') +'Z').replaceAll('/','-');
                cs.Symbility_Claim_Closed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
            }
            if( claimResponse.get('CreationDate') != null  )
            {
                String dt = String.valueOf( claimResponse.get('CreationDate') +'Z').replaceAll('/','-');
                cs.Symbility_Claim_Creation_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
            }
            
            cs.Symbility_Claim_Status__c = String.valueOf(claimResponse.get('Status'));
            if( claimResponse.get('LossDate') != null  )
            {
                String dt = String.valueOf( claimResponse.get('LossDate') +'Z').replaceAll('/','-');
                cs.Date_of_Loss__c = Date.valueOf( dt.replaceAll('T',' ')); 
            }
            
            if(cs.RecordTypeId ==  enggRecordTypeId)
            {
                cs.Claim_Number__c = String.valueOf(claimResponse.get('Number'));  
            }else
            {
                cs.Claim__c =  String.valueOf(claimResponse.get('Number'));
            }
            
            if(String.valueOf(claimResponse.get('LossType')) == 'Break-In') { cs.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Deodorization') { cs.Type_of_Loss__c = 'Other'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Fire Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Puff Back') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Sewer BackUp') { cs.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Smoke Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Soot Damage') { cs.Type_of_Loss__c = 'Fire'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Storm Damage') { cs.Type_of_Loss__c = 'Wind'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Vandalism') { cs.Type_of_Loss__c = 'Vandalism'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Water Damage') { cs.Type_of_Loss__c = 'Water'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'Windstorm Damage') { cs.Type_of_Loss__c = 'Hurricane'; }
                else if(String.valueOf(claimResponse.get('LossType')) == 'WINDSTORM') { cs.Type_of_Loss__c = 'Hurricane'; }
                    else { cs.Type_of_Loss__c = 'Other'; }
            
            cs.CAT_CODE__C = String.valueOf(claimResponse.get('CatastropheNumber'));
            cs.Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName')) +' '+String.valueOf(claimResponse.get('InsuredLastName'));
            cs.Secondary_Policyholder_Owner_Name__c = String.valueOf(claimResponse.get('InsuredFirstName2')) +' '+String.valueOf(claimResponse.get('InsuredLastName2'));
            cs.Policyholder_Phone__c = String.valueOf(claimResponse.get('InsuredHomePhone'));
            cs.Policyholder_Mobile_Phone__c = String.valueOf(claimResponse.get('InsuredMobilePhone'));
            cs.Policyholder_Point_of_Contact_Email__c = String.valueOf(claimResponse.get('InsuredEmail'));
            
            
            
            Map<String,Object> insuredContactResponse = (Map<String,Object>)claimResponse.get('InsuredContact'); 
            if(insuredContactResponse != null)
            {
                if(insuredContactResponse.keySet().contains('User') )
                {
                    if(  insuredContactResponse.get('User') !=null )
                    {
                        Map<String,Object> userResponse = (Map<String,Object>)insuredContactResponse.get('User');
                        if( userResponse != null )
                        {
                            String Adjuster_Name = '';  
                            if(  userResponse.get('FirstName')!=null  ) 
                            {   
                                Adjuster_Name = String.valueOf(userResponse.get('FirstName')) +' '; 
                            }   
                            if(  userResponse.get('LastName')!=null  )  
                            {   
                                Adjuster_Name = Adjuster_Name + String.valueOf(userResponse.get('LastName'));   
                            }   
                            cs.Adjuster_Name__c = Adjuster_Name;
                            //cs.Adjuster_Name__c = String.valueOf(userResponse.get('FirstName')) +' '+ String.valueOf(userResponse.get('LastName'));
                            cs.Adjuster_Phone__c = String.valueOf(  userResponse.get('Phone') );
                            cs.Adjuster_Email__c = String.valueOf(  userResponse.get('Email') ); 
                        }
                        
                    }
                    
                }
            }
            
            
            if( claimResponse.get('LossAddress') != null )
            {
                Map<String,Object> lossAddress = (Map<String,Object>)claimResponse.get('LossAddress');
                
                cs.Street_Address__c = String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) ;
                cs.City__c = String.valueOf(lossAddress.get('City'));
                cs.State__c = String.valueOf(lossAddress.get('State'));
                cs.Zip_code__c = String.valueOf(lossAddress.get('ZipCode'));
                
                String address =  String.valueOf(  lossAddress.get('Line1') ) + ' '+String.valueOf(  lossAddress.get('Line2') ) + ' ' ;
                address = address +  String.valueOf(  lossAddress.get('City') )+ ' '+String.valueOf(  lossAddress.get('State') ) + ' ';
                address = address +  String.valueOf(  lossAddress.get('Country') )+ ', '+String.valueOf(  lossAddress.get('ZipCode') );
                cs.Loss_Address__c = address;
            }
            else if(  claimResponse.get('InsuredAddress') != null ) {
                Map<String,Object> addressResponse = (Map<String,Object>)claimResponse.get('InsuredAddress');
                
                cs.Street_Address__c = String.valueOf(  addressResponse.get('Line1') ) + ' '+String.valueOf(  addressResponse.get('Line2') ) ;
                cs.City__c = String.valueOf(addressResponse.get('City'));
                cs.State__c = String.valueOf(addressResponse.get('State'));
                cs.Zip_code__c = String.valueOf(addressResponse.get('ZipCode'));
                
            }
            
            cs.Details_of_loss__c = String.valueOf(claimResponse.get('Cause'));
            cs.Description_of_Loss_Area_s_Impacted__c = String.valueOf(claimResponse.get('Cause'));
            cs.Policy_Number__c = String.valueOf(claimResponse.get('PolicyNumber'));
            if(claimResponse.get('Type') !=null)
            {
                list<Object> types = (list<Object>) claimResponse.get('Type') ;
                if( types.size()>0 )
                {
                    cs.Policy_Type__c = String.valueOf(types[0]);
                }
            }
            if( claimResponse.get('PolicyStartDate') != null  )
            {
                String dt = String.valueOf( claimResponse.get('PolicyStartDate') +'Z').replaceAll('/','-');
                cs.Effective_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
            }
            if( claimResponse.get('PolicyEndDate') != null  )
            {
                String dt = String.valueOf( claimResponse.get('PolicyEndDate') +'Z').replaceAll('/','-');
                cs.Expiration_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
            }
            cs.Deductible_Amount__c = Double.valueOf(claimResponse.get('FlatDeductible'));
            
            
            
            
            cs.Assignment_Updated__c  =  DateTime.now();
           // cs.Description = description;
           	INSERT logAPIResponseList;
            System.debug('ID UPDATE::: '+cs.Id);
            update cs;
            
        }
    }
}