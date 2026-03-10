@isTest
public class TitanFormGetNoteBodyTest {

     @isTest
    public static void m1()
    {
        addUtilityClass.addAccountTest();
    	Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        test.startTest();
        account a = new account();
        a.name = 'Southern Fidelity Insurance';
        insert a;
        
         ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Test Content Note';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('This is Test Content Note');
        insert objCntNote;
        
        System.debug('filetye  :: '+ objCntNote.FileType);
        
        ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :objCntNote.Id];
        
       
        
        String myJSON = '{ "noteId" : "'+testContent.Id+'" }';

        RestRequest request = new RestRequest();
        request.requestUri ='/services/apexrest/GetNoteBody';
        request.httpMethod = 'POST';
		request.requestBody = Blob.valueof(myJSON);
		
        RestContext.request = request;
		String response = TitanFormGetNoteBody.doPost();
    }
}