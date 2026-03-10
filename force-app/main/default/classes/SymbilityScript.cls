global class SymbilityScript  implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{
    
    global String token;
    global list<Case> casesToUpdate = new list<Case>();
    global list<Case> start(Database.BatchableContext BC)  {
        list<Case> cases = [SELECT Id,CaseNumber,Created_Date__c,PRN_Accepted_Date__c,Contractor_Assignment_Date__c,Date_and_Time_Vendor_Accepted__c,
                            Scheduled_Inspection_Date__c,InspectionScheduledUserDate__c,Date_and_Time_of_Inspection__c,Date_Inspected__c,
                            InspectionPerformedUserDate__c,MitigationWorkStartedDate__c, MitigationWorkStartedUserDate__c,MitigationWorkCompletedDate__c,
                            MitigationWorkCompletedUserDate__c,QA_Review_Completion__c,JobScheduledUserDate__c,Job_Not_Sold_Date__c,Job_Started_Date__c,
                            JobStartedUserDate__c,Job_Completed_Date__c,JobCompletedUserDate__c,JobScheduledJobStartDate__c,JobScheduledJobCompleteDate__c,
                            AssignmentCompletedDate__c,Date_and_Time_Cancelled__c,AssignmentReopenedDate__c, Insured_Contacted_Date__c,
                            Estimate_Ready_For_Review_Date__c,Symbility_Claim_Closed_Date__c,Symbility_Claim_Creation_Date__c,Date_of_Loss__c,Effective_Date__c,
                            Expiration_Date__c,Symbility_Claim_Id__c,Symbility_Assignment_Id__c
                            FROM Case WHERE  Symbility_Claim_Id__c!=null AND Symbility_Assignment_Id__c!=null ];
        String token1 = SymbilityWebServiceHelper.getToken();
        token=token1;
        system.debug('-token-'+token);
        return cases;
    }
    
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        
        String assignment_companyName = '';String parent_companyName = '';
        String SymbilityEndPoint = Label.SymbilityEndPoint;
        Case cs = caseList[0];
        String url = SymbilityEndPoint +'claims/'+cs.Symbility_Claim_Id__c + '/assignments/' + cs.Symbility_Assignment_Id__c;
        if(token !=null) {
            String respons = CallSymbilityAPI.callGet(url, token);
            System.debug('respons'+respons);
            
            if( respons != null ) {
                Map<String,Object> assigment_response = (Map<String,Object>)JSON.deserializeUntyped(respons);
                if(  assigment_response.get('Assignee') != null )   {
                    Map<String,Object> assignee = (Map<String,Object>)assigment_response.get('Assignee');
                    assignment_companyName  = String.valueOf( assignee.get('CompanyName') );
                }  
                if(  assigment_response.get('AssignedBy') != null )   {
                    Map<String,Object> assignee = (Map<String,Object>)assigment_response.get('AssignedBy');
                    parent_companyName  = String.valueOf( assignee.get('CompanyName') );
                }
                if( assignment_companyName == 'Preferred Repair Network, LLC' && cs.Created_Date__c ==null )   {
                    if( assigment_response.get('AssignmentSentDate') != null  )    {
                        String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                        cs.Created_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('AssignmentReceivedDate') != null  && cs.PRN_Accepted_Date__c ==null )     {
                        String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                        cs.PRN_Accepted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                }
                else
                {
                    if( assigment_response.get('AssignmentSentDate') != null   && cs.Contractor_Assignment_Date__c ==null  )     {
                        String dt = String.valueOf( assigment_response.get('AssignmentSentDate') +'Z').replaceAll('/','-');
                        cs.Contractor_Assignment_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                    if( assigment_response.get('AssignmentReceivedDate') != null  && cs.Date_and_Time_Vendor_Accepted__c ==null  )   {
                        String dt = String.valueOf( assigment_response.get('AssignmentReceivedDate') +'Z').replaceAll('/','-');
                        cs.Date_and_Time_Vendor_Accepted__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                    }
                }
                if( assigment_response.get('InspectionScheduledDate') != null  && cs.Scheduled_Inspection_Date__c ==null  )   {
                    String dt = String.valueOf( assigment_response.get('InspectionScheduledDate') +'Z').replaceAll('/','-');
                    cs.Scheduled_Inspection_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionScheduledUserDate') != null   && cs.InspectionScheduledUserDate__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('InspectionScheduledUserDate') +'Z').replaceAll('/','-');
                    cs.InspectionScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionAppointmentDate') != null   && cs.Date_and_Time_of_Inspection__c ==null )    {
                    String dt = String.valueOf( assigment_response.get('InspectionAppointmentDate') +'Z').replaceAll('/','-');
                    cs.Date_and_Time_of_Inspection__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionPerformedDate') != null  && cs.Date_Inspected__c ==null  ) {
                    String dt = String.valueOf( assigment_response.get('InspectionPerformedDate') +'Z').replaceAll('/','-');
                    cs.Date_Inspected__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InspectionPerformedUserDate') != null   && cs.InspectionPerformedUserDate__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('InspectionPerformedUserDate') +'Z').replaceAll('/','-');
                    cs.InspectionPerformedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkStartedDate') != null   && cs.MitigationWorkStartedDate__c ==null )  {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkStartedDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkStartedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkStartedUserDate') != null   && cs.MitigationWorkStartedUserDate__c ==null)  {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkStartedUserDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkCompletedDate') != null   && cs.MitigationWorkCompletedDate__c ==null)  {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('MitigationWorkCompletedUserDate') != null  && cs.MitigationWorkCompletedUserDate__c ==null )  {
                    String dt = String.valueOf( assigment_response.get('MitigationWorkCompletedUserDate') +'Z').replaceAll('/','-');
                    cs.MitigationWorkCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                
                if( assigment_response.get('EstimateCompletedDate') != null  && cs.QA_Review_Completion__c ==null )    {
                    String dt = String.valueOf( assigment_response.get('EstimateCompletedDate') +'Z').replaceAll('/','-');
                    cs.QA_Review_Completion__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }               
                
                if( assigment_response.get('JobScheduledUserDate') != null  && cs.JobScheduledUserDate__c ==null )     {
                    String dt = String.valueOf( assigment_response.get('JobScheduledUserDate') +'Z').replaceAll('/','-');
                    cs.JobScheduledUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobNotSoldDate') != null   && cs.Job_Not_Sold_Date__c ==null)   {
                    String dt = String.valueOf( assigment_response.get('JobNotSoldDate') +'Z').replaceAll('/','-');
                    cs.Job_Not_Sold_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobStartedDate') != null  && cs.Job_Started_Date__c ==null )    {
                    String dt = String.valueOf( assigment_response.get('JobStartedDate') +'Z').replaceAll('/','-');
                    cs.Job_Started_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobStartedUserDate') != null  && cs.JobStartedUserDate__c ==null )      {
                    String dt = String.valueOf( assigment_response.get('JobStartedUserDate') +'Z').replaceAll('/','-');
                    cs.JobStartedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobCompletedDate') != null  && cs.Job_Completed_Date__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('JobCompletedDate') +'Z').replaceAll('/','-');
                    cs.Job_Completed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobCompletedUserDate') != null  && cs.JobCompletedUserDate__c ==null )  {
                    String dt = String.valueOf( assigment_response.get('JobCompletedUserDate') +'Z').replaceAll('/','-');
                    cs.JobCompletedUserDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobScheduledJobStartDate') != null  && cs.JobScheduledJobStartDate__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('JobScheduledJobStartDate') +'Z').replaceAll('/','-');
                    cs.JobScheduledJobStartDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('JobScheduledJobCompleteDate') != null  && cs.JobScheduledJobCompleteDate__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('JobScheduledJobCompleteDate') +'Z').replaceAll('/','-');
                    cs.JobScheduledJobCompleteDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('AssignmentCompletedDate') != null  && cs.AssignmentCompletedDate__c ==null )  {
                    String dt = String.valueOf( assigment_response.get('AssignmentCompletedDate') +'Z').replaceAll('/','-');
                    cs.AssignmentCompletedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('AssignmentCancelledDate') != null  && cs.Date_and_Time_Cancelled__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('AssignmentCancelledDate') +'Z').replaceAll('/','-');
                    cs.Date_and_Time_Cancelled__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('AssignmentReopenedDate') != null  && cs.AssignmentReopenedDate__c ==null )  {
                    String dt = String.valueOf( assigment_response.get('AssignmentReopenedDate') +'Z').replaceAll('/','-');
                    cs.AssignmentReopenedDate__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('InsuredContactedDate') != null  && cs.Insured_Contacted_Date__c ==null )  {
                    String dt = String.valueOf( assigment_response.get('InsuredContactedDate') +'Z').replaceAll('/','-');
                    cs.Insured_Contacted_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( assigment_response.get('EstimateReadyForReviewDate') != null  && cs.Estimate_Ready_For_Review_Date__c ==null )   {
                    String dt = String.valueOf( assigment_response.get('EstimateReadyForReviewDate') +'Z').replaceAll('/','-');
                    cs.Estimate_Ready_For_Review_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                
            }
            
            String claimUrl =     SymbilityEndPoint +'claims/'+cs.Symbility_Claim_Id__c;  
            String respons2 = CallSymbilityAPI.callGet(claimUrl, token);
            if( respons2 != null ) {
                Map<String,Object> claimResponse = (Map<String,Object>)JSON.deserializeUntyped(respons2);
                if( claimResponse.get('ClosedDate') != null  && cs.Symbility_Claim_Closed_Date__c ==null  )   {
                    String dt = String.valueOf( claimResponse.get('ClosedDate') +'Z').replaceAll('/','-');
                    cs.Symbility_Claim_Closed_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( claimResponse.get('CreationDate') != null  && cs.Symbility_Claim_Creation_Date__c ==null  )    {
                    String dt = String.valueOf( claimResponse.get('CreationDate') +'Z').replaceAll('/','-');
                    cs.Symbility_Claim_Creation_Date__c = DateTime.valueOfGmt( dt.replaceAll('T',' '));
                }
                if( claimResponse.get('LossDate') != null  && cs.Date_of_Loss__c ==null  )     {
                    String dt = String.valueOf( claimResponse.get('LossDate') +'Z').replaceAll('/','-');
                    cs.Date_of_Loss__c = Date.valueOf( dt.replaceAll('T',' ')); 
                }
                if( claimResponse.get('PolicyStartDate') != null  && cs.Effective_Date__c ==null  )    {
                    String dt = String.valueOf( claimResponse.get('PolicyStartDate') +'Z').replaceAll('/','-');
                    cs.Effective_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                }
                if( claimResponse.get('PolicyEndDate') != null  && cs.Expiration_Date__c ==null  )    {
                    String dt = String.valueOf( claimResponse.get('PolicyEndDate') +'Z').replaceAll('/','-');
                    cs.Expiration_Date__c = Date.valueOf( dt.replaceAll('T',' ')); 
                }
                
            }
            
            
            casesToUpdate.add(cs);
            System.debug('casesToUpdate'+casesToUpdate);
        }
        
        
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
        System.debug('casesToUpdate'+casesToUpdate);
        if(casesToUpdate.size()>0) {
            //update casesToUpdate;
            List<Database.SaveResult> updateResults = Database.update(casesToUpdate, false);
            for(Integer i=0;i<updateResults.size();i++){
                if (updateResults.get(i).isSuccess()){
                    updateResults.get(i).getId();
                    
                }else if (!updateResults.get(i).isSuccess()){
                    // DML operation failed
                    Database.Error error = updateResults.get(i).getErrors().get(0);
                    String failedDML = error.getMessage();
                    casesToUpdate.get(i);//failed record from the list
                    system.debug('Failed ID'+casesToUpdate.get(i).Id);
                }
            }
            
        }
    }
    
}