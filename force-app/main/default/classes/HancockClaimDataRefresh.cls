global class HancockClaimDataRefresh  implements Database.Batchable<String>,  Database.Stateful , Database.AllowsCallouts {
    
    
    global list<String> assetIds = new list<String>();
    global Map<String,String> mapOfAssests = new Map<String,String>();
    global list<String> NotesLists = new list<String>();
    global Map<String,String> mapOfAssestNames = new Map<String,String>();
    global Map<String,String> mapOfFileNames = new Map<String,String>();
    
    global list<String> start(Database.BatchableContext BC) {
        Set<String> claimIds = HancockService.getAllClaims();
        list<String> templist = new List<String>();
        templist.addAll(claimIds);
        System.debug('claimIds=>'+claimIds.size());
        System.debug('templist=>'+templist.size());
        return templist;
    }
    
    
    global void execute(Database.BatchableContext BC, list<String> claimIds) {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        for(String claimId : claimIds  ) {
            
            list<Case> caseList = [SELECT Id,CaseNumber,RecordTypeId,PRN_Claim_Status__c,Status FROM Case WHERE Hancock_Claim_Id__c=:claimId ORDER BY CreatedDate DESC LIMIT 1];
            
            if( caseList.size() > 0 ) {
                Case cs = caseList[0];
                
                Hancock_API_History__c history = new Hancock_API_History__c();
                history.Request_Name__c = 'HancockClaimDataRefresh';
                String historyResponse = 'Success';
                String statusCode = '';
                try {
                    
                    
                    HancockClaim claimDetails = HancockService.getClaim(claimId);
                    
                    
                    
                    list<ContentVersion> versions = [SELECT Id, ContentDocumentId, Title, FileType, Hancock_Asset_Id__c, FirstPublishLocationId FROM ContentVersion 
                                                     WHERE FirstPublishLocationId = :cs.Id];
                    
                    list<String> fileList = new list<String>();
                    list<String> assetIdList = new list<String>();
                    for( ContentVersion  version : versions ) {
                        if( version.FileType == 'SNOTE' ) {
                            fileList.add( version.Title );
                        }
                        if( version.Hancock_Asset_Id__c != null && version.Hancock_Asset_Id__c!= ''  ) {
                            assetIdList.add(version.Hancock_Asset_Id__c);
                        }
                    }
                    
                    String commentResponse = HancockService.getClaimComments(claimId);
                    historyResponse = commentResponse;
                    System.debug('commentResponse='+commentResponse);
                    Map<String,Object> mapofComments = new Map<String,Object>();
                    if( commentResponse != null ) {
                        Map<String,Object> mapOfResponse = (Map<String,Object>) JSON.deserializeUntyped(commentResponse);
                        if( mapOfResponse != null && mapOfResponse.containsKey('ClaimComments') ) {
                            list<Object> commentsList = (list<Object>) mapOfResponse.get('ClaimComments');
                            if( commentsList != null ) {
                                for(Object obj : commentsList ) {
                                    if( obj != null ){
                                        Map<String,Object> mapOfComment = (Map<String,Object>) obj;
                                        String CommentId = String.valueOf( mapOfComment.get( 'Id'));
                                        mapofComments.put(CommentId, obj);
                                    }                            
                                }
                            }
                            
                        }
                        
                    }
                    
                    list<ContentVersion> files = new list<ContentVersion>();
                    for(String  title:mapofComments.keySet() ) {
                        if(! fileList.contains(title) ) {
                            Object obj = mapofComments.get(title);
                            Map<String,Object> mapOfComment = (Map<String,Object>) obj;
                            String CommentText = String.valueOf(mapOfComment.get('CommentText'));
                            String CreatedOn = String.valueOf(mapOfComment.get('CreatedOn'));
                            CommentText = CommentText.replaceAll('’', '');
                            CommentText = CommentText.stripHtmlTags();
                            CommentText = CommentText.escapeHtml4();
                            CommentText = CommentText.escapeXml();
                            CommentText = CommentText.escapeUnicode();
                            
                            ContentVersion file = new ContentVersion();
                            file.Title = title;
                            file.PathOnClient = file.Title + '.SNOTE';
                            file.VersionData = Blob.valueOf(CommentText);
                            file.FirstPublishLocationId = cs.Id;
                            files.add(file);
                        }
                        
                    }
                    
                    System.debug('claimId='+claimId);
                    String assetResponse = HancockService.getClaimAssets(claimId);
                    System.debug('assetResponse='+assetResponse);
                    Map<String,Object> mapofAssets = new Map<String,Object>();
                    if( assetResponse != null ) {
                        Map<String,Object> mapOfResponse = (Map<String,Object>) JSON.deserializeUntyped(assetResponse);
                        System.debug('mapOfResponse='+mapOfResponse);
                        if( mapOfResponse != null && mapOfResponse.containsKey('ClaimAssets') ) {
                            list<Object> assetList = (list<Object>) mapOfResponse.get('ClaimAssets');
                            System.debug('assetList='+assetList);
                            if( assetList != null ) {
                                
                                list<String> FileNames = new list<String>();
                                for(Object obj : assetList ) {
                                    if( obj != null ){
                                        Map<String,Object> mapofAsset = (Map<String,Object>) obj;
                                        System.debug('mapofAsset='+mapofAsset);
                                        System.debug('mapOfFileNames='+mapOfFileNames);
                                        String assetId = String.valueOf( mapofAsset.get( 'Id'));
                                        if(! assetIdList.contains(assetId) ) {
                                            String AssetName = String.valueOf(mapofAsset.get('AssetName'));
                                            String FileName = String.valueOf(mapofAsset.get('FileName'));
                                            if( FileName != null ){
                                                FileNames.add('FileName');
                                            }
                                        }
                                    }
                                }
                                
                                Boolean getAllFiles = false;
                                if( ( !FileNames.contains('Structure 1') )     ) {
                                    if( cs.RecordTypeId == mrnRecordTypeId ) {
                                        if( cs.PRN_Claim_Status__c == 'Estimate in QA' ||  cs.PRN_Claim_Status__c == 'Internal QA' ) {
                                            getAllFiles = true;
                                        }
                                    }
                                    else {
                                        if( cs.Status == 'Estimate in QA' ||  cs.Status == 'Internal QA' ) {
                                            getAllFiles = true;
                                        }
                                    }
                                }
                                
                                for(Object obj : assetList ) {
                                    if( obj != null ){
                                        Map<String,Object> mapofAsset = (Map<String,Object>) obj;
                                        System.debug('mapofAsset='+mapofAsset);
                                        System.debug('mapOfFileNames='+mapOfFileNames);
                                        String assetId = String.valueOf( mapofAsset.get( 'Id'));
                                        if(! assetIdList.contains(assetId) ) {
                                            String AssetName = String.valueOf(mapofAsset.get('AssetName'));
                                            String FileName = String.valueOf(mapofAsset.get('FileName'));
                                            if(  getAllFiles  || (FileName != null && FileName.startsWithIgnoreCase('Structure 1'))  ) {
                                                mapofAssets.put(assetId, obj);
                                                assetIds.add(assetId);
                                                mapOfAssests.put(assetId, cs.Id );
                                                mapOfAssestNames.put(assetId, AssetName );
                                                mapOfFileNames.put(assetId, FileName );  
                                            }
                                            
                                        }
                                        
                                    }                            
                                }
                            }
                            
                        }
                    }
                    
                    if( claimDetails != null && claimDetails.projectInformation != null) {
                        
                        String hancockStatus = claimDetails.projectInformation.status;
                        String serviceType = String.valueOf(claimDetails.projectInformation.serviceType);
                        String status = getStatus(hancockStatus);
                        Boolean updateCase = false;
                        if( cs.RecordTypeId == mrnRecordTypeId ) {
                            if( status != null && cs.PRN_Claim_Status__c != status && cs.PRN_Claim_Status__c != 'Estimate in QA'  && cs.PRN_Claim_Status__c != 'Estimate in QA' ) {
                                cs.PRN_Claim_Status__c = status;
                                updateCase = true;
                            }
                            else if(serviceType == '53'  && cs.PRN_Claim_Status__c != 'Estimate in QA' && cs.PRN_Claim_Status__c != 'Estimate in QA' ) {
                                cs.PRN_Claim_Status__c = 'Reject Job';
                                updateCase = true;
                            }
                        }
                        else {
                            if( status != null && cs.Status != status  && cs.Status != 'Estimate in QA' && cs.PRN_Claim_Status__c != 'Estimate in QA'  ) {
                                cs.Status = status;
                                updateCase = true;
                            }
                            else if(serviceType == '53'  && cs.Status != 'Estimate in QA') {
                                cs.Status = 'Reject Job';
                                updateCase = true;
                            }
                        }
                        
                        if( updateCase ) {
                            update cs;
                        }
                        
                        
                    }
                    
                    
                    if( files.size() > 0 ) {
                        insert files;
                        for(ContentVersion  file : files )  {
                            NotesLists.add(file.Id);
                        }
                        
                    }
                    
                    
                } 
                catch( Exception e) {
                    System.debug('The following exception has occurred: ' + e.getMessage());
                    historyResponse = 'Line '+ e.getLineNumber() + ',  ' + 'Exception: ' + e.getMessage();
                }
                
                history.Case_Id__c = cs.Id;
                history.API_Response__c = historyResponse;
                insert history;
            
        }
        
    }
    
}

    
    global void finish(Database.BatchableContext BC) {
        if(Test.isRunningTest()) {
            Database.executeBatch(new HancockNotesBatch(NotesLists), 200);
            Database.executeBatch(new HancockImportFiles(assetIds,mapOfAssests,mapOfAssestNames,mapOfFileNames), 200); 
        }
        else
        {
            Database.executeBatch(new HancockNotesBatch(NotesLists), 1);
        Database.executeBatch(new HancockImportFiles(assetIds,mapOfAssests,mapOfAssestNames,mapOfFileNames), 1);
        }
        
        
    }
    
    
    public static String getStatus(String hancockStatus){
        
        Map<String,String> mapOfStatus = new Map<String,String>();
        mapOfStatus.put('Customer Contacted', 'Customer Contacted');
        mapOfStatus.put('Scheduled', 'Inspection Pending');
        mapOfStatus.put('Assigned', 'Inspection Pending');
        mapOfStatus.put('Confirmed', 'Inspection Pending');
        mapOfStatus.put('Complete', 'Inspected');
        mapOfStatus.put('Billed', 'Inspected');
        mapOfStatus.put('Review', 'Inspected');
        mapOfStatus.put('Out of coverage', 'Reject Job');
        
          if( mapOfStatus.containsKey(hancockStatus) ) {
           return mapOfStatus.get(hancockStatus);
        }
        
        
        return null;
        
    }
    
}