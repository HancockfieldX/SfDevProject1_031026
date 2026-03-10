@isTest
public class ScheduleGorillaAccessTokenTest {
    
    @isTest
    public static void m1()
    {        
        Test.startTest();
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        Test.setMock(HTTPCalloutMock.class, new MockHttpResponseGenerator());
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new ScheduleGorillaAccessToken());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock 
    {
        public HTTPResponse respond(HTTPRequest req) {
            
            String body = '{ "access_token": "L7ngVF5QIOO6yBP-LmJQBCkcQ_3C7qVkxixQDsv_YE_s", "token_type": "bearer", "expires_in": 1209599, "userName": "preferredrepair@profilegorilla.com", ".issued": "Wed, 12 May 2021 12:00:55 GMT", ".expires": "Wed, 26 May 2021 12:00:55 GMT" }';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(200);
            return res;
        }
    }
    private class WebServiceMockImpl implements WebServiceMock 
    {
        public void doInvoke(
            Object stub, Object request, Map<String, Object> response,
            String endpoint, String soapAction, String requestName,
            String responseNS, String responseName, String responseType) 
        {
            if(request instanceof MetadataService1.retrieve_element)
                response.put('response_x', new MetadataService1.retrieveResponse_element());
            else if(request instanceof MetadataService1.checkDeployStatus_element)
                response.put('response_x', new MetadataService1.checkDeployStatusResponse_element());
            else if(request instanceof MetadataService1.listMetadata_element)
                response.put('response_x', new MetadataService1.listMetadataResponse_element());
            else if(request instanceof MetadataService1.checkRetrieveStatus_element)
                response.put('response_x', new MetadataService1.checkRetrieveStatusResponse_element());
            else if(request instanceof MetadataService1.describeMetadata_element)
                response.put('response_x', new MetadataService1.describeMetadataResponse_element());
            else if(request instanceof MetadataService1.deploy_element)
                response.put('response_x', new MetadataService1.deployResponse_element());
            else if(request instanceof MetadataService1.updateMetadata_element)
                response.put('response_x', new MetadataService1.updateMetadataResponse_element());
            else if(request instanceof MetadataService1.renameMetadata_element)
                response.put('response_x', new MetadataService1.renameMetadataResponse_element());
            else if(request instanceof  MetadataService1.cancelDeploy_element)
                response.put('response_x', new MetadataService1.cancelDeployResponse_element());
            else if(request instanceof  MetadataService1.deleteMetadata_element)
                response.put('response_x', new MetadataService1.deleteMetadataResponse_element());
            else if(request instanceof  MetadataService1.upsertMetadata_element)
                response.put('response_x', new MetadataService1.upsertMetadataResponse_element());
            else if(request instanceof  MetadataService1.createMetadata_element)
                response.put('response_x', new MetadataService1.createMetadataResponse_element());
            else if(request instanceof  MetadataService1.deployRecentValidation_element)
                response.put('response_x', new MetadataService1.deployRecentValidationResponse_element());
            else if(request instanceof MetadataService1.describeValueType_element)
                response.put('response_x', new MetadataService1.describeValueTypeResponse_element());
            else if(request instanceof MetadataService1.checkRetrieveStatus_element)
                response.put('response_x', new MetadataService1.checkRetrieveStatusResponse_element());
            return;
        }
    }    
}