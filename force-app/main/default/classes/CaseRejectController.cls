public class CaseRejectController {
    
    @AuraEnabled
    public static String rejectCase(String recordId, String reason )
    {
        String selects = '';
        String objectName = 'Case';
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('Case'))
        {
             list<Case> existingCases = [SELECT id FROM Case WHERE id=:recordId];
        if(!existingCases.isEmpty())
        {
            String caseId = existingCases[0].Id;
            // Get a map of field name and field token
            Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
            list<string> selectFields = new list<string>();
            selectFields.add('Service_Provider__r.Name');
            
            if (fMap != null){
                for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                    Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                    if (fd.isCreateable()){ // field is creatable
                        selectFields.add(fd.getName());
                    }
                }
            }
            
            if (!selectFields.isEmpty()){
                for (string s:selectFields){
                    selects += s + ',';
                }
                if (selects.endsWith(',')){selects = selects.substring(0,selects.lastIndexOf(','));}
                
            }
            String query = 'SELECT Id,' + selects + ' FROM ' + objectName + ' WHERE id = \''+caseId+'\'';   
            list<Case> cases = Database.query(query);
            Case cs = cases[0];
            System.debug('cs'+cs.Id);
            Id oldId = cs.Id;
            Id oldMrnId = cs.Managed_Repair_Network__c;
            String mfn = cs.MFN__c;
            String AccountId = cs.AccountId;
            Case newCase = cs;
            cs.PRN_Claim_Status__c = 'Closed';
            cs.R__c = true;
            cs.Rejected_Reason_Note__c = reason; 
            if(  cs.MFN__c != null &&  cs.MFN__c != '' )
            {
                cs.MFN__c = mfn + '-' +cs.Service_Provider__r.Name; 
            }
            if(cs.Service_Provider__c == null)
            {
                cs.MFN__c = null;
            }
            cs.Date_and_Time_Rejected__c = DateTime.now();        
            cs.Vendor_Access_Encrypted_Id__c = null;
            update cs;
            newCase.Id = null;
            newCase.status = 'New';
            newCase.Service_Provider__c = null;
            newCase.Previous_Service_Provider_That_Cancelled__c = cs.Service_Provider__r.Name;
            newCase.Previous_Reassigned_Case__c = oldId;
            newCase.Previous_Reassigned_MRN__c = oldMrnId;
            newCase.prn_claim_status__c = 'New';
            newCase.Managed_Repair_Network__c = null;
            newCase.Date_and_Time_Vendor_Accepted__c = null;
            newCase.Initial_Contact_Date__c = null;
            newCase.Date_and_Time_Inspection_Changed_Reason__c = null;
            newCase.Date_and_Time_Cancelled__c = null;
            newCase.Job_Started_Date__c = null;
            newCase.Job_Sold_Date__c = null;
            newCase.Job_Completed_Date__c = null;
            newCase.Scheduled_Inspection_Date__c = null;
            newCase.Date_and_Time_of_Inspection__c =null;
            if(  cs.MFN__c != null &&  cs.MFN__c != '' )
            {
                newCase.MFN__c = mfn;
            }
            newCase.Job_Not_Sold_Date__c = null;
            newCase.Job_Not_Sold_Reason__c = null;
            newCase.Date_and_Time_Rejected__c = null;
            newCase.Case_Accepted_By_Contactor__c = false;
            newCase.Assignment_Entered_Queue__c = null;
            newCase.JobStartedUserDate__c = null;
            newCase.Estimate_Uploaded__c = null;
            newCase.JobStartedUserDate__c = null;
            newCase.QA_Approval_Date__c = null;
            newCase.Rejected_Reason_Note__c = null;
            newCase.JobCompletedUserDate__c = null;
            newCase.Date_Inspected__c = null;
            newCase.InspectionPerformedUserDate__c = null;
            newCase.QA_Review_Completion__c = null;
            newCase.Reassignment__c = null;
            newCase.MitigationWorkStartedDate__c = null;
            newCase.InspectionScheduledUserDate__c = null;
            newCase.MitigationWorkStartedUserDate__c = null;
            newCase.MitigationWorkCompletedDate__c = null;
            newCase.JobScheduledUserDate__c = null;
            newCase.MitigationWorkCompletedUserDate__c = null;
            newCase.JobScheduledJobStartDate__c = null;
            newCase.AssignmentCompletedDate__c = null;
            newCase.JobScheduledJobCompleteDate__c = null;
            newCase.Date_Assignment_Email_Sent_to_Vendor__c = null;
            newCase.AssignmentReopenedDate__c = null;
            newCase.Last_Note_By_Vendor__c = null;
            newCase.MRN_Cancelled_And_Not_Reassigned_Time_Tr__c = DateTime.now().addHours(4);
            newCase.Case_Origins__c	 = 'Rejected Case';
            newCase.Contractor__c = null;
            insert newCase;
            
            updateaccountonCase(newCase.Id,AccountId);
            
            
            list<Managed_Repair_Network__c> newMrns = [SELECT id,Case__c FROM Managed_Repair_Network__c WHERE Case__c=:newCase.Id 
                                                      ORDER BY CreatedDate desc LIMIT 1];
            if(newMrns.size()>0)
            {
                Managed_Repair_Network__c mrn = newMrns[0];
                mrn.Case_Origins__c = 'Rejected MRP';
                update mrn;
            }
            
            System.debug('Previous_Reassigned'+newCase.Previous_Reassigned_Case__c);            
            System.debug('id='+newCase.id+', PRN_Claim_Status__c='+newCase.PRN_Claim_Status__c);
            if( newCase.Id != null )
            {
                return newCase.Id;
            }
            else
            {
                return null;
            }
            
        }
        
        return null;
        }
        else
        {
             list<Managed_Repair_Network__c> mrns = [SELECT id,Case__c FROM Managed_Repair_Network__c WHERE id=:recordId];
        if(!mrns.isEmpty())
        {
            String caseId = mrns[0].Case__c;
            // Get a map of field name and field token
            Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
            list<string> selectFields = new list<string>();
            selectFields.add('Service_Provider__r.Name');
            
            if (fMap != null){
                for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                    Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                    if (fd.isCreateable()){ // field is creatable
                        selectFields.add(fd.getName());
                    }
                }
            }
            
            if (!selectFields.isEmpty()){
                for (string s:selectFields){
                    selects += s + ',';
                }
                if (selects.endsWith(',')){selects = selects.substring(0,selects.lastIndexOf(','));}
                
            }
            String query = 'SELECT Id,' + selects + ' FROM ' + objectName + ' WHERE id = \''+caseId+'\'';  
            
            list<Case> cases = Database.query(query);
            Case cs = cases[0];
            Id oldId = cs.Id;
            Id oldMrnId = cs.Managed_Repair_Network__c;
            String mfn = cs.MFN__c;
            String AccountId = cs.AccountId;
            Case newCase = cs;
            cs.PRN_Claim_Status__c = 'Closed';
            cs.R__c = true;
            cs.Rejected_Reason_Note__c = reason; 
            if(  cs.MFN__c != null &&  cs.MFN__c != '' )
            {
                cs.MFN__c = mfn + '-' +cs.Service_Provider__r.Name; 
            }
            
            if(cs.Service_Provider__c == null)
            {
                cs.MFN__c = null;
            }
            cs.Date_and_Time_Rejected__c = DateTime.now();        
            cs.Vendor_Access_Encrypted_Id__c = null;
            update cs;
            newCase.Id = null;
            newCase.status = 'New';
            newCase.Service_Provider__c = null;
            newCase.Previous_Service_Provider_That_Cancelled__c = cs.Service_Provider__r.Name;
            newCase.Previous_Reassigned_Case__c = oldId;
            newCase.Previous_Reassigned_MRN__c = oldMrnId;
            System.debug('Previous_Reassigned'+newCase.Previous_Reassigned_Case__c);
            newCase.prn_claim_status__c = 'New';
            newCase.Managed_Repair_Network__c = null;
            newCase.Date_and_Time_Vendor_Accepted__c = null;
            newCase.Initial_Contact_Date__c = null;
            newCase.Date_and_Time_Inspection_Changed_Reason__c = null;
            newCase.Date_and_Time_Cancelled__c = null;
            newCase.Job_Started_Date__c = null;
            newCase.Job_Sold_Date__c = null;
            newCase.Job_Completed_Date__c = null;
            newCase.Scheduled_Inspection_Date__c = null;
            newCase.Date_and_Time_of_Inspection__c =null;
            if(  cs.MFN__c != null &&  cs.MFN__c != '' )
            {
                newCase.MFN__c = mfn;
            }
            newCase.Job_Not_Sold_Date__c = null;
            newCase.Job_Not_Sold_Reason__c = null;
            newCase.Date_and_Time_Rejected__c = null;
            newCase.Case_Accepted_By_Contactor__c = false;
            newCase.Assignment_Entered_Queue__c = null;
            newCase.JobStartedUserDate__c = null;
            newCase.Estimate_Uploaded__c = null;
            newCase.JobStartedUserDate__c = null;
            newCase.QA_Approval_Date__c = null;
            newCase.Rejected_Reason_Note__c = null;
            newCase.JobCompletedUserDate__c = null;
            newCase.Date_Inspected__c = null;
            newCase.InspectionPerformedUserDate__c = null;
            newCase.QA_Review_Completion__c = null;
            newCase.Reassignment__c = null;
            newCase.MitigationWorkStartedDate__c = null;
            newCase.InspectionScheduledUserDate__c = null;
            newCase.MitigationWorkStartedUserDate__c = null;
            newCase.MitigationWorkCompletedDate__c = null;
            newCase.JobScheduledUserDate__c = null;
            newCase.MitigationWorkCompletedUserDate__c = null;
            newCase.JobScheduledJobStartDate__c = null;
            newCase.AssignmentCompletedDate__c = null;
            newCase.JobScheduledJobCompleteDate__c = null;
            newCase.Date_Assignment_Email_Sent_to_Vendor__c = null;
            newCase.AssignmentReopenedDate__c = null;
            newCase.Last_Note_By_Vendor__c = null;
            newCase.Case_Origins__c	 = 'Rejected Case';
            newCase.Contractor__c = null;
            newCase.MRN_Cancelled_And_Not_Reassigned_Time_Tr__c = DateTime.now().addHours(4);
            insert newCase;
            
            updateaccountonCase(newCase.Id,AccountId);
            
            list<Managed_Repair_Network__c> newMrns = [SELECT id,Case__c FROM Managed_Repair_Network__c WHERE Case__c=:newCase.Id 
                                                      ORDER BY CreatedDate desc LIMIT 1];
            if(newMrns.size()>0)
            {
                Managed_Repair_Network__c mrn = newMrns[0];
                mrn.Case_Origins__c = 'Rejected MRP';
                update mrn;
            }
            
            System.debug('Previous_Reassigned'+newCase.Previous_Reassigned_Case__c);
            System.debug('id='+newCase.id+', PRN_Claim_Status__c='+newCase.PRN_Claim_Status__c);
            System.debug('id='+cs.id+', PRN_Claim_Status__c='+cs.PRN_Claim_Status__c);
            list<Managed_Repair_Network__c> newMRN = [SELECT id,Case__c FROM Managed_Repair_Network__c WHERE Case__c=:newCase.Id];
            if(! newMRN.isEmpty() )
            {
                return newMRN[0].Id;
            }
            else
            {
                return null;
            }
            
        }
        
        return null;
        }
       
    }
    
    @future(callout=true)
    public static void updateaccountonCase(String CaseId,String AccountId) {
        
        Case cs = new Case();
        cs.AccountId = AccountId;
        cs.Id = caseId;
        update cs;
        
    }
    
    
}