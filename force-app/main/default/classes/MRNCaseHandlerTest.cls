@isTest
private class MRNCaseHandlerTest {
    
    @isTest
    public static void testFields() {
          Case_Engineering_Mapping__mdt csmeta = new Case_Engineering_Mapping__mdt();
        csmeta.MasterLabel = 'Test';
        csmeta.Case_Field__c = 'Claim_Number__c';
        csmeta.DeveloperName = 'Test';
        csmeta.Engineering_Field__c = 'Claim_Number__c';
        csmeta.Type__c = 'String';
        
        addUtilityClass.addAccountTest();
        
         
       /* Engineering_Program_Manager_Assignment__c  setting1 = new Engineering_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; */
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Subject_Line__c = 'New Claim';
        mrpRec.Program_Manager__c = 'April Cheek';
        mrpRec.Zip_Code__c = '12345';
        insert mrpRec;
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
        Test.startTest();
        mrpRec.Reassigned_Date__c = system.today();
        mrpRec.Accounts__c = a.Id;
        mrpRec.Date_and_Time_of_Inspection__c = DateTime.now();
        mrpRec.Zip_Code__c = '12355';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateMRNRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update mrpRec;
        TriggerContextUtility.setFirstRunFalse();
        mrpRec.Subject_Line__c = 'test'; 
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update mrpRec;
        delete mrpRec;
        Test.stopTest();
       
       // system.assertEquals('Closed', [SELECT PRN_Claim_Status__c FROM Managed_Repair_Network__c WHERE Id =: mrpRec.Id].PRN_Claim_Status__c);
    }
    @isTest
    public static void testFieldsFirstRun() {
        addUtilityClass.addAccountTest();
          
        /* Engineering_Program_Manager_Assignment__c  setting1 = new Engineering_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; */
        
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Workflow_Status__c = 'New';
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-00096928';
        mrpRec.MFN__c = '043W70H';
        mrpRec.Claim__c = 'CDP-00096928';
        mrpRec.Subject_Line__c = 'New Claim';
        mrpRec.Accounts__c = a1.Id;
        insert mrpRec;
        
        Test.startTest();
        mrpRec.Reassigned_Date__c = system.today();
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update mrpRec;
        TriggerContextUtility.setFirstRunTrue();
        mrpRec.Subject_Line__c = 'test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update mrpRec;
        Test.stopTest();
       
        //system.assertEquals('Closed', [SELECT PRN_Claim_Status__c FROM Managed_Repair_Network__c WHERE Id =: mrpRec.Id].PRN_Claim_Status__c);
    }

    @isTest
    public static void testQAStatus() {
        addUtilityClass.addAccountTest();
        
          
         /* Engineering_Program_Manager_Assignment__c  setting1 = new Engineering_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; */
        
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-0009692822';
        mrpRec.MFN__c = '023411';
        mrpRec.Claim__c = 'CDP-0009692822';
        mrpRec.Accounts__c = a1.Id;
        insert mrpRec;
        mrpRec.prn_claim_status__c = 'estimate in qa';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update mrpRec;
        //system.assertEquals(datetime.now(), [Select Assignment_entered_qa__c From Managed_repair_network__c where ID =:mrpRec.id].assignment_entered_qa__c);
    }
    @istest
    public static void workPlan() {
        addUtilityClass.addAccountTest();
        
          
        MRN_Program_Manager_Assignment__c  setting1 = new MRN_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; 
           account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-0009692822';
        mrpRec.MFN__c = '043W70H22';
        mrpRec.Claim__c = 'CDP-0009692822';
        mrpRec.Accounts__c = a1.Id;
        insert mrpRec;
        mrpRec.Work_Plan__c = 'Test';
        mrpRec.PRN_Claim_Status__c = 'Estimate Approved';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update mrpRec;
    }
        @istest
    public static void mrpUpdate() {
        addUtilityClass.addAccountTest();
        
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
          
        MRN_Program_Manager_Assignment__c  setting1 = new MRN_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; 
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-0009692822';
        mrpRec.MFN__c = '043I123';
        mrpRec.Claim__c = 'CDP-0009692822';
        mrpRec.Accounts__c = a1.Id;
        insert mrpRec;
        mrpRec.Work_Plan__c = 'Test';
        mrpRec.Program_Manager__c = 'David Stolper';
        mrpRec.PRN_Claim_Status__c = 'Estimate in QA';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update mrpRec;
        Case C = [Select ID, Work_Plan__c From Case Where Managed_Repair_Network__c = :mrpRec.Id];
        c.work_plan__c = 'test123';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        StopTriggerRecursion.updateMRNRec = true;
        update c;
    }
    
      @istest
    public static void programManagerAssignment() {
        addUtilityClass.addAccountTest();
        
        MRN_Program_Manager_Assignment__c  setting1 = new MRN_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; 
        
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
          
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        //mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'test1';
        //mrpRec.Claim__c = 'test 1';
        mrpRec.MFN__c = '043I123';
        mrpRec.Claim__c = 'testdt';
        mrpRec.Accounts__c = a1.Id;
        insert mrpRec;
        
    }
    
    
    public static testmethod void addAccountOnCase() {
        addUtilityClass.addAccountTest();
        
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
          
        MRN_Program_Manager_Assignment__c  setting1 = new MRN_Program_Manager_Assignment__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1; 
        
        Managed_Repair_Network__c mrpRec = new Managed_Repair_Network__c();
        mrpRec.Link_to_Claim_System__c = 'linkToClaimSystem';
        mrpRec.Claim_Number__c = 'CDP-0009692822';
        mrpRec.MFN__c = '043I123';
        mrpRec.Claim__c = '265702173157-970869';
        mrpRec.Accounts__c = a1.Id;
        insert mrpRec;
        
        
        Managed_Repair_Network__c mrpRec1 = new Managed_Repair_Network__c();
        mrpRec1.Link_to_Claim_System__c = 'linfykToClaimSystem';
        mrpRec1.Claim_Number__c = 'CDP-0009692822';
        mrpRec1.MFN__c = '043I123ukh';
        mrpRec1.Claim__c = '265702173157-970869';
        mrpRec1.Accounts__c = a1.Id;
        insert mrpRec1;
    }
    
}