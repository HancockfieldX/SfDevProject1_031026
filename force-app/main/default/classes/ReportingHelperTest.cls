@isTest
public class ReportingHelperTest {
    
    @isTest
    public static void m1(){
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        
        Case_MRN_Program_Manager_Setup__c  setting1 = new Case_MRN_Program_Manager_Setup__c();
        setting1.Assignment_Order__c = 1;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        setting1.Current_Case_Count__c = 0;
        setting1.Program_Manager__c = 'Kelly West';
        setting1.Number_Of_Cases__c = 2;
        insert setting1;
        
        
        Case_Engineer_Program_Manager_Assignment__c  setting2 = new Case_Engineer_Program_Manager_Assignment__c();
        setting2.Assignment_Order__c = 1;
        setting2.Account_Name__c = 'American Integrity Insurance Co';
        setting2.Name = 'American Integrity Insurance Co';
        setting2.Current_Case_Count__c = 0;
        setting2.Program_Manager__c = 'Kelly West';
        setting2.Number_Of_Cases__c = 2;
        insert setting2;
        
        
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Service_Territory_Zip__c = '34995';
        service.Service_Territory_Zip2__c = '34996'; 
        service.Unverified_Zip_Codes_1__c = '34996';
        service.Unverified_Zip_Codes_2__c = '34996';
        insert service;
        Case caseRec = new Case();
        caseRec.Workflow_Status__c = 'New';
        caseRec.Link_to_Claim_System__c = 'Test';
        caseRec.Claim_Number__c = 'CDP-265461';
        caseRec.AccountId = a.Id;
        caseRec.MFN__c = '41564-56';
        caseRec.Claim__c = 'CC12345';
        caseRec.Subject = 'New Claim';
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Zip_code__c = '11111';
        caseRec.Initial_Contact_Date__c = DateTime.now();
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now();
        caseRec.Date_Inspected__c = DateTime.now();
        caseRec.Planned_Inspection_Date__c = DateTime.now();
        caseRec.Underwriting_Company__c = 'Southern Fidelity Insurance Company';
        caseRec.Task_Due_Date__c = System.today();
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.Service_Provider__c = service.Id;
        caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'General Contractor'; // 
        insert caseRec;
        StopTriggerRecursion.updateReporting = true;
        
        caseRec.Program_Manager__c = 'Greg Nelsen';
        caseRec.PRN_Claim_Status__c = 'Estimate in QA';
        update caseRec;
        List<Case> newList = new List<Case>();
        Map<Id, Case> oldMap = new Map<Id, Case>();
        newList.add(caseRec);
        oldMap.put(caseRec.Id,caseRec);
        Database.executeBatch( new ReportingBatchHelper(newList, oldMap) );
        StopTriggerRecursion.updateReporting = true;
        newList.clear();
        oldMap.clear();
        newList.add(caseRec);
        caseRec.Program_Manager__c = 'Danny Frazier';
        caseRec.PRN_Claim_Status__c = 'Awaiting Payment';
        update caseRec;
        
        oldMap.put(caseRec.Id,caseRec);
        Database.executeBatch( new ReportingBatchHelper(newList, oldMap) );
        
        StopTriggerRecursion.updateReporting = true;
        newList.clear();
        oldMap.clear();
        newList.add(caseRec);
        caseRec.Program_Manager__c = 'Greg Nelsen';
        caseRec.PRN_Claim_Status__c = 'Pending Client Approval';
        update caseRec;
        
       
        oldMap.put(caseRec.Id,caseRec);
        Database.executeBatch( new ReportingBatchHelper(newList, oldMap) );
        StopTriggerRecursion.updateReporting = true;
        newList.clear();
        oldMap.clear();
        newList.add(caseRec);
        caseRec.Program_Manager__c = 'Danny Frazier';
        caseRec.PRN_Claim_Status__c = 'Estimate Approved';
        update caseRec;
        
        oldMap.put(caseRec.Id,caseRec);
        Database.executeBatch( new ReportingBatchHelper(newList, oldMap) );
        
        StopTriggerRecursion.updateReporting = true;
        caseRec.PRN_Claim_Status__c = 'Closed';
        update caseRec;
        
        newList.clear();
        oldMap.clear();
        newList.add(caseRec);
        oldMap.put(caseRec.Id,caseRec);
        Database.executeBatch( new ReportingBatchHelper(newList, oldMap) );
        
    }
}