@isTest
 class ServiceProviderZipUploaderControllerTest {
//Step 1. Create testSetup method and required data
//step 2. Create test method for positive scenarios. Not exist, exist active, exist inactive and assert
//step 3. create test method to test negative scenarios, not existing parent zip code record.

     //Step 1
     @testSetup
     private static void TestData ()
     {
         // create service provider.
        Service_Provider_Questionnaire__c serviceProvider = new Service_Provider_Questionnaire__c(
        Name = 'Test Provider',
        Status__c = 'Active',
        Non_Qualified__c = 'Openly',
        Contractor_Water_Mitigation__c = 'Yes',
        Expert_Services_Cleaning_Structural_Fire__c = 'Yes',
        Contractor_Contractor_Referral__c = 'Yes',
        Tarping__c = 'Yes',
        Board_up__c = 'Yes',
        Enable_ION__c = true,
        Tree_Removal__c = 'Yes',
        Website__c = 'http://example.com',
        Company_Name__c = 'Test Company',
        First_Name__c = 'John',
        Last_Name__c = 'Doe',
        Email__c = 'test@test.com',
        Phone_Number__c = '7705556666',
        Fax_Number__c = '7705551212',
        Address__c = '200 North Jefferson St',
        Address_Line_2__c = 'Suite 200',
        City__c = 'Trenton',
        State_Province_Region__c = 'NJ',
        Postal_Zip_Code__c = '08210',
        Country__c = 'USA',
        Symbility_ID__c = '12345',
        Xactnet_Address__c = 'Xactnet123',
        Provider_Type__c = 'Roofing',
        Master_Service_Category__c = 'Water Mitigation',
        Profile_Status__c = 'Active',
        Legal_Company_Name__c = 'Test Legal Company',
        Services_Performed__c = 'Water Mitigation',
        DBA__c = 'Test DBA',
        Secondary_Service_Category__c = 'Roofing',
        Federal_Tax_ID_Number__c = '123456789',
        Assignment_E_mail__c = 'assign@example.com'
            );
        insert serviceProvider;
         //create zip code records
        List<Zip_Code__c> zipCodeList = new List<Zip_Code__c>{new Zip_Code__c(Name = '77494',City__c='Katy',County__c='FORT BEND',State__c='TX'),new Zip_Code__c(Name='77077'),new Zip_Code__c(Name='77459')};
        insert zipCodeList;
         
         // create service provider zip code junction records
         List<Service_Provider_Zip_Code_Junction__c> junctionRecords = new List<Service_Provider_Zip_Code_Junction__c>();
         for(Zip_Code__c zc: zipCodeList)
         {
             Service_Provider_Zip_Code_Junction__c junction = new Service_Provider_Zip_Code_Junction__c();
                 if(zc.Name=='77494')
                 {
                     continue;
                 }
                 else
                 {
                       junction.Service_Provider__c=serviceProvider.Id;
                       junction.Zip_Code__c=zc.Id;
                     
                     if(zc.Name=='77077')
                     {
                         junction.Is_Active__c=true;
                     }
                     else
                     {
                         junction.Is_Active__c=false;
                     }
                 }
                 junctionRecords.add(junction);
             	
         }
         insert junctionRecords;
         
         
        
     }
     
     @isTest
     static void processZipCodesPositiveTest()
     {
         //get Service Provider
         Service_Provider_Questionnaire__c serviceProvider = [SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1];
         //prepare zip code string parameters
         List<String> zipCodeParameters = new List<String>{'77494','77077','77459'};
         //call controller method to test
         Test.startTest();
         Map<String,List<String>> result= ServiceProviderZipUploaderController.processZipCodes(zipCodeParameters,serviceProvider.Id);    
         Test.stopTest();    
         Assert.areEqual(result.get('Newly Created')[0],'77494','Junction record newly created for this zip code');
         Assert.areEqual(result.get('Activated')[0],'77459','Junction record activated for this zip code');
         Assert.areEqual(result.get('Existing Active')[0],'77077','Junction record already activate for this zip code');
         
         
     }
     @isTest
     static void processZipCodesNegativeTest()
     {
         //get Service Provider
         Service_Provider_Questionnaire__c serviceProvider = [SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1];
         //prepare zip code string parameters
         List<String> zipCodeParameters = new List<String>{'1'};
         
         try
         {
             ServiceProviderZipUploaderController.processZipCodes(zipCodeParameters,serviceProvider.Id);
              Assert.fail('AuraHandledException was expected but not thrown');
         }
         catch(AuraHandledException ex)
         {
            Assert.areEqual('Script-thrown exception', ex.getMessage(), 'Unexpected exception message'); 
         }
        
         
         
     } 
     
     @isTest
     static void getZipCodesTestPositive()
     {
         ServiceProviderZipUploaderController.ZipCodeRequests zpr = new ServiceProviderZipUploaderController.ZipCodeRequests();
         zpr.Zip='77494';
         zpr.County='Fort Bend';
         zpr.City='Katy';
         zpr.State='TX';
         List<ServiceProviderZipUploaderController.ZipCodeRequests> requests = new List<ServiceProviderZipUploaderController.ZipCodeRequests>();
         requests.add(zpr);
         Test.startTest();
       	 List<ServiceProviderZipUploaderController.ZipCodeResult> results = ServiceProviderZipUploaderController.getZipCodes(requests);
         system.debug('@@@results: '+results);
         Test.stopTest();
         Assert.areEqual(results.size(),1);
         Assert.areEqual(results[0].ZipCodes[0].Name,'77494');
         
     }
}