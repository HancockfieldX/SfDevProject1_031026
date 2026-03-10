global class InvoiceEngineeringBatchClass implements Database.Batchable<sObject>, Database.AllowsCallouts {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String query = 'SELECT Id, Invoice_Number_MFN__c, Engineering_ID__c, Service_Provider_Billing__c from case where Invoice_Number_MFN__c!=null and Invoice_Execute_Batch__c=true';
        return Database.getQueryLocator(query);
    }
    //Review all the data how invoice ids are stored in case
    //Refresh the token manually first
	//Service provider must be filled in
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        String invoiceIds = '';
        Map<String, Case> caseInfo = new Map<String, Case>();

        for(Case caseObj: caseList) {
            if(caseObj.Invoice_Number_MFN__c.contains(',')) {
                 invoiceIds+=getAllInvoiceIds(caseObj.Invoice_Number_MFN__c);
                 caseInfo = getCaseMap(caseInfo, caseObj, caseObj.Invoice_Number_MFN__c);
            } else {
                invoiceIds+='\''+ caseObj.Invoice_Number_MFN__c + '\''+',';
                caseInfo.put(caseObj.Invoice_Number_MFN__c, caseObj);
            }
        }
        invoiceIds = invoiceIds.removeEnd(',');
        system.debug('Total Cases'+caseList.size()+' Doc Nums going for processing '+invoiceIds);
        Map<String, Map<String, String>> invInfo = pullDataFromQBO(invoiceIds);        
		createInvoiceInSF(invInfo, caseInfo);        
    }   
     
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }
    
    public static string getAllInvoiceIds(String invMFN) {
        String invoiceIds = '';
        for(string inv:invMFN.split(', ')){
            invoiceIds+='\''+ inv + '\''+',';
        }
        return invoiceIds;
    }
    
    public static string getQueryUrl(String invoiceIds) {
        return Label.QboUrl+'/query?query=SELECT%20*%20from%20Invoice%20where%20docNumber%20in%20('+ invoiceIds+')';
    }
    
    public static string getAccessToken() {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        return connectSettingInfos[0].access_token__c;
    }
    
    public static Map<String, Map<String, String>> pullDataFromQBO(String invoiceIds) {
        String qUrl = getQueryUrl(invoiceIds);
        String accessToken = getAccessToken();
        system.debug('--'+qUrl+accessToken);  
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(qUrl);
        httpReq.setHeader('Authorization' , 'Bearer '+accessToken);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
      
        httpRes = http.send(httpReq);
        
        if(httpRes.getStatusCode() == 200){
            return processResponse(httpRes.getBody());
        } else if(httpRes.getStatusCode() == 401) {             
            system.debug('---UNAUTHORIZED ENDPOINT---');
            return null;
        }
        else {
            system.debug('Check-->'+ httpRes.getStatusCode());
            return null;
        }
    }
    
    public static Map<String, Map<String, String>> processResponse(String respBody) {
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('QueryResponse');
        if(response_Map.get('Invoice')!=null){
            List<Object> invoiceLists = (List<Object>)response_Map.get('Invoice');
            system.debug('Invoices Came from QBO'+invoiceLists.size());
            Map<String, Map<String, String>> invoiceObjInfo = new Map<String, Map<String, String>>();
            
            for(Object invObj:invoiceLists) {
                Map<String, Object> invAttributes = (Map<String, Object>)invObj;
                String invoiceId = (String)invAttributes.get('Id');
                String invoiceDocNumber = (String)invAttributes.get('DocNumber');
                Decimal invoiceBal = (Decimal)invAttributes.get('Balance');
                Decimal invoiceTotalAmt = (Decimal)invAttributes.get('TotalAmt');
                String invoiceDate = (String)invAttributes.get('TxnDate');
                
                Map<String, String> invoiceSubObjInfo = new Map<String, String>();
                invoiceSubObjInfo.put(invoiceId, getInvStatus(invoiceBal, invoiceTotalAmt)+'-'+invoiceTotalAmt+'-'+invoiceDate.replace('-', '/'));
                system.debug('+Orignal doc+'+invoiceDocNumber);  
                invoiceObjInfo.put(invoiceDocNumber, invoiceSubObjInfo);

                system.debug('++'+invoiceId);                
            }
            return invoiceObjInfo;
        }
        return null;
    }
    
    public static string getInvStatus(Decimal invoiceBal, Decimal invoiceTotalAmt) {
        if(invoiceBal==0) {
            return 'Paid';
        } else if(invoiceTotalAmt > invoiceBal && invoiceBal!=0) {
            return 'Partial Paid';
        } else if (invoiceTotalAmt == invoiceBal){
            return 'UnPaid';
        }
        return null;
    }
    
    public static void createInvoiceInSF(Map<String, Map<String, String>> invoiceInfo, Map<String, Case> caseInfo) {
        Map<String, String> invoiceInfoMap = new Map<String, String>();
        List<Invoices__c> invObjs = new List<Invoices__c>();
		Set<Case> caseListUp = new Set<Case>();
        List<Case> caseListUpdate = new List<Case>();
        for(String docNum:caseInfo.keySet()) {
            
            invoiceInfoMap = invoiceInfo.get(docNum);
            Case caseObj = caseInfo.get(docNum);
            
            String qbId = null;
            String invStatus = null;
            Date invTxnDate = null;
            Decimal invAmt = 0;
            
            caseObj.Invoice_Executed__c = true;
            caseObj.Invoice_Execute_Batch__c = false;
            caseListUp.add(caseObj);
            
            for(String qId:invoiceInfoMap.KeySet()){
                system.debug('See mp-->'+invoiceInfoMap.get(qId));
                List<string> tempVal = invoiceInfoMap.get(qId).split('-');
                invStatus = tempVal[0];
                invAmt = Decimal.valueOf(tempVal[1]);
                invTxnDate = setStringToDateFormat(tempVal[2]);
                qbId = qId;
            }
            
            Invoices__c inObj = new Invoices__c(
            	name = 'QB Invoice '+qbId,
                QB_Invoice_Id__c = qbId,
                Invoice_Status__c = invStatus,
                case__c = caseObj.Id,
                account__c = caseObj.Service_Provider_Billing__c,
                Amount__c = invAmt,
                Engineering__c = caseObj.Engineering_ID__c,
                Invoice_Date__c = invTxnDate,
                Temp_Invoice_Name__c = docNum
            );
            invObjs.add(inObj);
        }
        insert invObjs;
        for(Case caseOb:caseListUp) {
            caseListUpdate.add(caseOb);
        }
        update caseListUpdate;
    }
    
    public static Map<String, Case> getCaseMap(Map<String, Case> caseInfo, Case caseObj, String invMFN) {        
        for(string inv:invMFN.split(', ')){
            caseInfo.put(inv, caseObj);
        }
        return caseInfo;
    }
    
    public static Date setStringToDateFormat(String myDate) {
        myDate = myDate.replace('/', '-');
        String[] myDateOnly = myDate.split('-');
        Integer myIntDate = integer.valueOf(myDateOnly[2]);
        Integer myIntMonth = integer.valueOf(myDateOnly[1]);
        Integer myIntYear = integer.valueOf(myDateOnly[0]);
        return Date.newInstance(myIntYear, myIntMonth, myIntDate);
    }
    
}