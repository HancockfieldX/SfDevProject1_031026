@RestResource(urlMapping='/ReadNoteHistory/*')
global class TitanFormReadNote {
    
    @HttpPost
    global static String doPost()  {
        RestRequest req = RestContext.request;
        System.debug('req=>'+req);
        String body = req.requestBody.toString();                        
        Map<String,Object> mapOfReq =  (Map<String,Object>) JSON.deserializeUntyped(body);
        String noteId = (String) mapOfReq.get('noteId');
        String caseId = (String) mapOfReq.get('caseId');
        String response = '';
        
        list<ContentVersion> versions = [SELECT Id, Title, FirstPublishLocationId, CreatedDate,OwnerId,VersionData,Owner.Name
                                         FROM ContentVersion where Id=:noteId ];
        
        if(  versions.size()  > 0) {
            ContentVersion newVersion = new ContentVersion();
            newVersion.Id = versions[0].Id;
            newVersion.Read_By_Vendor__c = true;
            update newVersion;
            
            Id Titan_Form_User_Id = Label.Titan_Form_User_Id;
            if( versions[0].OwnerId != Titan_Form_User_Id ) {
                list<Vendor_Notes_History__c> histories = [SELECT id,Case__c,Content_Version_Id__c,Note_Created_Date__c,Note_Read_Date_and_Time__c,Note_Body__c,
                                                          Note_Owner_Name__c  FROM Vendor_Notes_History__c WHERE Content_Version_Id__c =:versions[0].Id];
                    if( histories != null && histories.size()>0 ) {
                        Vendor_Notes_History__c history = histories[0];
                        history.Note_Created_Date__c = versions[0].CreatedDate;
                        history.Note_Read_Date_and_Time__c = DateTime.now();
                        history.Note_Body__c = versions[0].VersionData.toString();
                        update history;
                    }  
                	else {
                    Vendor_Notes_History__c history = new Vendor_Notes_History__c();
                    history.Note_Owner_Name__c = versions[0].Owner.Name;
                    String NoteBody = versions[0].VersionData.toString();
                    history.Note_Body__c = NoteBody;
                    history.Case__c = caseId;
                    history.Content_Version_Id__c = versions[0].Id;
                    history.Note_Created_Date__c = versions[0].CreatedDate;
                    history.Note_Read_Date_and_Time__c = DateTime.now();
                    insert history;
                }
                
                
                
            }
            
            
        }
        
        
        return response;
    }
}