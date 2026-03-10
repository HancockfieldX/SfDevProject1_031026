global class CreateSymbilityNote {

    @InvocableMethod(label='Create Symbility Notes' description='Pass param and create Symbility notes using apex' )
    global static void invokeService(List<ActionRequest> requests) {
        if (requests.size()>0) {
            ActionRequest request = requests[0];
            
            String noteContent = request.note.replaceAll('&', '&#38;');
            noteContent = request.note.escapeHtml4();
            noteContent = noteContent.replaceAll('&ndash;', '–');
            noteContent = noteContent.replaceAll('&rsquo;', '’');
            
            String title = request.title.escapeHtml4();
            String userName = UserInfo.getName();
            Id recordId = request.recordId;
            String currentTime = DateTime.now().format('MMM dd yyyy HH:mm:ss a');
            String lastNote = title+'<br/>'+noteContent+'<br/>'+userName;
            
            list<Case> cases = new list<Case>();
            
            String sObjName = recordId.getSObjectType().getDescribe().getName();
            if(sObjName.equalsIgnoreCase('case')) {
                cases = [SELECT Id,CaseNumber,mfn__c,Symbility_Claim_Id__c FROM Case WHERE Id=:recordId AND Case_Origins__c='Symbility API'];
            }
            else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c')) {
                cases = [SELECT Id,CaseNumber,mfn__c,Symbility_Claim_Id__c FROM Case WHERE Managed_Repair_Network__c=:recordId AND Case_Origins__c='Symbility API'];
            }
            else if(sObjName.equalsIgnoreCase('Engineering__c')) {
                cases = [SELECT Id,CaseNumber,Symbility_Claim_Id__c FROM Case WHERE Engineering_Id__c=:recordId AND Case_Origins__c='Symbility API'];
            }
            
            if( cases != null && cases.size() > 0 ) {
                Case cs = cases[0];
                String Symbility_Claim_Id = cs.Symbility_Claim_Id__c;
                if( Symbility_Claim_Id != null && Symbility_Claim_Id != '' ) {
                    String response = createNote(lastNote,Symbility_Claim_Id);
                    System.debug('response'+response);
                }
            }
            
            
            ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = request.title;
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf(noteContent);
            objCntNote.FirstPublishLocationId = recordId;
            insert objCntNote;
        }
    }
    
    global class ActionRequest
    {
        @InvocableVariable(required = true)
        public String recordId;
        
        @InvocableVariable(required = true)
        public String title;
        
        @InvocableVariable(required = true)
        public String note;
    }
    
    public static String createNote(String note,String claimId) {
        String body = '{ "Entry": "'+note+'", "NotifyParticipants": false, "IntendedForInsured": true }';
        String length = String.valueOf(body.length());
        String token =  SymbilityWebServiceHelper.getToken();
        String url = Label.SymbilityEndPoint +'claims/'+claimId + '/journal-entries' ;
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer '+token);
        req.setBody(body);
        HttpResponse res = new HttpResponse();
        
        res =  http.send(req);
        if( res.getStatusCode() == 201)  {
            return 'Success';
        }
        else  {
            System.debug('res=>'+res.getBody());
            return 'error';
        }
        
        
    }
    
    
}