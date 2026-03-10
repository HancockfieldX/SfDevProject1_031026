@isTest
public class SymbilityStatusUpdateServiceTest {

    class SymbilityMockCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testAllStatusScenarios() {
        Test.setMock(HttpCalloutMock.class, new SymbilityMockCallout());

        SymbilityStatusUpdateService.RequestParams req1 = new SymbilityStatusUpdateService.RequestParams();
        req1.UniqueClaimId = 'READY1';
        req1.status = 'Ready to pay';
        req1.AssignmentId = 'A1';

        SymbilityStatusUpdateService.RequestParams req2 = new SymbilityStatusUpdateService.RequestParams();
        req2.UniqueClaimId = 'INPROGRESS1';
        req2.status = 'Job in progress';
        req2.AssignmentId = 'A2';

        SymbilityStatusUpdateService.RequestParams req3 = new SymbilityStatusUpdateService.RequestParams();
        req3.UniqueClaimId = 'COMPLETE1';
        req3.status = 'Job completed';
        req3.AssignmentId = 'A3';

        List<SymbilityStatusUpdateService.RequestParams> allReqs = new List<SymbilityStatusUpdateService.RequestParams>{ req1, req2, req3 };

        Test.startTest();
        for (SymbilityStatusUpdateService.RequestParams req : allReqs) {
            SymbilityStatusUpdateService.UpdateStatusBackToSymbility(new List<SymbilityStatusUpdateService.RequestParams>{ req });
        }
        Test.stopTest();
    }
}