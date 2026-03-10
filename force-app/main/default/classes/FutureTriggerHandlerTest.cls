@isTest(seeAllData = True)
public class FutureTriggerHandlerTest {       
    
       //Test Future Callout

    static testMethod void testFutureMilestoneStatus(){ 
      Test.startTest(); 
	  Account acc = new Account();
      acc.name    = 'Google Enterprise';
      String myLabel = System.label.Entitlement_ID;
      acc.Entitlement__c = myLabel;
      insert acc;

      Account ACC1 = [Select ID From Account Where ID = :acc.id];  
      Contact contac = new Contact();
      contac.Email = 'fake@hotmail.com.fake';
      contac.LastName = 'smith';
      contac.AccountId = acc1.id;
      insert contac;
      
      Contact contac1 = [Select ID From Contact Where ID = :contac.id];
      Engineering_Firms__c Forensic = new Engineering_Firms__c();
      Forensic.Name = 'Forensic';
      Forensic.Primary_Contact__c = contac1.id;
      insert Forensic;
      
      Engineering_firms__c Forensic1 = [Select ID From Engineering_Firms__c Where ID = :forensic.id];
      Case cse2 = new Case();
      cse2.ContactId = contac1.id;
      cse2.Claim_Number__c = 'PO 22245667';
      cse2.EntitlementId = myLabel;
      cse2.Date_and_Time_Assigned_to_Engineer__c = Datetime.now() - 7;
      cse2.Red_Flag_Automation_Check__c = True;
      cse2.Red_Flag_Automation__c = 'Red Flag No Inspection Update';
      cse2.Selected_Engineering_Firm__c = forensic1.id;
      cse2.Date_and_Time_Engineer_Accepted__c = Datetime.now() - 7;
      cse2.Engineering_Contact__c = contac1.id;
      cse2.AccountId = acc1.id;  
      insert cse2;   
      
          
      Case cse3 = new Case();
      cse3.ContactId = contac1.id;
      cse3.Claim_Number__c = 'PO 222456678';
      cse3.EntitlementId = myLabel;
      cse3.Date_and_Time_Assigned_to_Engineer__c = Datetime.now() - 7;
      cse3.Red_Flag_Automation_Check__c = True;
      cse3.Red_Flag_Automation__c = 'Red Flag Invoice Not Received';
      cse3.Selected_Engineering_Firm__c = forensic1.id;
      cse3.Date_and_Time_Report_Received__c = datetime.now() - 7;
      cse3.Engineering_Contact__c = contac1.id;
      cse3.AccountId = acc1.id;  
      insert cse3;     
      
      Case cse4 = new Case();
      cse4.ContactId = contac1.id;
      cse4.EntitlementId = myLabel;
      cse4.Claim_Number__c = 'PO 2224566799101';
      cse4.Red_Flag_Automation_Check__c = True;
      cse4.Red_Flag_Automation__c = 'Red flag no report received';
      cse4.Selected_Engineering_Firm__c = forensic1.id;
      cse4.date_and_time_of_inspection__c = Datetime.now() - 7;
      cse4.Engineering_Contact__c = contac1.id;
      cse4.AccountId = acc1.id;  
      insert cse4;   
        
      Set<Id> testIDMilestone = new Set<Id>();
      testIDMilestone.add(cse2.Id);
      testIDMilestone.add(cse3.Id);
      testIDMilestone.add(cse4.Id);
      CaseTriggerHandler.UpdateTestField(testIDMilestone);
      system.debug(testIDMilestone.size());
      
      Test.stopTest();
    }
}