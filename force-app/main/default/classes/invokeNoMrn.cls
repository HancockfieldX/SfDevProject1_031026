public class invokeNoMrn {
	/**
    @InvocableMethod
    public static void MRNCreate(List<ID> CaseIds){
                    List<Case> cases =  [Select policyholder_phone__c, reassigned_date__c, contractor__c,Claim__c,Invoice_to__c,Bill_to__c,Invoice_Number_MFN__c,Invoice_Received_MRN__c,Invoice_Sent_MRN__c,Invoice_Amount__c,AR_Notes__c,Check_Number__c,Payment_Amount__c,Payment_Date_QB__c,service_provider__c, Insured__c,Job_Type__c,AccountId,Program_Manager__c,Date_of_Loss_MRN__c,Loss_Type__c,Work_Type__c,Claim_Job_type__c,
                                     Adjuster_Name__c,Adjuster_Email__c,adjuster_phone__c,Description_of_Loss_Area_s_Impacted__c,Representative_Name__c,Representative_Phone_Number__c,
                                     Policyholder_Owner_Name__c,Street_Address__c,City__c,State_MRN__c,Zip_code__c,Project_Manager_Phone__c,Project_Manager_Email__c,Project_Manager__c,
                                     estimate_Amount__c,Estimate_Uploaded__c,Deductible_Amount__c,Total__c,Payment_Amount_QB__c,Assignment_Entered_Queue__c,Date_and_Time_Vendor_Accepted__c,
                                     Initial_Contact_Date__c, date_inspected__c, Job_Sold_Date__c, Job_Not_Sold_Date__c, Job_Started_Date__c, Job_Completed_Date__c, 
                                     Job_Not_Sold_Reason__c, QA_Approval_Date__c, Assignment_Cancellation_Date__c, Date_and_Time_Rejected__c, Reassignment__c, Scheduled_Inspection_Date__c, Quality_Issues_found__c,
                                     Date_Returned__c, QA_Approval__c, Corrected_Estimate_Amount__c, QA_Reviewer__c, QA_Review_Completion__c, Date_Corrected_Estimate_Sent_To_Carrier__c, Policy_Type__c, Policy_Number__c, inception_date__c, Effective_Date__c, 
                                     Expiration_Date__c, Policy_Limit__c, Created_Date__c, file_status__C, workflow_status__c, link_to_claim_system__c, prn_claim_status__c, mfn__c, subject,Managed_Repair_Network__c
                                     FROM Case Where ID In: CaseIds AND Managed_Repair_Network__C = null];
        List<Managed_Repair_Network__c> man = new List<Managed_Repair_Network__c>();
        for (Case cas : cases){
             	Managed_Repair_Network__c C = new Managed_Repair_Network__c();                
                c.Claim__c = cas.claim__c;
                c.Insured__c = cas.insured__c;
                c.Job_Type__c = cas.Job_Type__c;
                c.Accounts__c = cas.AccountId;
                c.Program_Manager__c = cas.Program_Manager__c;
                c.Date_of_Loss__c =	cas.Date_of_Loss_MRN__c;
                c.Loss_Type__c =  cas.Loss_Type__c;
                c.Work_Type__c = cas.Work_Type__c;
                c.Claim_Job_type__c = cas.Claim_Job_Type__c;
                c.Adjuster_Name__c =  cas.Adjuster_Name__c;
                c.Adjuster_Email__c =  cas.Adjuster_Email__c;
                c.adjuster_phone__c = cas.Adjuster_Phone__c;
                c.Description_of_Loss_Area_s_Impacted__c = cas.Description_of_Loss_Area_s_Impacted__c;
                c.Representative_Name__c = cas.Representative_Name__c;
                c.Representative_Phone_Number__c = cas.Representative_Phone_Number__c;
                c.Policy_holder__c = cas.Policyholder_Owner_Name__c ;
                c.Address__c =  cas.Street_Address__c;
                c.City__c = cas.City__c;
                c.State__c = cas.State_MRN__c;
                c.Zip_postal_code__c = cas.Zip_code__c;
                c.Project_Manager_Phone__c = cas.Project_Manager_Phone__c;
                c.Project_Manager_Email__c =  cas.Project_Manager_Email__c;
                c.Project_Manager__c = cas.Project_Manager__c;
                c.estimate_Amount__c =  cas.estimate_Amount__c;
                c.Estimate_Uploaded__c = cas.Estimate_Uploaded__c;
                c.Deductible_Amount__c = cas.Deductible_Amount__c;
                c.Total__c = cas.Total__c;
                c.Payment_Amount_QB__c = cas.Payment_Amount_QB__c;
                c.Assignment_Entered_Queue__c = cas.Assignment_Entered_Queue__c;
                c.Date_and_Time_Vendor_Accepted__c =  cas.Date_and_Time_Vendor_Accepted__c;
                c.Initial_Contact_Date__c = cas.Initial_Contact_Date__c;
                c.date_inspected__c =  cas.date_inspected__c;
                c.Job_Sold_Date__c = cas.Job_Sold_Date__c;
                c.Job_Not_Sold_Date__c = cas.Job_Not_Sold_Date__c;
                c.Job_Started_Date__c =  cas.Job_Started_Date__c;
                c.Job_Completed_Date__c =  cas.Job_Completed_Date__c;
                c.Job_Not_Sold_Reason__c = cas.Job_Not_Sold_Reason__c;
                c.QA_Approval_Date__c =  cas.QA_Approval_Date__c;
                c.Assignment_Cancellation_Date__c =  cas.Assignment_Cancellation_Date__c;
                c.Date_and_Time_Rejected__c =  cas.Date_and_Time_Rejected__c;
                c.Reassignment__c = cas.Reassignment__c;
                c.reassigned_date__c = cas.reassigned_date__c;
                c.Scheduled_Inspection_Date__c =  cas.Scheduled_Inspection_Date__c;
                c.Quality_Issues_found__c =   cas.Quality_Issues_found__c;
                c.Date_Returned__c =  cas.Date_Returned__c;
                c.QA_Approval__c = cas.QA_Approval__c;
                c.Corrected_Estimate_Amount__c = cas.Corrected_Estimate_Amount__c;
                c.QA_Reviewer__c = cas.QA_Reviewer__c;
                c.QA_Review_Completion__c =  cas.QA_Review_Completion__c;
                c.Date_Corrected_Estimate_Sent_To_Carrier__c = cas.Date_Corrected_Estimate_Sent_To_Carrier__c;
                c.Policy_Type__c = cas.Policy_Type__c;
                c.service_provider__c = cas.service_provider__c;
                c.Policy_Number__c =  cas.Policy_Number__c;
                c.inception_date__c =  cas.inception_date__c;
                c.Effective_Date__c = cas.Effective_Date__c;
                c.Expiration_Date__c = cas.Expiration_Date__c;
                c.Policy_Limit__c = cas.Policy_Limit__c;
                c.Created_Date__c = datetime.now();
                c.file_status__C = cas.file_status__c;
                c.workflow_status__c = cas.workflow_status__c;
                c.link_to_claim_system__c = cas.link_to_claim_system__c;
                c.prn_claim_status__c = cas.prn_claim_status__c;
                c.mfn__c = cas.mfn__c;
                c.contractor__c = cas.contractor__c;
                c.subject_line__c = cas.subject;
                c.policyholder_phone__c = cas.policyholder_phone__c;
                c.case__c = cas.id; 
            	c.No_Case_Automation__c = True;
            	man.add(c);
        }
        insert man;
   }
    **/
}