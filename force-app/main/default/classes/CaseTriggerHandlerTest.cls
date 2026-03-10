@isTest
private class CaseTriggerHandlerTest {
   
   /* @isTest
    public static void testPopulateParentCase() {
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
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
        caseRec.MFN__c = '41564';
        caseRec.Claim__c = 'CC12345';
        caseRec.Subject = 'New Claim';
        caseRec.Work_Plan__c = 'Test';
        caseRec.Zip_code__c = '11111';
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now();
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
        
        caseRec.Work_Plan__c = 'Test2';
        caseRec.Zip_code__c = '22222';
        caseRec.Task_Due_Date__c = System.today().addDays(3);
        caseRec.MFN__c = null;
        caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'General Contractor';
        update caseRec;
        caseRec.MFN__c = '41564';
        update caseRec;
        
        
        Case caseRec2 = new Case();
        caseRec2.Claim__c = '12345';
        caseRec2.Estimate_Amount__c = '123';
        caseRec2.RecordTypeId = mrnRecordTypeId;
        caseRec2.Service_Provider__c = service.Id;
        caseRec2.CAT_Code__c = 'test';
        caseRec2.claim_job_type__c = 'Tree Removal'; 
        insert caseRec2;  
        account test1 = new account();
        test1.name = 'test1';
        test1.Work_Auth_Automation__c = True;
        insert test1;
        
        list<Case> cases = new list<Case>();
        caseRec2.Service_Provider__c = service.Id;
        caseRec2.CAT_Code__c = 'test';
        caseRec2.claim_job_type__c = 'General Contractor'; 
        caseRec2.Cat_Assigned_Updated__c = false;
         caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'General Contractor';
        caseRec.Cat_Assigned_Updated__c = false;
        cases.add(caseRec);
        cases.add(caseRec2);
        update cases;
        cases.clear();
         caseRec2.claim_job_type__c = 'Tree Removal'; 
        caseRec2.Cat_Assigned_Updated__c = false;
         caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'Tree Removal';
        caseRec.Cat_Assigned_Updated__c = false;
        cases.add(caseRec);
        cases.add(caseRec2);
        update cases;  
        cases.clear();
         
        caseRec2.claim_job_type__c = 'EMS Board/Tarp'; 
        caseRec2.Cat_Assigned_Updated__c = false;
        caseRec.claim_job_type__c = 'EMS Board/Tarp'; 
        caseRec.Cat_Assigned_Updated__c = false;
        cases.add(caseRec);
        cases.add(caseRec2); 
        update cases;  
        caseRec2.PRN_Claim_Status__c = 'Job Start Pending';
        caseRec2.Work_Auth_Checkbox__c = True;
        caseRec2.Accountid = test1.Id;
        //update caseRec2;
        caseRec2.Invoice_Number_MFN__c = '1';
        update caseRec2;
        caseRec2.claim_job_type__c = 'General Contractor'; 
        caseRec2.PRN_Claim_Status__c = 'Closed';
        caseRec2.Symbility_Assignment_Status__c = 'AssignmentCancelled';
        caseRec2.Cat_Assigned_Updated__c = true;
        caseRec.claim_job_type__c = 'General Contractor'; 
        caseRec.PRN_Claim_Status__c = 'Closed';
        caseRec.Symbility_Assignment_Status__c = 'AssignmentCancelled';
        caseRec.Cat_Assigned_Updated__c = true;
        cases.clear();
        cases.add(caseRec);
        cases.add(caseRec2); 
        update cases;  
        //update caseRec2;
        
        
        Case caseRec3 = new Case();        
        caseRec3.Claim__c = 'S12345';
        caseRec3.Estimate_Amount__c = '123';
        caseRec3.RecordTypeId = mrnRecordTypeId;
        caseRec3.Service_Provider__c = service.Id;
        caseRec3.CAT_Code__c = 'test';
        caseRec3.PRN_Claim_Status__c = 'New';
        caseRec3.claim_job_type__c = 'EMS Water'; 
        insert caseRec3;
        
        caseRec3.PRN_Claim_Status__c = 'Closed';
        caseRec3.claim_job_type__c = 'EMS Water'; 
        caseRec3.Symbility_Assignment_Status__c = 'AssignmentCancelled';
        caseRec3.Cat_Assigned_Updated__c = true;
        update caseRec3;
        
        Case caseRec4 = new Case();
        caseRec4.Claim__c = 'CHO12345';
        caseRec4.Estimate_Amount__c = '123';
        caseRec4.Request_Contractor_Ninja_Form__c = True;
        caseRec4.RecordTypeId = mrnRecordTypeId;
        insert caseRec4;
        
        delete caseRec;
        test.stopTest();
    }
    
    @isTest
    public static void testAssociateHarborClaimToCarrier() {
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        addUtilityClass.addAccountTest();
        test.startTest();
        account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
        contact con = new contact();
        con.lastname = 'dev';
        con.AccountId = a.id;
        insert con;
        Engineering_Firms__c engfirm = new Engineering_Firms__c();
        engfirm.name = 'engfirm';
        engfirm.primary_contact__c = con.id;
        Case c1 = new Case();        
        c1.Insurance_Carrier__c = 'Coastal Insurance';
        c1.Claim_Number__c = '1Test';
        c1.AccountId = a.id;
        c1.Selected_Engineering_Firm__c = engfirm.id;
        c1.engineering_contact__c = con.id;
        c1.ContactId = con.id;
        c1.RecordTypeId = engRecordTypeId;
        c1.Date_and_Time_of_Inspection__c = datetime.newInstanceGmt(2020, 10, 10, 5, 0, 0);
        insert c1;
        c1.Date_and_Time_of_Inspection__c = null;
        c1.Date_and_Time_Inspection_Changed_Reason__c = 'Changed';
        update c1;
        c1.Date_and_Time_of_Inspection__c = datetime.newInstanceGmt(2020, 10, 10, 21, 0, 0);
        update c1;
        Case c2 = new Case();
        c2.RecordTypeId = engRecordTypeId;
        c2.Insurance_Carrier__c = 'Harbor Claims';
        c2.Claim_Number__c = '11Test';
        insert c2;

        Case c3 = new Case();
        c3.RecordTypeId = engRecordTypeId;
        c3.Insurance_Carrier__c = 'Harbor Claims';
        c3.Claim_Number__c = '20Test';
        insert c3;
        
        Case c4 = new Case();
        c4.RecordTypeId = engRecordTypeId;
        c4.Insurance_Carrier__c = 'Harbor Claims';
        c4.Claim_Number__c = '30Test';
        insert c4;

        Case c5 = new Case();
        c5.RecordTypeId = engRecordTypeId;
        c5.Insurance_Carrier__c = 'Harbor Claims';
        c5.Claim_Number__c = '35Test';
        insert c5;
        
        Case c6 = new Case();
        c6.RecordTypeId = engRecordTypeId;
        c6.Insurance_Carrier__c = 'Harbor Claims';
        c6.Claim_Number__c = '40Test';
        insert c6;

        Case c7 = new Case();
        c7.RecordTypeId = engRecordTypeId;
        c7.Insurance_Carrier__c = 'Harbor Claims';
        c7.Claim_Number__c = '42Test';
        insert c7;
        
        Case c8 = new Case();
        c8.RecordTypeId = engRecordTypeId;
        c8.Insurance_Carrier__c = 'Harbor Claims';
        c8.Claim_Number__c = '79Test';
        insert c8;
        
        Case c9 = new Case();
        c9.RecordTypeId = engRecordTypeId;
        c9.Insurance_Carrier__c = 'Harbor Claims';
        c9.Claim_Number__c = '80Test';
        insert c9;
        
        Case c10 = new Case();
        c10.RecordTypeId = engRecordTypeId;
        c10.Insurance_Carrier__c = 'Harbor Claims';
        c10.Claim_Number__c = '81Test';
        insert c10;
        
        Case c11 = new Case();
        c11.RecordTypeId = engRecordTypeId;
        c11.Insurance_Carrier__c = 'Harbor Claims';
        c11.Claim_Number__c = '0002458962';
        insert c11;
        
        Case c11 = new Case();
        c11.RecordTypeId = engRecordTypeId;
        c11.Insurance_Carrier__c = 'Harbor Claims';
        c11.Claim_Number__c = 'CLM-1236542015';
        insert c11;
        
        test.stopTest();
    }

        public static testmethod void testEngineerFileDelete(){
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        addUtilityClass.addAccountTest();
        test.startTest();
        Case engCase = new Case();
        engCase.RecordTypeId = devRecordTypeId;
        engCase.Claim_Number__c = '500';
        insert engCase;
        ContentVersion con2 = new ContentVersion();
        con2.Title = 'Test Deletion';
        con2.ContentLocation = 's';
        con2.PathOnClient = 'Test Deletion.jpg';
        con2.Ismajorversion = True;
        con2.VersionData = Blob.valueOf('Test Content2');
        insert con2;
        ContentDocumentLink cd3 = new ContentDocumentLink();
        ContentVersion rel2 = [Select ID, ContentDocumentId From ContentVersion Where ID = :con2.Id];
        cd3.ContentDocumentId = rel2.ContentDocumentId;
        cd3.LinkedEntityId = engCase.Id;
        cd3.ShareType = 'I';
        insert cd3;
        update engCase;
        List<ContentDocumentLink> content = [Select ID From ContentDocumentLink Where LinkedEntityID = :engCase.Id];
        //System.assertEquals(content.size(), 0);
        test.stoptest();
    } */ 
  
