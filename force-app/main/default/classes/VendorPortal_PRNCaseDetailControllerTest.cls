/**
 * @description       :
 * @author            : Raviteja Mali
 * @group             :
 * @last modified on  : 08-26-2025
 * @last modified by  : Raviteja Mali
 **/
@isTest
public class VendorPortal_PRNCaseDetailControllerTest {

        @testSetup
        public static void testSetup()
        {
            Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
            account a = new account();
            a.name = 'American Integrity Insurance Co';
            insert a;
            account a2 = new account();
            a2.name = 'Maison Insurance';
            insert a2;
            account a3 = new account();
            a3.name = 'Swyfft';
            insert a3;
            account a4 = new account();
            a4.name = 'Olympus Insurance';
            insert a4;
            
            contact con = new contact();
            con.lastname = 'dev';
            con.AccountId = a.id;
            insert con;
            
            Service_Provider_Questionnaire__c  service = new Service_Provider_Questionnaire__c();
            service.Name = 'test test';
            insert service;
            
            Case cs = new Case();
            cs.Subject = '12345';
            cs.Symbility_Assignment_Id__c = '-2147483647';
            cs.Claim_Number__c = 'qwe23456';
            cs.Claim__c = 'qwe23456';
            cs.red_flag_automation_check__c = true;
            cs.mfn__c = null;
            cs.AccountId = a3.Id;
            cs.Service_Provider__c = service.id;
            cs.Policyholder_Owner_Name__c = 'test test';
            cs.RecordTypeId = mrnRecordTypeId;
            insert cs;

            ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = 'qwerty';
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf('note');
            objCntNote.Priority__c = 'High';
            objCntNote.Note_Creator__c = 'Gerg';  // ParentId
            insert objCntNote;
            ContentVersion objCntNote1 = new ContentVersion();
            objCntNote1.Title = 'qwerty';
            objCntNote1.PathOnClient = objCntNote.Title + '.snote';
            objCntNote1.VersionData = Blob.valueOf('note');
            objCntNote1.Priority__c = 'High';
            objCntNote1.Note_Creator__c = 'Gerg';  // ParentId
            insert objCntNote1;
        }

        private class UpdateNotesMock implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest req) {
                System.assertEquals('POST', req.getMethod());
                System.assertEquals(
                    'callout:ION_Self_Callout/services/apexrest/vendorportal/createContentDistribution',
                    req.getEndpoint()
                );
                HttpResponse res = new HttpResponse();
                res.setStatusCode(200);
                res.setBody('{"success": true, "message": "ok"}');
                return res;
            }
        }
        
        @isTest
        public static void m1()
        {
            Test.setMock(HttpCalloutMock.class, new UpdateNotesMock());
            Case cs = [SELECT Id, Claim__c FROM Case LIMIT 1];
            ContentVersion objCntNote1 = [SELECT Id FROM ContentVersion LIMIT 1];
            Test.startTest();
            VendorPortal_PRNCaseDetailController.linkFiletoCase(cs.Id, objCntNote1.Id, 'COS');
            Test.stopTest();
        }

       

        @isTest
        public static void m2()
        {
            Case cs = [SELECT Id, Claim__c FROM Case LIMIT 1];
            Map<String,String> mapOfCase = new Map<String,String>();
            mapOfCase.put('Job_Sold_Date', String.valueOf(DateTime.now() ));
            mapOfCase.put('Initial_Contact_Date', String.valueOf(DateTime.now() ));
            mapOfCase.put('Expected_Job_Completion_Date', String.valueOf(DateTime.now() ));
            mapOfCase.put('Date_and_Time_of_Inspection', null);
            mapOfCase.put('Job_Started_Date', null);
            mapOfCase.put('Job_Completed_Date', null);
            mapOfCase.put('JobNotSoldDate', null);
            mapOfCase.put('Job_Not_Sold_Reason', 'null');
            mapOfCase.put('EstimateAmount', 'EstimateAmount');
            mapOfCase.put('ProjectManagerEmail', 'ProjectManagerEmail');
            mapOfCase.put('ProjectManagerName', 'ProjectManagerName');
            mapOfCase.put('NameOfNoteContractor', 'NameOfNoteContractor');
            mapOfCase.put('ProjectManagerEmail', 'ProjectManagerEmail@gmail.coom');
            mapOfCase.put('Date_and_Time_Inspection_Changed_Reason', 'null');
            String maps  = JSON.serialize( mapOfCase );
            VendorPortal_PRNCaseDetailController.getCases(cs.Claim__c , 'test', 'test');
            VendorPortal_PRNCaseDetailController.getCaseId('oY21BZyfR21YgII5BAK0vywsXUWc1AQzav77oiz8sEoXOWqiXz299vDXnQpwIWiH');
            VendorPortal_PRNCaseDetailController.refreshNotes(cs.Id,'wrehtrtvjhbkewnfkwe','qwer','wert','rew');
            
            VendorPortal_PRNCaseDetailController.acceptCase(cs.Id); 
            VendorPortal_PRNCaseDetailController.getServiceProvider(cs.Id);
            VendorPortal_PRNCaseDetailController.checkCaseId(cs.Id);
            VendorPortal_PRNCaseDetailController.cancelCaseAssignment(cs.Id, 'reason');
            VendorPortal_PRNCaseDetailController.rejectTheCase(cs.Id, 'reason'); 
            
            VendorPortal_PRNCaseDetailController.updateCaseRecord(cs.Id, maps);
            VendorPortal_PRNCaseDetailController.setEscalation(cs.Id,'wrehtrtvjhbkewnfkwe', 'reason');
            MyEncodingUtil.decodeString('oY21BZyfR21YgII5BAK0vywsXUWc1AQzav77oiz8sEoXOWqiXz299vDXnQpwIWiH');
            MyEncodingUtil.encodeString('str');
            VendorPortal_PRNCaseDetailController.getNotesHistory(cs.Id);
            VendorPortal_PRNCaseDetailController.getFiles(cs.Id);
        }
        
        
    }