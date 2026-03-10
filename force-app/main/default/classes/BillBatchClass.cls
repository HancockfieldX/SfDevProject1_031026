global class BillBatchClass implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, claim__c, Claim_Number__c, Invoice_Number_MFN__c, Managed_Repair_Network__c, Engineering_id__c, Service_Provider_Billing__c,RecordTypeId from case where Invoice_Number_MFN__c!=null and Bill_Execute_batch__c=true';
        return  Database.getQueryLocator(query);
    }
    
    /*
* Review all the data how Bill ids are stored in case
* Refresh the token manually first
* Service provider must be filled in
*/
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        String billIds = '';
        String billIdsWithWildCard = '';
        Map<String, Case> caseInfo = new Map<String, Case>();
        Case currentCase = caseList[0];
        for (Case caseObj : caseList) {
            if (caseObj.Invoice_Number_MFN__c.contains(',')) {
                billIdsWithWildCard += getAllBillsIdsWithWildCards(caseObj.Invoice_Number_MFN__c, caseObj.Claim__c);
                billIds += getAllbillsIds(caseObj.Invoice_Number_MFN__c, caseObj.Claim__c);
                caseInfo = getCaseMap(caseInfo, caseObj, caseObj.Invoice_Number_MFN__c);
            } else {
                billIdsWithWildCard += '\'' + caseObj.Invoice_Number_MFN__c+ '-%25' + '\'' + ',';
                billIds += '\'' + caseObj.Invoice_Number_MFN__c+ '\'' + ',';
                caseInfo = getCaseMap(caseInfo, caseObj, caseObj.Invoice_Number_MFN__c);
            }
        }
        
        billIds = billIds.removeEnd(',');
        billIdsWithWildCard = billIdsWithWildCard.removeEnd(',');
        
        System.debug('billIds'+billIds);
        System.debug('billIdsWithWildCard'+billIdsWithWildCard);
        Map<String, Map<String, String>> billInfoMap = new Map<String, Map<String, String>>();
        List<String> billIdList = billIdsWithWildCard.split(',');
        
        for (Integer i = 0; i < billIdList.size(); i++) {
            Map<String, Map<String, String>> billDataMap = pullDataFromQBO(billIdList[i]);
            
            if (billDataMap != null) {
                billInfoMap.putAll(billDataMap);  
            }
            System.debug('billDataMap'+billDataMap);
        }
        System.debug('billInfoMap'+billInfoMap);
        Map<String, id> invoiceMap = getInvoiceInfo(billIds);
        createBillInSF(billInfoMap, caseInfo, invoiceMap,currentCase);
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }
    
    public static string getAllBillsIdsWithWildCards(String invMFN, String claimNum) {
        String billIds = '';
        for(String inv : invMFN.split(', ')){
            //%25 is a wildcard in url query, used for partial like search
            billIds += '\'' + inv + '-%25' + '\''+',';
        }
        
        return billIds;
    }
    
    public static string getAllBillsIds(String invMFN, String claimNum) {
        String billIds = '';
        for (string inv:invMFN.split(', ')) {
            //%25 is a wildcard in url query, used for partial like search
            billIds += '\'' + inv + '\''+',';
        }
        
        return billIds;
    }
    
    public static Map<String, Case> getCaseMap(Map<String, Case> caseInfo, Case caseObj, String invMFN) {        
        for (string inv:invMFN.split(', ')) {
            caseInfo.put(inv,caseObj);
        }
        
        return caseInfo;
    }
    
    public static String getQueryPartialUrl(String billIds) {
        //'12345%','12346%','12347%'
        return Label.QboUrl + '/query?query=SELECT%20*%20from%20Bill%20where%20docNumber%20like%20'+billIds;
    }
    
    public static string getAccessToken() {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        
        return connectSettingInfos[0].access_token__c;
    }
    
    /*
* @Name - doRefreshAccessToken
* @Param - None
* @Description - to get the Refresh Token and other Information after access token expires
* @ReturnType - Quickbooks_Connect__c
*/
    public static String getQboToken(String refreshToken)
    {
        String encodedString = EncodingUtil.base64Encode(Blob.valueOf(Label.client_Id+':'+Label.consumer_Secret));
        String endPoint = 'https://oauth.platform.intuit.com/oauth2/v1/tokens/bearer';        
        String requestBody = 'grant_type=refresh_token&refresh_token='+refreshToken;
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Host', 'oauth.platform.intuit.com');
        httpReq.setHeader('Accept', 'application/json');
        httpReq.setHeader('Authorization' , 'Basic '+encodedString);
        httpReq.setHeader('Cache-Control', 'no-cache');
        httpReq.setHeader('Content-Type' , 'application/x-www-form-urlencoded');
        httpReq.setBody(requestBody);        
        httpRes= http.send(httpReq);
        System.debug('getBody'+httpRes.getBody());  
        if(httpRes.getStatusCode() == 200)
        {
            System.debug(httpRes.getBody());            
            Map<String, Object> response =  (Map<String, Object>) JSON.deserializeUntyped(httpRes.getBody()); 
            return (String)response.get('access_token');          
        }
        return null;
    }
    
    public static Map<String, Map<String, String>> pullDataFromQBO(String billIds) {
        String endpoint = getQueryPartialUrl(billIds);
        String accessToken = getAccessToken();
        
        System.debug('endpoint'+endpoint);
        HttpRequest httpReq = new HttpRequest();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endpoint);
        httpReq.setHeader('Authorization' , 'Bearer ' + accessToken);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        
        Http http = new Http();
        HttpResponse httpRes = new HttpResponse();
        // Send the callout request to Quickbooks
        httpRes = http.send(httpReq);
        System.debug('httpRes'+httpRes.getBody());
        if (httpRes.getStatusCode() == 200) {
            return processResponse(httpRes.getBody());
        } else if (httpRes.getStatusCode() == 401) {             
            system.debug('---UNAUTHORIZED ENDPOINT---');
            return null;
        } 
        
        return null;
    }
    
    private static Map<String, Map<String, String>> processResponse(String respBody) {
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('QueryResponse');
        
        if (response_Map.get('Bill') != null) {
            List<Object> billLists = (List<Object>)response_Map.get('Bill');
            Map<String, Map<String, String>> billObjInfo = new Map<String, Map<String, String>>();
            
            for (Object invObj : billLists) {
                Map<String, Object> invAttributes = (Map<String, Object>)invObj;
                String billId = (String)invAttributes.get('Id');
                String billDocNumber = (String)invAttributes.get('DocNumber');
                Decimal billBal = (Decimal)invAttributes.get('Balance');
                Decimal billTotalAmt = (Decimal)invAttributes.get('TotalAmt');
                Date billPaymentDate = getLastBillPaymentDate(invAttributes);
                Double fee=0;
                if( invAttributes.keySet().contains('Line') )
                {
                    list<Object> items = (list<Object>) invAttributes.get('Line');
                    for(Object obj:items)
                    {
                        Map<String,Object> item = (Map<String,Object>) obj;
                        Double amount = Double.valueOf(item.get('Amount'));
                        if( amount < 0 )
                        {
                            fee = fee + amount;
                        }
                    }
                }
                
               
                
                Map<String, String> billSubObjInfo = new Map<String, String>();
                billSubObjInfo.put(billId, getBillStatus(billBal, billTotalAmt) + 'ApexStringSaperator' + billTotalAmt + 'ApexStringSaperator' + billBal+'ApexStringSaperator'+fee+'ApexStringSaperator'+billDocNumber+'ApexStringSaperator'+billPaymentDate);
                billObjInfo.put(billId, billSubObjInfo);
            }
            System.debug('billObjInfo'+billObjInfo);
            return billObjInfo;
        }
        
        return null;
    }
    
    private static string getBillStatus(Decimal billBal, Decimal billTotalAmt) {
        
        if(billTotalAmt==0) {
           return 'Void'; 
        }
        else if (billBal==0) {
            return 'Paid';
        } else if (billTotalAmt > billBal && billBal!=0) {
            return 'Partial Paid';
        } else if (billTotalAmt == billBal){
            return 'UnPaid';
        }
        return null;
    }
    
    private static void createBillInSF(
        Map<String, Map<String, String>> billInfoMap, 
        Map<String, Case> caseInfo, 
        Map<String, id> invoiceMap,Case caseObj 
    ) {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        Map<String, String> billDataMap = new Map<String, String>();
        List<Qbo_bill__c> billObjs = new List<Qbo_bill__c>();
        Set<Case> caseListUp = new Set<Case>();
        
        for (String quickbookId : billInfoMap.keySet()) {   
            String docNum = '';
            billDataMap = billInfoMap.get(quickbookId);
            System.debug('quickbookId'+quickbookId);
            System.debug('billDataMap'+billDataMap);
            
            if (billDataMap != null) {
                String qbId = null;
                String billStatus = null;
                String invoicetemp = null;
                Decimal billTotalAmount = 0;
                Decimal billBalance = 0;
                Double fee = 0;
                Date lastPaymentDate;
                
                caseObj.Bill_Executed__c = true;
                caseObj.Bill_Execute_batch__c = false;
                caseListUp.add(caseObj);
                
                for (String qId : billDataMap.KeySet()) {
                    List<string> tempVal = billDataMap.get(qId).split('ApexStringSaperator');
                    System.debug('tempVal'+tempVal);
                    billStatus = tempVal[0];
                    billTotalAmount = Decimal.valueOf(tempVal[1]);
                    billBalance = Decimal.valueOf(tempVal[2]);
                    fee = Double.valueOf(tempVal[3]);
                    docNum = String.valueOf(tempVal[4]);
                    if(tempVal[5]!= null && tempVal[5]!= '' && tempVal[5]!= 'null') { 
                        lastPaymentDate = Date.valueOf(tempVal[5]);
                    }
                    
                    qbId = qId;
                }
                if( docNum!=null && docNum.contains('-') ) {
                    list<String> docs = docNum.split('-');
                    if( docs.size()> 0) {
                        invoicetemp =  docs[0];
                    }
                }
                //check if bill exists and update it
                Qbo_bill__c[] existingBills = [
                    SELECT 
                    qb_bill_id__c, 
                    Name, 
                    Bill_Status__c, 
                    Managed_Repair_Network__c, 
                    Engineering__c, 
                    invoice__c,
                    Bill_total__c, 
                    Case__c 
                    FROM Qbo_bill__c 
                    WHERE 
                    qb_bill_id__c = :qbId 
                    AND Case__c = :caseObj.Id
                ];
                
                System.debug('existingBills'+existingBills);
                if(existingBills.size() > 0) {
                    //update the exisitng bill
                    for (Qbo_bill__c billObj : existingBills) {
                        billObj.Name =  docNum;
                        billObj.Bill_Status__c = billStatus;
                        billObj.invoice__c = invoiceMap.get(invoicetemp);
                        billObj.Total_Amount__c = billTotalAmount - fee;
                        billObj.Fee__c = fee;
                        billObj.Bill_total__c = billTotalAmount;
                        billObj.Balance__c = billBalance;
                        billObj.Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c;
                        billObj.Engineering__c = caseObj.Engineering_Id__c; 
                        if(lastPaymentDate != null) {
                            billObj.Last_Bill_Payment_Date__c = lastPaymentDate;
                        }
                        
                        
                        billObjs.add(billObj);
                    }
                } else {
                    //create a new bill
                    Qbo_bill__c billObj = new Qbo_bill__c(
                        Name =  docNum,
                        qb_bill_id__c = qbId,
                        Bill_Status__c = billStatus,
                        Case__c = caseObj.Id,
                        Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c,
                        Engineering__c = caseObj.Engineering_Id__c,
                        Total_Amount__c = billTotalAmount - fee,
                        Bill_total__c = billTotalAmount, 
                        Balance__c = billBalance,
                        Fee__c = fee,
                        invoice__c = invoiceMap.get(invoicetemp)
                    );
                    if(lastPaymentDate != null) {
                            billObj.Last_Bill_Payment_Date__c = lastPaymentDate;
                        }
                    
                    System.debug('billObjs'+billObjs.size());
                    billObjs.add(billObj);
                }
            }
        }
        
        upsert billObjs;
        
        List<Case> caseListUpdate = new List<Case>();
        for (Case caseOb : caseListUp) {
            caseListUpdate.add(caseOb);
        }
        update caseListUpdate;
    }
    
    public static Map<String, id> getInvoiceInfo(String billIds) {
        billIds = billIds.replace('\'', '');
        List<String> allBillsName = billIds.split(',');
        Map<String, id> invMap = new Map<String, id>();
        
        for(String invId : allBillsName) {
            List<Invoices__c> invoiceList =  [select id,temp_invoice_name__c from invoices__c where temp_invoice_name__c = :invId];
            if(invoiceList.size()>0){
                for(Invoices__c inv : invoiceList){
                    invMap.put(inv.temp_invoice_name__c, inv.id);
                }
            }
        }
        return invMap;
    }
    
    public static Date getLastBillPaymentDate(Map<String, Object> billMap){
        List<Object> billLinkedTxn = (List<Object>) billMap.get('LinkedTxn');
        if(billLinkedTxn != null){
            Map<String,Object> objMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(billLinkedTxn[0]));
            String billPaymentId = (String) objMap.get('TxnId');
            Map<String, Object> billPaymentMap = getBillPaymentObjectFromQbo(billPaymentId);
            if(billPaymentMap != null){
                Date billPaymentDate = setStringToDateFormat((String) billPaymentMap.get('TxnDate'));
                return billPaymentDate; 
            }
        }
        return null;
    }
    
    public static Map<String, Object> getBillPaymentObjectFromQbo(String billPaymentId) {
        String endPoint = generateBillPaymentEndpointUrl(billPaymentId);
        String accessToken = getAccessToken();
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+ accessToken);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);
        
        httpRes = http.send(httpReq);
        if(httpRes.getStatusCode() == 200){
            system.debug('final res--> '+ httpRes.getBody());
            Map<String, Object> responseMap = parseBillPaymentModule(httpRes.getBody());
            System.debug('Response Map:: ' + responseMap);
            return responseMap;
        }else if(httpRes.getStatusCode() == 401) {             
            system.debug('---UNAUTHORIZED ENDPOINT---');
            return null;
        }
        return null;
    }
    public static Map<String,Object> parseBillPaymentModule(String respBody) {
        Map<String,Object> responseMap = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        Object queryResponse = (Object) responseMap.get('QueryResponse');
        Map<String,Object> queryResponseMap = (Map<String,Object>)queryResponse;
        System.debug(queryResponse);
        
        List<Object> billPayment = (List<Object>) queryResponseMap.get('BillPayment');
        
        if( billPayment != null && billPayment.size()>0 ) {
           Map<String,Object>  billPaymentMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(billPayment[0]));
            return billPaymentMap;
        }
        else
        {
            return null;
        }
        
    }
    
     public static String generateBillPaymentEndpointUrl(String id){
        String str = '\''+id + '\'';
        return Label.QboUrl+'/query?query=select%20*%20from%20billpayment%20where%20Id%20=%20'+str;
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