    @isTest
    public static void testupdateProgramManagerOnOtherCase(){
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
        contact con = new contact();
        con.lastname = 'dev';
        con.AccountId = a.id;
        insert con;
        List<Case> cases = new List<Case>();
        Case c1 = new Case();        
        c1.Insurance_Carrier__c = 'Coastal Insurance';
        c1.Claim_Number__c = '1Test';
        c1.AccountId = a.id;
        c1.engineering_contact__c = con.id;
        c1.ContactId = con.id;
        c1.RecordTypeId = engRecordTypeId;
        c1.Date_and_Time_of_Inspection__c = datetime.newInstanceGmt(2020, 10, 10, 5, 0, 0);
        insert c1;
        cases.add(c1);
        CaseTriggerHandler.updateProgramManagerOnOtherCase(cases); 
    }
    
    @isTest
    public static void testCDSNote() 
    {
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
        caseRec.Date_and_Time_of_Inspection__c = DateTime.now().addHours(1);
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now().addHours(1);
        caseRec.Date_Inspected__c = DateTime.now().addHours(1);
        caseRec.Planned_Inspection_Date__c = DateTime.now().addHours(1);
        caseRec.Initial_Contact_Date__c = DateTime.now().addDays(1);
        caseRec.PRN_Job_Completed__c = true;
        caseRec.Engineering_File_Type__c = 'Final Engineer Report';
        //caseRec.Note_ListView_Creation__c = 'test';
        update caseRec;
        Set<Id> caseIds = new Set<Id>{caseRec.Id};
        CaseTriggerHandler.updateTestField(caseIds);
        
        
        
        
        
    }
    
    
    @isTest
    public static void testPopulateParentCase() {
        addUtilityClass.addAccountTest();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        a.Account_Type__c= 'Carrier';
        insert a;
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        insert a1;
        Case_MRN_Program_Manager_Setup__c  setting1 = new Case_MRN_Program_Manager_Setup__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.Program_Manager__c = 'Kelly West';
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co 1';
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
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.AccountId = a.Id;
        caseRec.claim_job_type__c = 'General Contractor'; // 
        insert caseRec;
        
        caseRec.Cancel_Xact_Case__c = true;
        
         Case c11 = new Case();    
        c11.Claim_Number__c = 'test123';
        c11.AccountId = a.id;
        insert c11;
       
        
        caseRec.Work_Plan__c = 'Test2';
        caseRec.Zip_code__c = '22222';
        caseRec.Task_Due_Date__c = System.today().addDays(3);
        caseRec.MFN__c = null; 
        caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New'; 
        caseRec.claim_job_type__c = 'General Contractor';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update caseRec;
         caseRec.Date_and_Time_of_Inspection__c = DateTime.now().addHours(1);
        caseRec.Date_and_Time_Vendor_Accepted__c = DateTime.now().addHours(1);
        caseRec.Date_Inspected__c = DateTime.now().addHours(1);
        caseRec.Planned_Inspection_Date__c = DateTime.now().addHours(1);
        caseRec.MFN__c = '41564-56';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update caseRec;
        caseRec.MFN__c = '41564';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        
        update caseRec;
        
        
        Case caseRec2 = new Case();
        caseRec2.Claim__c = '12345';
        caseRec2.Estimate_Amount__c = '123';
        caseRec2.RecordTypeId = mrnRecordTypeId;
        caseRec2.Service_Provider__c = service.Id;
        caseRec2.CAT_Code__c = 'test';
        caseRec2.AccountId = a1.Id;
        caseRec2.claim_job_type__c = 'Tree Removal'; 
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert caseRec2;  
        account test1 = new account();
        test1.name = 'test1';
        test1.Work_Auth_Automation__c = True;
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert test1;
        
        list<Case> cases = new list<Case>();
        caseRec2.Service_Provider__c = service.Id;
        caseRec2.CAT_Code__c = 'test';
        caseRec2.claim_job_type__c = 'General Contractor'; 
        caseRec2.Cat_Assigned_Updated__c = false;
         caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'General Contractor';
        caseRec.Cat_Assigned_Updated__c = false;
        cases.add(caseRec);
        cases.add(caseRec2);
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update cases;
        cases.clear();
         caseRec2.claim_job_type__c = 'Tree Removal'; 
        caseRec2.Cat_Assigned_Updated__c = false;
         caseRec.CAT_Code__c = 'test';
        caseRec.PRN_Claim_Status__c = 'New';
        caseRec.claim_job_type__c = 'Tree Removal';
        caseRec.Cat_Assigned_Updated__c = false;
        cases.add(caseRec);
        cases.add(caseRec2);
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update cases;  
        cases.clear();
         
        caseRec2.claim_job_type__c = 'EMS Board/Tarp'; 
        caseRec2.Cat_Assigned_Updated__c = false;
        caseRec.claim_job_type__c = 'EMS Board/Tarp'; 
        caseRec.Cat_Assigned_Updated__c = false;
        cases.add(caseRec);
        cases.add(caseRec2); 
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update cases;  
        caseRec2.PRN_Claim_Status__c = 'Job Start Pending';
        caseRec2.Work_Auth_Checkbox__c = True;
        //caseRec2.Accountid = test1.Id;
        //update caseRec2;
        caseRec2.Invoice_Number_MFN__c = '1';
        StopTriggerRecursion.updateCaseRecMRN = True;
        StopTriggerRecursion.updateCaseRec = True;
        update caseRec2;
        caseRec2.claim_job_type__c = 'General Contractor'; 
        caseRec2.PRN_Claim_Status__c = 'Closed';
        caseRec2.Symbility_Assignment_Status__c = 'AssignmentCancelled';
        caseRec2.Cat_Assigned_Updated__c = true;
        caseRec.claim_job_type__c = 'General Contractor'; 
        caseRec.PRN_Claim_Status__c = 'Closed';
        caseRec.Symbility_Assignment_Status__c = 'AssignmentCancelled';
        caseRec.Cat_Assigned_Updated__c = true;
        cases.clear();
        cases.add(caseRec);
        cases.add(caseRec2); 
        StopTriggerRecursion.updateCaseRecMRN = True;
        StopTriggerRecursion.updateCaseRec = True;
        update cases;  
        //update caseRec2;
        
        
        Case caseRec3 = new Case();        
        caseRec3.Claim__c = 'S12345';
        caseRec3.Estimate_Amount__c = '123';
        caseRec3.RecordTypeId = mrnRecordTypeId;
        caseRec3.Service_Provider__c = service.Id;
        caseRec3.CAT_Code__c = 'test';
        caseRec3.PRN_Claim_Status__c = 'New';
        caseRec3.claim_job_type__c = 'EMS Water'; 
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert caseRec3;
        
        caseRec3.PRN_Claim_Status__c = 'Closed';
        caseRec3.claim_job_type__c = 'EMS Water'; 
        caseRec3.Symbility_Assignment_Status__c = 'AssignmentCancelled';
        caseRec3.Cat_Assigned_Updated__c = true;
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update caseRec3;
        
        Case caseRec4 = new Case();
        caseRec4.Claim__c = 'CHO12345';
        caseRec4.Estimate_Amount__c = '123';
        caseRec4.Request_Contractor_Ninja_Form__c = True;
        caseRec4.RecordTypeId = mrnRecordTypeId;
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert caseRec4;
        
        delete caseRec;
        test.stopTest();
    }
    
    
    @isTest
    public static void testAssociateHarborClaimToCarrier() {
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        addUtilityClass.addAccountTest();
        test.startTest();
        account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
        Case_MRN_Program_Manager_Setup__c  setting1 = new Case_MRN_Program_Manager_Setup__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.Program_Manager__c = 'Kelly West';
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co 1';
        insert setting1;
        
        
         Case_Engineer_Program_Manager_Assignment__c  setting2 = new Case_Engineer_Program_Manager_Assignment__c();
        setting2.Assignment_Order__c = 1;
        setting2.Account_Name__c = 'American Integrity Insurance Co';
        setting2.Name = 'American Integrity Insurance Co';
        setting2.Current_Case_Count__c = 0;
        setting2.Program_Manager__c = 'Kelly West';
        setting2.Number_Of_Cases__c = 2;
        insert setting2;
        
        contact con = new contact();
        con.lastname = 'dev';
        con.AccountId = a.id;
        insert con;
        Engineering_Firms__c engfirm = new Engineering_Firms__c();
        engfirm.name = 'engfirm';
        engfirm.primary_contact__c = con.id;
        Case c1 = new Case();        
        c1.Insurance_Carrier__c = 'Coastal Insurance';
        c1.Claim_Number__c = '1Test';
        c1.AccountId = a.id;
        c1.Selected_Engineering_Firm__c = engfirm.id;
        c1.engineering_contact__c = con.id;
        c1.ContactId = con.id;
        c1.RecordTypeId = engRecordTypeId;
        c1.Date_and_Time_of_Inspection__c = datetime.newInstanceGmt(2020, 10, 10, 5, 0, 0);
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c1;
        
        Case c11 = new Case();    
        c11.Claim_Number__c = 'test123';
        c11.AccountId = a.id;
        insert c11;
        
        
        
        
        
        c1.Date_and_Time_of_Inspection__c = null;
        c1.Date_and_Time_Inspection_Changed_Reason__c = 'Changed';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        update c1;
        c1.Date_and_Time_of_Inspection__c = datetime.newInstanceGmt(2020, 10, 10, 21, 0, 0);
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        //update c1;
        Case c2 = new Case();
        c2.RecordTypeId = engRecordTypeId;
        c2.Insurance_Carrier__c = 'Harbor Claims';
        c2.Claim_Number__c = '11Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true; 
        StopTriggerRecursion.insertcaseRec = true;
        insert c2;

        Case c3 = new Case();
        c3.RecordTypeId = engRecordTypeId;
        c3.Insurance_Carrier__c = 'Harbor Claims';
        c3.Claim_Number__c = '20Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c3;
        
        Case c4 = new Case();
        c4.RecordTypeId = engRecordTypeId;
        c4.Insurance_Carrier__c = 'Harbor Claims';
        c4.Claim_Number__c = '30Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c4;

        Case c5 = new Case();
        c5.RecordTypeId = engRecordTypeId;
        c5.Insurance_Carrier__c = 'Harbor Claims';
        c5.Claim_Number__c = '35Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c5;
        
        Case c6 = new Case();
        c6.RecordTypeId = engRecordTypeId;
        c6.Insurance_Carrier__c = 'Harbor Claims';
        c6.Claim_Number__c = '40Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c6;

        Case c7 = new Case();
        c7.RecordTypeId = engRecordTypeId;
        c7.Insurance_Carrier__c = 'Harbor Claims';
        c7.Claim_Number__c = '42Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c7;
        
        Case c8 = new Case();
        c8.RecordTypeId = engRecordTypeId;
        c8.Insurance_Carrier__c = 'Harbor Claims';
        c8.Claim_Number__c = '79Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c8;
        
        Case c9 = new Case();
        c9.RecordTypeId = engRecordTypeId;
        c9.Insurance_Carrier__c = 'Harbor Claims';
        c9.Claim_Number__c = '80Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c9;
        
        Case c10 = new Case();
        c10.RecordTypeId = engRecordTypeId;
        c10.Insurance_Carrier__c = 'Harbor Claims';
        c10.Claim_Number__c = '81Test';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert c10;
        test.stopTest();
    }

