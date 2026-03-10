@isTest
public class RefreshQBConnectionTest {
    
    @testsetup
    public static void create(){
        
        
        Quickbooks_Connect__c  quickbook = new Quickbooks_Connect__c();
        quickbook.Name = 'QuickBooks Setting Info';
        quickbook.Access_Token__c = '';
        quickbook.Refresh_Token__c = '';
        quickbook.AT_Expire_Time__c = 8700200;
        insert quickbook;
    }
    
    @isTest
    public static void m1()
    {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockQbConnection());    
        
        RefreshQBConnection.refreshAccessToken();
        Test.stopTest();
    }
}