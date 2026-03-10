global class BillPaymentBatchScript implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, QB_Bill_ID__c, run_script__c from QBO_Bill__c where run_script__c = True'; //1234, 1234
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<QBO_Bill__c> billList) {
        Boolean updateBillStatus = false;
        String billId = '';
        QBO_Bill__c billToUpdate;
        Map<String, QBO_Bill__c> billInfo = new Map<String, QBO_Bill__c>();
        
        for(QBO_Bill__c billObj: billList) {
            if(billObj.QB_Bill_ID__c != null && billObj.QB_Bill_ID__c != '') {
                //Prepare an IN query to query the bill payment objects (Looks Like this "145","154","160")
                billToUpdate = billObj;
                billId += '\'' + billObj.QB_Bill_ID__c + '\'' + ',';
            }
        }
        billId = billId.removeEnd(',');
        system.debug('Bill Ids:: ' + billId);
        if(updateBillStatus){
            //Map<String, Object> billMap = getBillDataFromQuickbooks(billId);
            //updateSFBillObject(billToUpdate, billMap);
            //System.debug(billMap);
        }else{
            Map<String, String> billPaymentsMappedList = getQuickBookObject(billId);
            System.debug(billPaymentsMappedList);
            createBillPayments(billPaymentsMappedList);         
        }
        
    }
    /*
    public static void updateSFBillObject(QBO_Bill__c billToUpdate, Map<String, Object> billMap){
        Decimal balance = (Decimal) billMap.get('Balance');
        Decimal totalAmount = (Decimal) billMap.get('TotalAmt');
        system.debug(balance);
        
        Date billPaymentDate = getLastBillPaymentDate(billMap);
   
        billToUpdate.Balance__c = balance;
        if(balance == 0){
            billToUpdate.Bill_Status__c = 'Paid';
            billToUpdate.Last_Bill_Payment_Date__c = billPaymentDate;
        }else if(totalAmount == balance){
            billToUpdate.Bill_Status__c = 'UnPaid';
        }else if(balance > 0 && totalAmount != balance){
            billToUpdate.Bill_Status__c = 'Partially Paid';
            billToUpdate.Last_Bill_Payment_Date__c = billPaymentDate;            
        }
		billToUpdate.Run_Script__c = false;
		update billToUpdate;        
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
    */
    
    public static void createBillPayments(Map<String, String> billPaymentsMappedList){
        List<Bill_Payment__c> billPaymentList = new List<Bill_Payment__c>();
        for(String billId: billPaymentsMappedList.keySet()){
            String billPaymentId = billPaymentsMappedList.get(billId);
            System.debug(billPaymentId);
            Map<String, Object> billPaymentMap = getBillPaymentObjectFromQbo(billPaymentId);
            System.debug('Bill Payment Map:: ' + billPaymentMap);
            Decimal billAmount = mapBillAmountsFromBillPayment(billId, billPaymentMap);
            List<Bill_Payment__c> billPaymentObjects = createBillPaymentObject(billPaymentMap, billId, billAmount);
            billPaymentList.addAll(billPaymentObjects);
        }
        system.debug('bill payment list size:: ' + billPaymentList.size());
        insert billPaymentList;
    }
	
    public static List<Bill_Payment__c> createBillPaymentObject(Map<String, Object> billPaymentMap, String billId, Decimal billAmount){
        System.debug(billPaymentMap);
        String id = (String) billPaymentMap.get('Id');
        String txnDate = (String) billPaymentMap.get('TxnDate');
        String payType = (String) billPaymentMap.get('PayType');
        String billPaymentNote = (String) billPaymentMap.get('PrivateNote');
        
        Object vendorRef = (Object) billPaymentMap.get('VendorRef');
        Map<String, Object> vendorRefAttributes = (Map<String, Object>) vendorRef;
        String vendorName = (String) vendorRefAttributes.get('name');
        
        QBO_Bill__c[] sfBills = [SELECT Id, QB_Bill_ID__c  FROM QBO_Bill__c WHERE QB_Bill_ID__c = :billId];
        Bill_Payment__c[] billpaymentCheck = [SELECT Id, QBO_Bill__c, Bill_Payment_ID__c FROM BILL_PAYMENT__c WHERE Bill_Payment_ID__c = :id];

        Boolean runCheck = true;
        if(billpaymentCheck.size() > 0){
            if(billpaymentCheck[0].QBO_Bill__r.Id == sfBills[0].Id){
                system.debug('Bill Payment Already Exists! -- Skipping');
                sfBills[0].Run_Script__c = false;
                runCheck = false;
                update sfBills[0];
            }
        }

        List<Bill_Payment__c> billPaymentsList = new List<Bill_Payment__c>();
        if(sfBills.size() > 0 && runCheck){
                for(QBO_Bill__c sfBill : sfBills){
                    Bill_Payment__c billPayment = new Bill_Payment__c();
                    billPayment.Bill_Payment_ID__c = id;
                    billPayment.QBO_Bill__c = sfBill.Id;
                    billPayment.Payment_Date__c = setStringToDateFormat(txnDate);
                    billPayment.Vendor_Name__c = vendorName;
                    billPayment.Payment_Type__c = payType;
                    billPayment.Bill_Payment_Note__c = billPaymentNote;
                    billPayment.Name = id;
            
                    if(billAmount != null){
                        billPayment.Bill_Payment_Amount__c = billAmount;
                    }
                    billPaymentsList.add(billPayment);
                    sfBill.Run_Script__c = false;
                    update sfBill;
                }
        }
        return billPaymentsList;
    }
    
    public static Map<String, String> getQuickBookObject(String billId) {
        String endPoint = generateEndpointUrl(billId);
        system.debug('endpoint:: ' + endpoint);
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
            Map<String, String> responseMap = parseModule(httpRes.getBody());
            System.debug('Response Map:: ' + responseMap);
            return responseMap;
        }else if(httpRes.getStatusCode() == 401) {             
            system.debug('---UNAUTHORIZED ENDPOINT---');
            return null;
        }
        return null;
    }
    /*
    public static Map<String, Object> getBillDataFromQuickbooks(String billIds) {
        String endPoint = generateEndpointUrl(billIds);
        system.debug('endpoint:: ' + endpoint);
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
            Map<String, Object> responseMap = parseBillObject(httpRes.getBody());
            System.debug('Response Map:: ' + responseMap);
            return responseMap;
        }else if(httpRes.getStatusCode() == 401) {             
            system.debug('---UNAUTHORIZED ENDPOINT---');
            return null;
        }
        return null;
    }
    */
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
        Map<String,Object> billPaymentMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(billPayment[0]));
       
        return billPaymentMap;
    }
    

    public static Decimal mapBillAmountsFromBillPayment(String billId, Map<String,Object> billPaymentMap){
        Map<String, Decimal> billToAmount = new Map<String,Decimal>();
        List<Object> lineData = (List<Object>) billPaymentMap.get('Line');
        System.debug(lineData);
        for (Object ld : lineData){
            Map<String,Object> tempMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(ld));
            system.debug('batataX: ' + tempMap);
            Decimal billAmount = (Decimal) tempMap.get('Amount');
            System.debug('Amount:: ' + billAmount);
        
            List<Object> linkedTxnObj = (List<Object>) tempMap.get('LinkedTxn');
            Map<String, Object> linkedTxnMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(linkedTxnObj[0]));
            String tempBillId = (String) linkedTxnMap.get('TxnId');
            System.debug('billId:: ' + tempBillId);

            billToAmount.put(tempBillId, billAmount);
        }
        system.debug(billToAmount.get(billId));
        return billToAmount.get(billId);
    }
    
    /** 
    public static Map<String,Object> parseBillObject(String respBody) {
        Map<String,Object> responseMap = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        Object queryResponse = (Object) responseMap.get('QueryResponse');
        Map<String,Object> queryResponseMap = (Map<String,Object>)queryResponse;
        System.debug(queryResponse);
        
        List<Object> bill = (List<Object>) queryResponseMap.get('Bill');
        Map<String,Object> billMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(bill[0]));
        
        return billMap;
    }
    */
    public static String generateBillPaymentEndpointUrl(String id){
        String str = '\''+id + '\'';
        return Label.QboUrl+'/query?query=select%20*%20from%20billpayment%20where%20Id%20=%20'+str;
    }

    
    public static String generateEndpointUrl(String billIds){
        return Label.QboUrl+'/query?query=select%20*%20from%20bill%20where%20Id%20in%20(' + billIds + ')';
    }
    
    public static Map<String, String> parseModule(String respBody) {
        system.debug(respBody);
        
        Map<String,Object> responseMap = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        
        Object queryResponse = (Object) responseMap.get('QueryResponse');
        Map<String,Object> queryResponseMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(queryResponse));
        System.debug(queryResponseMap);
        
        List<Object> billList = (List<Object>) queryResponseMap.get('Bill');
        Map<String,Object> billMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(billList[0]));
        system.debug('Bill Map:: ' + billMap);
        
        String billId = (String) billMap.get('Id');
        
        List<Object> myMapObjects = (List<Object>) billMap.get('LinkedTxn');
        Map<String, String> billtoBillPaymentMap = new Map<String, String>();
        
        for (Object obj : myMapObjects) {
            system.debug('obj:: ' + obj);
            Map<String,Object> objMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(obj));
            system.debug('bill Payment Id::' + (String)objMap.get('TxnId'));
            
            billtoBillPaymentMap.put(billId, (String)objMap.get('TxnId'));
        }        
        return billtoBillPaymentMap;
    }
    
    public static string getAccessToken() {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        return connectSettingInfos[0].access_token__c;
    }
    
    public static Date setStringToDateFormat(String myDate) {
        myDate = myDate.replace('/', '-');
        String[] myDateOnly = myDate.split('-');
        Integer myIntDate = integer.valueOf(myDateOnly[2]);
        Integer myIntMonth = integer.valueOf(myDateOnly[1]);
        Integer myIntYear = integer.valueOf(myDateOnly[0]);
        return Date.newInstance(myIntYear, myIntMonth, myIntDate);
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }    
}