        public static testmethod void testEngineerFileDelete(){
        Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        addUtilityClass.addAccountTest();
        account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
            
        Case_MRN_Program_Manager_Setup__c  setting1 = new Case_MRN_Program_Manager_Setup__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.Program_Manager__c = 'Kelly West';
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co 3';
        insert setting1;
            
            
         Case_Engineer_Program_Manager_Assignment__c  setting2 = new Case_Engineer_Program_Manager_Assignment__c();
        setting2.Assignment_Order__c = 1;
        setting2.Account_Name__c = 'American Integrity Insurance Co';
        setting2.Name = 'American Integrity Insurance Co';
        setting2.Current_Case_Count__c = 0;
        setting2.Program_Manager__c = 'Kelly West';
        setting2.Number_Of_Cases__c = 2;
        insert setting2;
        
        test.startTest();
        Case engCase = new Case();
        engCase.RecordTypeId = devRecordTypeId;
        engCase.Claim_Number__c = '500';
        insert engCase;
        ContentVersion con2 = new ContentVersion();
        con2.Title = 'Test Deletion';
        con2.ContentLocation = 's';
        con2.PathOnClient = 'Test Deletion.jpg';
        con2.Ismajorversion = True;
        con2.VersionData = Blob.valueOf('Test Content2');
        /*insert con2;
        ContentDocumentLink cd3 = new ContentDocumentLink();
        ContentVersion rel2 = [Select ID, ContentDocumentId From ContentVersion Where ID = :con2.Id];
        cd3.ContentDocumentId = rel2.ContentDocumentId;
        cd3.LinkedEntityId = engCase.Id;
        cd3.ShareType = 'I';
        insert cd3;
        update engCase;
        List<ContentDocumentLink> content = [Select ID From ContentDocumentLink Where LinkedEntityID = :engCase.Id];*/
        //System.assertEquals(content.size(), 0);
        test.stoptest();
    }
    
