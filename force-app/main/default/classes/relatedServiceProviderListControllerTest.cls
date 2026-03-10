/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 08-07-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/




@isTest
private class relatedServiceProviderListControllerTest {
    
    @TestSetup
    static void setupData()
    {
        Zip_Code__c zipCode = new Zip_Code__c(Name = '77494'); 
        insert zipCode;
        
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
        
        Account a = new Account(Name = 'Test Account',Service_Provider__c=serviceProvider.Id);
        insert a;
        
        Contact con = new Contact(LastName = 'Test Account',AccountId=a.Id);
        insert con;
        
        Service_Provider_Zip_Code_Junction__c junction = new Service_Provider_Zip_Code_Junction__c(
            Zip_Code__c = zipCode.Id,
        Service_Provider__c = serviceProvider.Id
            );
        insert junction;
    }
    
    
    @isTest
    static void testGetServiceProvider() {
        // get test data
        Zip_Code__c zipCode = [SELECT Id FROM Zip_Code__c WHERE Name = '77494' LIMIT 1];
        Service_Provider_Questionnaire__c serviceProvider = [SELECT Id FROM Service_Provider_Questionnaire__c WHERE Name = 'Test Provider' LIMIT 1];
        
        // Test the controller method
        Test.startTest();
        List<Service_Provider_Zip_Code_Junction__c> results =
            relatedServiceProviderListController.getServiceProvider(zipCode.Id);
        Test.stopTest();
        
        // Assert the result
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'There should be one result');
        System.assertEquals(serviceProvider.Id, results[0].Service_Provider__c, 'Service Provider should match');
    }
    @isTest
    static void testGetFieldData() {
        // Fetch the test record
        Service_Provider_Questionnaire__c existingSpq = [SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1];
        Account a = [SELECT Id,Service_Provider__c FROM Account LIMIT 1 ];
       	String providerId= MyEncodingUtil.encodeString(existingSpq.Id);
        String accId = MyEncodingUtil.encodeString(a.Id);
        Test.startTest();
        Service_Provider_Questionnaire__c result = relatedServiceProviderListController.getFieldData(providerId);
        Service_Provider_Questionnaire__c result1 = relatedServiceProviderListController.getFieldData(accId);
        
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assertEquals('Test Company', result.Company_Name__c);
        System.assertEquals('Test Company', result1.Company_Name__c);
    }
    
    @isTest
    static void testSaveFieldData() {
        // Fetch the test record
        Service_Provider_Questionnaire__c existingSpq = [SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1];
        Account a = [SELECT Id,Service_Provider__c FROM Account LIMIT 1 ];
        Contact con = [SELECT Id FROM Contact LIMIT 1 ];
        String providerId= MyEncodingUtil.encodeString(existingSpq.Id);
        String accId = MyEncodingUtil.encodeString(a.Id);
        String conId = MyEncodingUtil.encodeString(con.Id);
        Map<String, Object> updatedFields = new Map<String, Object>{
            'Company_Name__c' => 'Updated Company Name',
            'Phone_Number__c' => '9999999999',
            'Name' => 'Test',
            'Services_Performed__c'=>'Digital Inspection - Auto'
        };
        
        Test.startTest();
        relatedServiceProviderListController.saveFieldData(providerId, conId, updatedFields);
        relatedServiceProviderListController.saveFieldData(accId, conId, updatedFields);
        Test.stopTest();
        
        Service_Provider_Questionnaire__c updatedSpq = [SELECT Company_Name__c, Phone_Number__c,Services_Performed__c FROM Service_Provider_Questionnaire__c WHERE Id = :existingSpq.Id];
        System.assertEquals('Updated Company Name', updatedSpq.Company_Name__c);
        System.assertEquals('9999999999', updatedSpq.Phone_Number__c);
        system.assertEquals('Digital Inspection - Auto',updatedSpq.Services_Performed__c);
    }
    
    @isTest
    static void testSaveFieldDataInvalidInput() {
        Test.startTest();
        try {
            Service_Provider_Questionnaire__c existingSpq = [SELECT Id FROM Service_Provider_Questionnaire__c LIMIT 1];
            String providerId= MyEncodingUtil.encodeString(existingSpq.Id);
            relatedServiceProviderListController.saveFieldData(providerId, null, new Map<String, Object>());
            
        } catch (AuraHandledException e) {
            System.debug('Exception: ' + e.getMessage());
            system.assertEquals('Script-thrown exception',e.getMessage());
        }
        Test.stopTest();
    }  
}