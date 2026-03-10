global class HancockImportFiles  implements Database.Batchable<String>, Database.AllowsCallouts{
    
    
    global list<String> assetIds = new list<String>(); 
    global Map<String,String> mapOfAssests = new Map<String,String>();
    global Map<String,String> mapOfAssestNames = new Map<String,String>();
    global Map<String,String> mapOfFileNames = new Map<String,String>();
    
    global HancockImportFiles(list<String> assetIds1,Map<String,String> mapOfAssests1,Map<String,String> mapOfAssestNames1,Map<String,String> mapOfFileNames1){
        System.debug('assetIds1'+assetIds1);
        assetIds = assetIds1;
        mapOfAssests = mapOfAssests1;
        mapOfAssestNames = mapOfAssestNames1;
        mapOfFileNames = mapOfFileNames1;
    }
    
    global list<String> start(Database.BatchableContext BC)  {
        System.debug('assetIds1'+assetIds);
        return assetIds;
    }
    
    global void execute(Database.BatchableContext BC, list<String> assetIds)  {
        String assetId =  assetIds[0];
        String CaseId = String.valueOf(mapOfAssests.get(assetId));
        Hancock_API_History__c history = new Hancock_API_History__c();
        history.Request_Name__c = 'HancockClaimDataRefresh';
        String historyResponse = 'Success';
        String statusCode = '';
        try {
            Blob assetFile = HancockService.getClaimAssetFile(assetId);
            if( assetFile != null ) {
                
                String AssetName = String.valueOf(mapOfAssestNames.get(assetId));
                String FileName = String.valueOf(mapOfFileNames.get(assetId));
                ContentVersion file = new ContentVersion();
                file.Title = AssetName;
                file.PathOnClient = FileName;
                file.VersionData =  assetFile;
                file.Hancock_Asset_Id__c =  assetId;
                file.FirstPublishLocationId = CaseId;
                insert file;
            }
        }
        catch( Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            historyResponse = 'Line '+ e.getLineNumber() + ',  ' + 'Exception: ' + e.getMessage();
        }
        history.Case_Id__c = CaseId;
        history.API_Response__c = historyResponse;
        insert history;
        
    } 
    

global void finish(Database.BatchableContext BC) {
    
}

}