    public static testmethod void sendUpdateRequestToXactTest(){
        addUtilityClass.addAccountTest();
        account a = new account();
        a.name = 'American Integrity Insurance Co';
        insert a;
        
        
        Case_MRN_Program_Manager_Setup__c  setting1 = new Case_MRN_Program_Manager_Setup__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.Program_Manager__c = 'Kelly West';
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co 4';
        insert setting1;
        
        Case_MRN_Program_Manager_Setup__c  setting3 = new Case_MRN_Program_Manager_Setup__c();
        setting3.Assignment_Order__c = 1;
        setting3.Current_Case_Count__c = 0;
        setting3.Program_Manager__c = 'Kelly West';
        setting3.Number_Of_Cases__c = 2;
        setting3.Account_Name__c = 'American Integrity Insurance Co';
        setting3.Name = 'American Integrity Insurance Co 1';
        setting3.Claim_Job_Type__c = 'ALE';
        insert setting3;
        
         Case_Engineer_Program_Manager_Assignment__c  setting2 = new Case_Engineer_Program_Manager_Assignment__c();
        setting2.Assignment_Order__c = 1;
        setting2.Account_Name__c = 'American Integrity Insurance Co';
        setting2.Name = 'American Integrity Insurance Co';
        setting2.Current_Case_Count__c = 0;
        setting2.Program_Manager__c = 'Kelly West';
        setting2.Number_Of_Cases__c = 2;
        insert setting2;
        list<Case_MRN_Program_Manager_Setup__c> customSettings = new list<Case_MRN_Program_Manager_Setup__c>();
        customSettings.add(setting1);
        
        test.startTest();
        Service_Provider_Questionnaire__c  service  = new Service_Provider_Questionnaire__c();
        service.Name = 'qwerty';
        service.Xactnet_Address__c = 'WPALMER.GEOMNI';
        insert service;
        
        Case c = new Case();
        c.Claim_Number__c = 'TestXactCase';
        c.case_origins__c = 'Xact API';
        c.Service_Provider__c = service.Id;
        c.AccountId = a.Id;
        insert c;
        
        Case oldc = new Case();
        oldc.Claim_Number__c = 'TestXactCase';
        oldc.case_origins__c = 'Xact API';
        StopTriggerRecursion.updateCaseRecMRN = true;
        StopTriggerRecursion.updateCaseRec = true;
        StopTriggerRecursion.insertcaseRecMRN = true;
        StopTriggerRecursion.insertcaseRec = true;
        insert oldc;
        
        List<Case> newList = new List<Case>();
        newList.add(c);
        Map<Id, Case> oldMap = new Map<Id, Case>();
        oldMap.put(c.Id, oldc);
        
        CaseTriggerHandler.sendUpdateRequestToXact(newList, oldMap);
        CaseTriggerHandler.updateProgramManagerOnALECase(newList);
        CaseTriggerHandler.refreshCustomSettings(customSettings);
        test.stoptest();
    }
    
