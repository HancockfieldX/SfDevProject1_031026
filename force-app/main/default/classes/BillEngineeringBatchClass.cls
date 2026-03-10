global class BillEngineeringBatchClass implements Database.Batchable<sObject>, Database.AllowsCallouts {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, Invoice_Number_MFN__c, Claim__c, engineering_id__c, Service_Provider_Billing__c from case where Invoice_Number_MFN__c!=null and Bill_Execute_batch__c=true';
        return Database.getQueryLocator(query);
    }
    //Review all the data how Bill ids are stored in case
    //Refresh the token manually first
    //Service provider must be filled in
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        String billIds = '';
        String billIdsWithWildCard = '';
        Map<String, Case> caseInfo = new Map<String, Case>();
        
        for(Case caseObj: caseList) {
            if(caseObj.Invoice_Number_MFN__c.contains(', ')) {
                billIdsWithWildCard += getAllbillsIds(caseObj.Invoice_Number_MFN__c, caseObj.Claim__c);
                caseInfo = getCaseMap(caseInfo, caseObj, caseObj.Invoice_Number_MFN__c);
            } else {
                //billIds+='\''+ caseObj.Invoice_Number_MFN__c+'-'+caseObj.Claim__c + '\''+',';
                //caseInfo.put(caseObj.Invoice_Number_MFN__c+'-'+caseObj.Claim__c, caseObj);
                billIdsWithWildCard += '\'' + caseObj.Invoice_Number_MFN__c+ '-%25' + '\'' + ',';
                billIds += '\'' + caseObj.Invoice_Number_MFN__c+ '\'' + ',';
                caseInfo = getCaseMap(caseInfo, caseObj, caseObj.Invoice_Number_MFN__c);
            }
        }
        billIds = billIds.removeEnd(',');
        billIdsWithWildCard = billIdsWithWildCard.removeEnd(',');
        system.debug('Total Cases'+caseList.size()+' Doc Nums going for processing '+billIdsWithWildCard);
        System.debug('Wildcard: ' + billIdsWithWildCard);
        
        Map<String, Map<String, String>> invInfo = new Map<String, Map<String, String>>();
        List<String> billIdList = billIdsWithWildCard.split(',');
        for(Integer i = 0; i < billIdList.size(); i++){
            System.debug('Passing in: ' + billIdList[i] + ' into pullDataFromQBO');
            invInfo.putAll(pullDataFromQBO(billIdList[i]));   
        }
        System.debug('invInfo: ' + invInfo);
        System.debug('invInfo Size: ' + invInfo.size());
        
        Map<String, id> invoiceMap = getInvoiceInfo(billIds);
        createBillInSF(invInfo, caseInfo, invoiceMap);
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }
    
    public static string getAllBillsIds(String invMFN, String claimNum) {
        String billIds = '';
        for(string inv:invMFN.split(', ')){
            //billIds+='\''+ inv +'-'+claimNum+ '\''+',';
            billIds += '\'' + inv + '-%25' +'\''+',';
        }
        return billIds;
    }
    
    public static Map<String, Case> getCaseMap(Map<String, Case> caseInfo, Case caseObj, String invMFN) {        
        for(string inv:invMFN.split(', ')){
            //caseInfo.put(inv+'-'+caseObj.Claim__c, caseObj);
            caseInfo.put(inv,caseObj);
        }
        return caseInfo;
    }
    
    public static string getQueryUrl(String billIds) {
        return Label.QboUrl+'/query?query=SELECT%20*%20from%20Bill%20where%20docNumber%20in%20('+ billIds+')';
    }

    public static String getQueryPartial(String billIds) {
        System.debug('getQueryPartialUrl -->' + billIds);
        System.debug('QueryUrl ' + Label.QboUrl + '/query?query=SELECT%20*%20from%20Bill%20where%20docNumber%20in%20('+billIds+')');
        return Label.QboUrl + '/query?query=SELECT%20*%20from%20Bill%20where%20docNumber%20like%20'+billIds; //'12345%','12346%','12347%'
    }
    
    /**
    public static String getQueryPartialMultiUrl(String billIds){
        String finalUrl = '';
        String queryUrl = '';
        String initialUrl = Label.QboUrl + '/query?query=SELECT%20*%20from%20Bill%20where%20docNumber%20like%20';
		List<String> billIdList = billIds.split(',');
        if(billIdList.size() == 1){
            finalUrl = initialUrl + billIds;
        } else if (billIdList.size() > 1){
            for (Integer i = 0; i < billIdList.size(); i++){
                if(i == 0){
                    queryUrl = billIdList.get(i);
                }else{
                    queryUrl += '%20or%20docNumber%20like%20' + billIdList.get(i);
                }
            }
            finalUrl = initialUrl + queryUrl;
        }
        System.debug('final Url: ' + finalUrl);
        return finalUrl;
    }
	**/
    
    public static string getAccessToken() {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        return connectSettingInfos[0].access_token__c;
    }
    
    public static Map<String, Map<String, String>> pullDataFromQBO(String billIds) {
        String qUrl = getQueryPartial(billIds);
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
        if(response_Map.get('Bill')!=null){
            List<Object> billLists = (List<Object>)response_Map.get('Bill');
            system.debug('bills Came from QBO'+billLists.size());
            Map<String, Map<String, String>> billObjInfo = new Map<String, Map<String, String>>();
            
            for(Object invObj:billLists) {
                Map<String, Object> invAttributes = (Map<String, Object>)invObj;
                String billId = (String)invAttributes.get('Id');
                
                String billDocNumber = (String)invAttributes.get('DocNumber');
                if(billDocNumber.length() > 0){billDocNumber = billDocNumber.substringBefore('-');}
                
                Decimal billBal = (Decimal)invAttributes.get('Balance');
                Decimal billTotalAmt = (Decimal)invAttributes.get('TotalAmt');
                
                Map<String, String> billSubObjInfo = new Map<String, String>();
                billSubObjInfo.put(billId, getBillStatus(billBal, billTotalAmt)+'-'+billTotalAmt);
                system.debug('+Orignal doc+'+billDocNumber);  
                billObjInfo.put(billDocNumber, billSubObjInfo);

                system.debug('++'+billId);                
            }
            return billObjInfo;
        }
        return null;
    }
    
    public static string getBillStatus(Decimal billBal, Decimal billTotalAmt) {
        if(billBal==0) {
            return 'Paid';
        } else if(billTotalAmt > billBal && billBal!=0) {
            return 'Partial Paid';
        } else if (billTotalAmt == billBal){
            return 'UnPaid';
        }
        return null;
    }
    
    public static void createBillInSF(Map<String, Map<String, String>> invoiceInfo, Map<String, Case> caseInfo, Map<String, id> invoiceMap) {
        Map<String, String> invoiceInfoMap = new Map<String, String>();
        List<Qbo_bill__c> billObjs = new List<Qbo_bill__c>();
		Set<Case> caseListUp = new Set<Case>();
        List<Case> caseListUpdate = new List<Case>();
        
        
        for(String docNum:caseInfo.keySet()) {       
            system.debug('See mp-->'+docNum);
            invoiceInfoMap = invoiceInfo.get(docNum);
            System.debug('batata invoiceInfoMap for docNum: '+ docNum + ' is-- ' + invoiceInfoMap);
            Case caseObj = caseInfo.get(docNum);
            
            String qbId = null;
            String invStatus = null;
            Decimal invAmt = 0;
            
            caseObj.Bill_Executed__c = true;
            caseObj.Bill_Execute_batch__c = false;
            caseListUp.add(caseObj);
            
            for(String qId:invoiceInfoMap.KeySet()){
                system.debug('See mp-->'+invoiceInfoMap.get(qId));
                List<string> tempVal = invoiceInfoMap.get(qId).split('-');
                invStatus = tempVal[0];
                invAmt = Decimal.valueOf(tempVal[1]);
                qbId = qId;
            }
            system.debug('SF Id'+ docNum+invoiceMap.get(docNum.split('-')[0]));
            Qbo_bill__c billObj = new Qbo_bill__c(
                qb_bill_id__c = qbId,
                Name = 'Bill '+ qbId,
                Bill_Status__c = invStatus,
                Case__c = caseObj.Id,
                engineering__c = caseObj.engineering_id__c,
                Total_Amount__c = invAmt,
                invoice__c = invoiceMap.get(docNum.split('-')[0])
            );
            billObjs.add(billObj);
        }
        insert billObjs;
        for(Case caseOb:caseListUp) {
            caseListUpdate.add(caseOb);
        }
        update caseListUpdate;
    }
    
    public static Map<String, id> getInvoiceInfo(String billIds) {
        billIds = billIds.replace('\'', '');
        List<String> allBillsName = billIds.split(',');
        List<String> idOfBill = new List<String>();
        Map<String, id> invMap = new Map<String, id>();

        for(String billName:allBillsName) {
            //List<String>finalBill = billName.split('-');
            //idOfBill.add(finalBill[0]);
            idOfBill.add(billName);
        }
        
        system.debug('Id---'+idOfBill);
        for(string bill : idOfBill){
            System.debug('bill id -->' + bill);
            invoices__c[] inv = [select id,temp_invoice_name__c from invoices__c where temp_invoice_name__c = :bill];
            if(inv != null && inv.size() >0){
                invMap.put(inv[0].temp_invoice_name__c, inv[0].id);
            }
        }
        
        /**
		for(invoices__c inv:[select id,temp_invoice_name__c from invoices__c where temp_invoice_name__c in:idOfBill]) {
			invMap.put(inv.temp_invoice_name__c, inv.id);
		}  	
		**/

        return invMap;
    }
}