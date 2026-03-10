@isTest
public class SyncEngineeringToCase_Test {
    
    @testSetup static void setup() {
         Case_Engineering_Mapping__mdt csmeta = new Case_Engineering_Mapping__mdt();
        csmeta.MasterLabel = 'Test';
        csmeta.Case_Field__c = 'Claim_Number__c';
        csmeta.DeveloperName = 'Test';
        csmeta.Engineering_Field__c = 'Claim_Number__c';
        csmeta.Type__c = 'String';
        
        addUtilityClass.addAccountTest();
        
        
        Engineering_Owner_Assignments__c  setting1 = new Engineering_Owner_Assignments__c();
        setting1.Assignment_Order__c = 1;
        setting1.Current_Case_Count__c = 0;
        setting1.User_Name__c = 'Kelly West';
        setting1.User_Id__c = UserInfo.getUserId();
        setting1.Number_Of_Cases__c = 2;
        setting1.Account_Name__c = 'American Integrity Insurance Co';
        setting1.Name = 'American Integrity Insurance Co';
        insert setting1;
        
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        insert con;
         account a = new account();
        a.name = 'Southern Fidelity Insurance';
        a.Account_Type__c= 'Carrier';
        insert a;
        account a1 = new account();
        a1.name = 'American Integrity Insurance Co';
        a1.Account_Type__c= 'Carrier';
        insert a1;
        // Create common test record
        list<Engineering__c> enggs = new list<Engineering__c>();
        Engineering__c eng = new Engineering__c();
        eng.Claim_Number__c = '1232';
        eng.Insurance_Carrier__c = 'Coastal Insurance';
        eng.Zip_code__c = '32145';
        eng.Contact_Name__c = con.Id; 
        eng.Work_Plan__c = 'qwertyu';
        eng.Engineering_Contact__c = con.Id; 
        eng.Date_and_Time_of_Inspection__c = DateTime.now();
        eng.Account_Name__c = a.id;
        enggs.add(eng);
        Engineering__c eng1 = new Engineering__c();
        eng1.Insurance_Carrier__c = 'Harbor Claims Insurance';
        eng1.Claim_Number__c = 'S1232';
        eng1.Zip_code__c = '32145';
        enggs.add(eng1);
        Engineering__c eng2 = new Engineering__c();
        eng2.Insurance_Carrier__c = 'Harbor Claims Insurance';
        eng2.Claim_Number__c = 'O1232';
        enggs.add(eng2);
        Engineering__c eng3 = new Engineering__c();
        eng3.Insurance_Carrier__c = 'Harbor Claims Insurance';
        eng3.Claim_Number__c = '111515545444';
        enggs.add(eng3);
        Engineering__c eng4 = new Engineering__c();
        eng4.Insurance_Carrier__c = 'Harbor Claims Insurance';
        eng4.Claim_Number__c = '4445432';
        enggs.add(eng4);
        Engineering__c eng5 = new Engineering__c();
        eng5.Insurance_Carrier__c = 'Harbor Claims Insurance';
        eng5.Claim_Number__c = '2032';
        enggs.add(eng5);
        Engineering__c eng6 = new Engineering__c();
        eng6.Insurance_Carrier__c = 'Spinnaker Insurance Company';
        eng6.Claim_Number__c = '30032';
        enggs.add(eng6);
        Engineering__c eng7 = new Engineering__c();
        eng7.Insurance_Carrier__c = 'Palomar Specialty Insurance Company';
        eng7.Claim_Number__c = '35032';
        enggs.add(eng7);
        Engineering__c eng8 = new Engineering__c();
        eng8.Insurance_Carrier__c = 'Rockingham Insurance Company';
        eng8.Claim_Number__c = '400032';
        enggs.add(eng8);
        Engineering__c eng9 = new Engineering__c();
        eng9.Insurance_Carrier__c = 'National Insurance Company';
        eng9.Claim_Number__c = '420032';
        enggs.add(eng9);
        Engineering__c eng10 = new Engineering__c();
        eng10.Insurance_Carrier__c = 'Hudson Insurance Company';
        eng10.Claim_Number__c = '790032';
        enggs.add(eng10);
        Engineering__c eng11 = new Engineering__c();
        eng11.Insurance_Carrier__c = 'Hudson Insurance Company';
        eng11.Claim_Number__c = '800032';
        enggs.add(eng11);
        Engineering__c eng12 = new Engineering__c();
        eng12.Insurance_Carrier__c = 'Hudson Insurance Company';
        eng12.Claim_Number__c = '810032';
        enggs.add(eng12);
        
        Engineering__c eng13 = new Engineering__c();
        eng13.Insurance_Carrier__c = 'fgfbggbfbhgh';
        eng13.Claim_Number__c = 'S67t71232';
        eng13.Zip_code__c = '32145';
        eng13.Account_Name__c = a1.id;
        enggs.add(eng13);
        insert enggs;
         StopTriggerRecursion.updateEngRec = true;
        eng.Date_and_Time_of_Inspection__c = DateTime.now().addhours(1);
        eng.Date_and_Time_Inspection_Changed_Reason__c = 'DateTime.now()';
        eng.Adjuster_Name__c = 'qwertyu';
        eng.Work_Plan__c = 'test';
        update eng;
    }
  
    
    @isTest
    public static void cover_All1(){
        
        Case_Engineering_Mapping__mdt csmeta = new Case_Engineering_Mapping__mdt();
        csmeta.MasterLabel = 'Test';
        csmeta.Case_Field__c = 'Claim_Number__c';
        csmeta.DeveloperName = 'Test';
        csmeta.Engineering_Field__c = 'Claim_Number__c';
        csmeta.Type__c = 'String';
        Account americanAccount = [Select Id, Name, Account_type__c From Account where Name ='American Integrity Insurance Co'];
        Engineering__c eng13 = new Engineering__c();
        eng13.Claim_Number__c = 'test 545f';
        eng13.Account_Name__c = americanAccount.id;
        insert eng13;
        Engineering__c eng = [SELECT Id,Claim_Number__c from Engineering__c Where Claim_Number__c = '1232'];
        
        eng.Claim_Number__c = '12321';
        eng.City__c = 'Test City';
        eng.Work_Plan__c = 'qwertyu';
        update eng;
        
        delete eng;
    }
    
}