    public static testmethod void addAccountOnCase() {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Case c11 = new Case();    
        c11.Claim_Number__c = '265702173157-970869';
        insert c11;
        Case caseRec = new Case();
        caseRec.MFN__c = '41564-56';
        caseRec.Claim__c = 'CC12345';
        caseRec.RecordTypeId = mrnRecordTypeId;
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.claim_job_type__c = 'General Contractor'; // 
        insert caseRec;
    }
    
     
    public static testmethod void testMRNQbo() {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
       Account acc = new Account(); 
        acc.name='Test';
        acc.QB_Customer_ID__c = '1';
        insert acc;
        
        Account accV = new Account();
        accV.name='Test Vendor';
        accV.qb_vendor_id__c = '56';
        insert accV;
        
        Case caseObj = new Case();
        caseObj.Claim__c = '123';
        caseObj.Claim_Number__c = 'test';
        caseObj.Service_Provided__c = 'Electronics';
        caseObj.Estimate_Amount__c = '12';
        caseObj.Deductible_Amount__c = 12;
        caseObj.Invoice_Amount__c = '123';
        caseObj.accountId= acc.id;
        caseObj.Service_Provider_Billing__c = acc.Id;
        caseObj.Depreciation__c = 1;
        caseObj.Vendor_Pay_To__c = accV.id;
        caseObj.RecordTypeId = mrnRecordTypeId;
        caseObj.PRN_Program_Fee__c = 5;
        caseObj.Insurance_Carrier_Already_Paid__c = 123;
        caseObj.Service_Date__c = Date.today();
        caseObj.Send_Invoice_Bill_to_Quickbooks__c = false;
        insert caseObj;
        
        Case cs1 = new Case();
        cs1.Id = caseObj.Id;
        cs1.Sent_to_QBO__c = true;
        cs1.Send_Invoice_Bill_to_Quickbooks__c = true;
        update cs1;
    }
    
}