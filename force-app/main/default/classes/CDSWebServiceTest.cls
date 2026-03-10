@istest
public class CDSWebServiceTest {
    @istest
    static void CDSWebServiceTest() {
        Test.startTest();
        Account sf = new Account();
        sf.Name = 'Southern Fidelity Insurance';
        insert sf;
        addUtilityClass.addAccountTest(); 

        CDSServiceUserMock userMock = new CDSServiceUserMock();
        CDSClaimDataMock claimMock = new CDSClaimDataMock();

        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('UserAuthentication', userMock);
        endpointTest.put('AcceptVClaimAssignment', claimMock);
        
        HttpCalloutMock multiCalloutMock = new CDSMultiCallRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        CDSWebService.runCDSAPI();
        Test.stopTest();
    }

    @istest
    static void CDSSchedulerTest(){
        Test.startTest();
        Account sf = new Account();
        sf.Name = 'Southern Fidelity Insurance';
        insert sf;
        addUtilityClass.addAccountTest();

        CDSServiceUserMock userMock = new CDSServiceUserMock();
        CDSClaimDataMock claimMock = new CDSClaimDataMock();

        Map<String, HttpCalloutMock> endpointTest = new Map<String,HttpCalloutMock>();
        endpointTest.put('UserAuthentication', userMock);
        endpointTest.put('AcceptVClaimAssignment', claimMock);
        
        HttpCalloutMock multiCalloutMock = new CDSMultiCallRequest(endpointTest); 
        Test.setMock(HttpCalloutMock.class, multiCalloutMock);
        String CRON_EXP = '0 0 0 3 9 ? 2023';
        System.schedule('CDSScheduler', CRON_EXP, new CDSScheduler());
        Map<String,String> docsMap = new Map<String,String>();
        docsMap.put('Accepted.pdf', 'Q2xhaW0gd2FzIGFjY2VwdGVkIGJ5IG51bGwgYXQgMjAyMi0wMy0wOCAwNDowMDowMA==');
        docsMap.put('Accepted.pdf', 'Q2xhaW0gd2FzIGFjY2VwdGVkIGJ5IG51bGwgYXQgMjAyMi0wMy0wOCAwNDowMDowMA==');
        String jsonMap = JSON.serialize(docsMap); 
        
        
        CDSWebService.uploadAcknowledgmentDocumentCallout(jsonMap,jsonMap, 'qwer', '88', 'qwertyu','qwertyu','ALE');
        CDSWebService.uploadAcknowledgmentDocumentCallout(jsonMap,jsonMap, 'qwer', '88', 'qwertyu','qwertyu','Managed Repair');
        CDSWebService.uploadNoteToCDSCallout('filedata', 'filename', 'claim', 'vendorId', 'underWritingCompany');
        Test.stopTest();
    }
}