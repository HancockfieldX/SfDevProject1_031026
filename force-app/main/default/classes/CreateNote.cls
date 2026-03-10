global class CreateNote {
    
    @InvocableMethod(label='Create Notes' description='Pass param and create notes using apex' )
    global static void invokeService(List<ActionRequest> requests){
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
            String lastNote = title+'<br/>'+noteContent+'<br/>'+userName+'<br/>'+'Date Created '+currentTime;
            
            ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = request.title;
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf(noteContent);
            //Parent ID
            objCntNote.FirstPublishLocationId = recordId;
            insert objCntNote;
            
            String sObjName = recordId.getSObjectType().getDescribe().getName();
            if (sObjName.equalsIgnoreCase('Case')) {
                list<Case> cases = [SELECT Id, Managed_Repair_Network__c FROM Case WHERE id=:recordId];
                if (cases.size() > 0) {
                    Case cs = cases[0];
                    cs.Last_Note_By_Internal_User__c = lastNote;
                    cs.Internal_Note_Inserted_Automation__c = true;
                    update cs;
                    
                    Managed_Repair_Network__c mrn = new Managed_Repair_Network__c();
                    mrn.Id = cs.Managed_Repair_Network__c;
                    mrn.Internal_Note_Inserted_Automation__c = true;
                    update mrn;
                }  
            } else {
                list<Managed_Repair_Network__c> mrns = [SELECT Id,Case__c FROM Managed_Repair_Network__c WHERE id=:recordId];
                if( mrns.size() > 0 )
                {
                    Managed_Repair_Network__c mrn = mrns[0];
                    mrn.Last_Note_By_Internal_User__c = lastNote;
                    mrn.Internal_Note_Inserted_Automation__c = true;
                    update mrn; 
                    
                    Case cs = new Case();
                    cs.Id = mrn.Case__c;
                    cs.Internal_Note_Inserted_Automation__c = true;
                    update cs;
                }
                 
            }
            list<Case> cases = new list<Case>();
            if(sObjName.equalsIgnoreCase('Case')) {
               cases = [Select ID, Claim_Number__c, Claim__c, Underwriting_Company__c, MFN__c,Account_Name__c,Case_Origins__c From Case Where Id = :recordId limit 1]; 
            } else {
                 cases = [Select ID, Claim_Number__c, Claim__c, Underwriting_Company__c, MFN__c,Account_Name__c,Case_Origins__c From Case Where Managed_Repair_Network__c = :recordId limit 1]; 
            }
            
            if (cases.size() > 0) {
                Case c = cases[0];
                String claim = c.Claim_Number__c == null ? c.Claim__c : c.Claim_Number__c;
                String pdfString = EncodingUtil.base64Encode(Blob.valueOf(noteContent));
                Map<String,String> docsMap = new Map<String,String>();
                docsMap.put('PRN Note', pdfString);
                
                String jsonMap = JSON.serialize(docsMap);
                if(c.MFN__c != null && c.MFN__c.containsIgnoreCase('-') && title.containsIgnoreCase('cds') && c.Account_Name__c == 'Southern Fidelity Insurance' ){
                    list<String> assignIds = c.MFN__c.split('-');
                    String vendorId = assignIds[1];
                    //Make call to CDS Web service
                    CDSWebService.uploadNoteToCDSCallout(noteContent, 'PRN Note.pdf', claim, vendorId, c.Underwriting_Company__c);
                } else if (c.MFN__c != null && (title.containsIgnoreCase('xact') || noteContent.containsIgnoreCase('xact')) && c.Case_Origins__c.equalsIgnoreCase('Xact API')) {
                    XactWebService.createNoteInXact(c.Id, c.MFN__c, request.note);
                }
            }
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
}