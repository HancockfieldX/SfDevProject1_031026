@istest
public class TestQuickbookConnection {
    @istest
    static void testdoAuthorizationQuickBooks(){
        QuickbookConnection.doAuthorizationQuickBooks(); 
        
        PageReference pageRef = Page.QuickbookConnection;
        Test.setCurrentPage(pageRef); 
        ApexPages.currentPage().getParameters().put('code','testcode123456xyz');
        
        Test.setMock(HttpCalloutMock.class, new MockQbConnection());        
        QuickbookConnection.doFetchAccessToken();
    }
    
    @istest
    static void testdoAuthorizationQuickBooks401(){
        QuickbookConnection.doAuthorizationQuickBooks();
        
        PageReference pageRef = Page.QuickbookConnection;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('code','testcode123456xyz');
        
        Test.setMock(HttpCalloutMock.class, new MockQbConnectionError());
        QuickbookConnection.doFetchAccessToken();
    }
    
    @istest static void testRefreshToken(){
        Test.setMock(HttpCalloutMock.class, new MockQbConnection());
        QuickbookConnection.refreshToken('refresh_token_xyz');
    }
    
    private class CustomException extends Exception {
    }

    private class MockExceptionClass implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            throw new CustomException('Unauthorized endpoint');
        }
    }
    
    private class MockExceptionOtherClass implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            throw new CustomException('Other Exception occurred');
        }
    }

    @istest
    static void testdoAuthorizationQuickBooksExcept() {
        QuickbookConnection.doAuthorizationQuickBooks();
        
        PageReference pageRef = Page.QuickbookConnection;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('code','testcode123456xyz');
        
        MockExceptionClass m = new MockExceptionClass();
        Test.setMock(HttpCalloutMock.class, m);
        
        QuickbookConnection.doFetchAccessToken();
    }
    
    @istest
    static void testdoAuthorizationQuickBooksExceptOther() {
        QuickbookConnection.doAuthorizationQuickBooks();
        
        PageReference pageRef = Page.QuickbookConnection;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('code','testcode123456xyz');
        
        MockExceptionOtherClass m = new MockExceptionOtherClass();
        Test.setMock(HttpCalloutMock.class, m);
        
        QuickbookConnection.doFetchAccessToken();
    }
}