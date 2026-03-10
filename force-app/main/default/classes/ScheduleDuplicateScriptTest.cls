@istest
public class ScheduleDuplicateScriptTest {

    @isTest
    public static void m1() {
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
        
        Contact con = new Contact();
        con.FirstName = 'American';
        con.LastName = 'Leak Detection';
        con.Email = 'test@gmail.com';
        insert con;
        
        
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
        caseRec.PRN_Claim_Status__c = 'Closed';
        caseRec.Case_Origins__c = 'CDS API';
        caseRec.AccountId = a.Id;
        //caseRec.QB_Invoice_Id__c = 'a.Id';
        caseRec.claim_job_type__c = 'Leak detection'; // 
        insert caseRec;
        Case caseRec3 = new Case();        
        caseRec3.Claim__c = 'CC12345';
        caseRec3.Estimate_Amount__c = '123';
        caseRec3.RecordTypeId = mrnRecordTypeId;
        caseRec3.Service_Provider__c = service.Id;
        caseRec3.CAT_Code__c = 'test';
        caseRec3.claim_job_type__c = 'Leak detection';
        caseRec3.Case_Origins__c = 'Xact API'; 
        caseRec3.PRN_Claim_Status__c = 'Closed';
        //caseRec3.QB_Invoice_Id__c = 'a.Id';
        insert caseRec3;
        Case caseRec4 = new Case();        
        caseRec4.Claim__c = 'CC12345';
        caseRec4.Estimate_Amount__c = '123';
        caseRec4.RecordTypeId = mrnRecordTypeId;
        caseRec4.Service_Provider__c = service.Id;
        caseRec4.CAT_Code__c = 'test';
        caseRec4.claim_job_type__c = 'Textiles'; 
        caseRec4.PRN_Claim_Status__c = 'Closed';
        caseRec4.Case_Origins__c = 'Symbility API';
        //caseRec3.QB_Invoice_Id__c = 'a.Id';
        insert caseRec4;
        Case c11 = new Case();    
        c11.Claim_Number__c = 'test123';
        c11.claim_job_type__c = 'Textiles'; 
        c11.Invoice_Number_MFN__c = '12345,32156';
        c11.AccountId = a.id;
        insert c11;
        
        Invoices__c invoice = new Invoices__c();
        invoice.Case__c = c11.Id;
        invoice.Amount__c = 100;
        insert invoice;
        
        Engineering_Firms__c firm = new Engineering_Firms__c();
        firm.Name = 'ALD';
        firm.Primary_Contact__c = con.Id;
        firm.Email__c = 'test@gmail.com';
        insert firm;
        
        Case c2 = new Case();
        c2.AccountId = a1.Id;
        c2.Insurance_Carrier__c = 'Harbor Claims';
        c2.Claim_Number__c = 'CC12345';
        c2.claim_job_type__c = 'Textiles'; 
        c2.QB_Invoice_Id__c = '23356';
        c2.ContactId = con.Id;
        insert c2;
        
        
        c2.Engineering_Contact__c = con.Id;
        c2.Selected_Engineering_Firm__c = firm.Id;
        //c2.Invoice_Number_MFN__c = '12345,32156';
        //c2.Rejected_Reason__c = 'test';
        update c2;
        
        Invoices__c invoice1 = new Invoices__c();
        invoice1.Case__c = c2.Id;
        invoice1.Amount__c = 100;
        insert invoice1;
        
        

        Case c3 = new Case();
        c3.Insurance_Carrier__c = 'Harbor Claims';
        c3.Claim_Number__c = 'CC12345';
        caseRec4.claim_job_type__c = 'Textiles'; 
        caseRec3.PRN_Claim_Status__c = 'Closed';
        insert c3;
        
       
        
        Case c4 = new Case();
        c4.Insurance_Carrier__c = 'Harbor Claims';
        c4.Claim_Number__c = '11Test';
        c4.claim_job_type__c = 'Leak detection'; 
        insert c4;

        
        Case c5 = new Case();
        c5.Insurance_Carrier__c = 'Harbor Claims';
        caseRec4.claim_job_type__c = 'Textiles'; 
        c5.Claim_Number__c = '11Test';
        insert c5;
        
        Case c6 = new Case();
        c6.Insurance_Carrier__c = 'Harbor Claims';
        caseRec4.claim_job_type__c = 'Textiles'; 
        c6.Claim_Number__c = '11Test';
        insert c6;

       
        
        
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleDuplicateScript',  CRON_EXP, new ScheduleDuplicateScript());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        String query = 'SELECT Id, CaseNumber, AccountId, Type, Status, Subject, ClosedDate, Claim_Number__c, Claim_Job_type__c, Claim__c, PRN_Claim_Status__c, Claim_Reported_Date__c, Claim_Length__c, Record_Type_Name__c, Invoice__c, Invoice_Number_MFN__c, QB_Invoice_Id__c, Full_Invoice_Information__c, Invoice_Count__c, Invoice_Sent__c,Vendor_Services_Requested__c,Updated_Duplicate4__c, Duplicate_Active__c FROM Case';
        list<Case> cases = [SELECT id,Updated_Duplicate3__c FROM Case];
        for(Case cs:cases) {
            cs.Updated_Duplicate3__c = false;
        }
        update cases;
        Database.executeBatch(new DuplicateCaseScript2(query), 20);
        
    }
}