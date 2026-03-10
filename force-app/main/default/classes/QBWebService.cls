@RestResource(urlMapping='/QBWebService/*')
global class QBWebService {
    public static string BILL_LABEL = 'BILL';
    public static string PAYMENT_LABEL = 'Payment';
    public static string INVOICE_LABEL = 'Invoice';
    public static string BILL_PAYMENT_LABEL = 'BillPayment'; 
    public static string UPDATE_LABEL = 'Update';
    public static string VOID_LABEL = 'Void';
    
    @HttpPost
    global static void doPost() {
        RestRequest request = RestContext.request;
        Map<String, Object> params = (Map<String, Object>)JSON.deserializeUntyped(request.requestbody.tostring());
        System.debug('request=>'+request.requestbody.tostring());
        List<Map<String, Object>> myMaps = new List<Map<String, Object>>();
        System.debug('myMaps=>'+myMaps);
        List<Map<String, Object>> myMapsSubList = new List<Map<String, Object>>();
        
        String body = request.requestbody.tostring();
        Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'QBWebService';
        history.API_Request__c = body;
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try{
        for(String fieldName : params.keySet()) {
            List<Object> myMapObjects = (List<Object>) params.get(fieldname);
            for (Object obj : myMapObjects) {
                myMaps.add((Map<String, Object>)obj);              
            }
            /**/
            Map<String, Object> mp = myMaps[0];
            System.debug('mp=>'+mp);
            if(mp.get('dataChangeEvent')!=null){
                Map<String, Object> myMapSubObjects = (Map<String, Object>) mp.get('dataChangeEvent');
                List<Object> myMapObjList = new List<Object>();
                for (String obj : myMapSubObjects.keySet()) {
                    myMapObjList = (List<Object>) myMapSubObjects.get(obj);
                }                
                
                for (Object obj : myMapObjList) {
                    myMapsSubList.add((Map<String, Object>)obj);
                }
                Map<String, Object> subMp = myMapsSubList[0];
                System.debug('subMp=>'+subMp);
                System.debug('operation=>'+subMp.get('operation'));
                List<Quickbooks_Connect__c> tokenInfo = qboServiceHelper.getToken();
                history.Request_Name__c = String.valueOf( subMp.get('operation') );
                reqId = String.valueOf( subMp.get('id') );
                if(subMp.get('operation')==VOID_LABEL && subMp.get('name')==INVOICE_LABEL){
                    qboServiceHelper.updateCaseInfo((String)subMp.get('id'), 'invoice', VOID_LABEL);
                    
                    //Used to void bills when the total ammount is set to 0
                } 
                else if(subMp.get('operation')==UPDATE_LABEL && subMp.get('name')==BILL_LABEL){
                    String status = qboServiceHelper.getQboInfo((String)subMp.get('id'), 'bill', tokenInfo);
                    list<String> billIds = new list<String>();
                    billIds.add((String)subMp.get('id'));
                    QBWebService.updateBillAmt(billIds, tokenInfo );
                    if(qboServiceHelper.getBillBalance() == 0){
                        qboServiceHelper.voidBill((String)subMp.get('id'));
                    }
                    
                }
                else if(subMp.get('operation')=='Create' && subMp.get('name')==PAYMENT_LABEL){
                    //--Invoice Payment--
                    String invoicesPaid = qboServiceHelper.getQboInfo((String)subMp.get('id'), 'payment', tokenInfo);
                    if( invoicesPaid != null && invoicesPaid!= '' ) {
                        list<String> invoiceList = invoicesPaid.split(',');
                        if(invoiceList.size()>20) {
                            Database.executeBatch(new QBPaymentBatch((String)subMp.get('id'),'payment'), 20);
                        }
                        else {
                            Map<String,Object> invoicePaymentObjectMap = qboServiceHelper.getInvoicePaymentMap();         
                            Map<String,String> invoiceStatusMap = new Map<String,String>(); 
                            Map<String,List<Case>> invoiceCaseListMap = new Map<String, List<Case>>();   
                            
                            if(invoicesPaid != null){
                                
                                list<Case> casesToUpdate = new list<Case>();
                                invoiceStatusMap = getInvoiceStatusMap(invoicesPaid.split(','),tokenInfo);
                                casesToUpdate = qboServiceHelper.getLinkedCasesInvoice(invoicesPaid.split(','));
                                System.debug('invoiceStatusMap'+invoiceStatusMap);
                                //Update last payment date, total amount paid, invoice status and case status
                                if(!invoiceStatusMap.isEmpty()){
                                    QBWebService.updateInvoiceAmt(invoicesPaid.split(','),tokenInfo,'invoicePaid');
                                    
                                    qboServiceHelper.updateCaseStatus('payment',casesToUpdate);
                                    
                                }
                            }
                            
                            //update token
                            //update tokenInfo;
                            
                            
                        }
                    }
                    
                    
                } 
                else if(subMp.get('operation')=='Create' && subMp.get('name')==BILL_PAYMENT_LABEL){
                    //--Bill Payment--
                    String billsPaid = qboServiceHelper.getQboInfo((String)subMp.get('id'), 'billpayment', tokenInfo);
                    System.debug('billsPaid'+billsPaid);
                    if( billsPaid != null && billsPaid!= '' ) {
                        list<String> billList = billsPaid.split(',');
                        if(billList.size()>20){
                            Database.executeBatch(new QBPaymentBatch((String)subMp.get('id'),'billpayment'), 20);
                        }
                        else {
                            Map<String,Object> billPaymentObjectMap = qboServiceHelper.getBillPaymentMap();
                            Map<String,String> billStatusMap = new Map<String,String>(); 
                            Map<String,List<Case>> billCaseListMap = new Map<String, List<Case>>();   
                            
                            if(billsPaid != null){
                                
                                list<String> billIds = new list<String>();
                                list<Case> casesToUpdate = new list<Case>();
                                for(String billId : billsPaid.split(',')){
                                    String status = qboServiceHelper.getQboInfo(billId, 'bill', tokenInfo);                        
                                    billStatusMap.put(billId, status);
                                    if(billId != null && billId != ''){
                                        //get the case linked to the invoice to update status of the case
                                        billIds.add(billId);
                                    }
                                    
                                }
                                casesToUpdate =  qboServiceHelper.getLinkedCasesBill( billIds);
                                System.debug('billStatusMap'+billStatusMap);
                                //Create the bill payments, update the bill status and the case status
                                if(!billStatusMap.isEmpty()){
                                    QBWebService.updateBillAmt(billIds, tokenInfo );
                                    //Retrieve Bill Payment Object and then create it
                                    if(billIds != null  && billPaymentObjectMap != null && !billPaymentObjectMap.isEmpty())
                                    {
                                System.debug('billPaymentObjectMap'+billPaymentObjectMap);
                                        qboServiceHelper.createBillPaymentObject(billIds, billPaymentObjectMap);
                                    }
                                    //qboServiceHelper.updateBillInfo(billIds, billStatusMap); 
                                    //check and update the status of each case to change status to closed
                                    //update status of the bill
                                    
                                    //updateBillStatus(billStatusMap);
                                    qboServiceHelper.updateCaseStatus('billpayment', casesToUpdate);
                                    
                                }
                            }
                            
                            //Update the access token
                            //update tokenInfo;
                            
                            
                        }
                    }
                    
                    
                    
                }   
                else if(subMp.get('operation')== UPDATE_LABEL && subMp.get('name')==INVOICE_LABEL)
                {
                    list<String> invIds = new list<String>();
                    invIds.add((String)subMp.get('id'));
                    QBWebService.updateInvoiceAmt(invIds,tokenInfo,'invoiceUpdate');
                }
                
            }
        }
        }
        catch( Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            ReqStatus = 'Error';      
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
        }
		history.Request_Id__c = reqId;
        history.Status__c = ReqStatus;
        history.API_Response__c = historyResponse;
        insert history;
        
    }
    
    public static void updateInvoiceAmt(list<String> invIds,List<Quickbooks_Connect__c> tokenInfo,String eventType)
    {
        String response = QBWebService.getQBOdatainBulk(invIds,'invoice',tokenInfo);
        
        if(response != null && response!='')
        {
            list<Invoices__c> invoicesToUpdate = new list<Invoices__c>();
            Map<String,Invoices__c> mapOfInvoices = new Map<String,Invoices__c>();
            list<Invoices__c> sfInvoices = [select id, Last_Payment_Date__c, Amount_Paid__c, Amount__c, QB_Invoice_Id__c from Invoices__c 
                                       where QB_Invoice_Id__c  in :invIds];
            for(Invoices__c invoice : sfInvoices)
            {
                mapOfInvoices.put(invoice.QB_Invoice_Id__c,invoice);
            }
            Map<String,Object> mapOfInvoice = (Map<String,Object>) JSON.deserializeUntyped(response);
            if(mapOfInvoice.keySet().contains('QueryResponse'))
            {
                Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfInvoice.get('QueryResponse');
                list<Object> invoices = (list<Object>) mapOfQueryResponse.get('Invoice');
                if( invoices.size()>0 )
                {
                    for(Object invoiceObj :invoices )
                    {
                        Map<String,Object> invoice = (Map<String,Object>)invoiceObj; 
                        if(invoice.keySet().contains('TotalAmt'))
                        {
                            String invId = String.valueOf(invoice.get('Id'));
                            Double total = Double.valueOf( invoice.get('TotalAmt') );
                            Double Balance = Double.valueOf( invoice.get('Balance') );
                            if( mapOfInvoices.keySet().contains(invId) )
                            {
                                Invoices__c inv  = mapOfInvoices.get(invId);
                                
                                inv.Amount__c = total;
                                inv.Amount_Paid__c = total - Balance;
                                if( eventType == 'invoicePaid' ) {
                                    DateTime currentTime = DateTime.now().addHours(-5);
                                    System.debug('now=>'+DateTime.now());
                                    System.debug('currentTime=>'+currentTime);
                                    inv.Last_Payment_Date__c = date.newInstance(currentTime.year(),currentTime.month(),currentTime.day());
                                    
                                    System.debug('Last_Payment_Date__c=>'+inv.Last_Payment_Date__c);
                                }
                                if(total==0) {   inv.Invoice_Status__c = 'Void';  }
                                else if(Balance == 0){   inv.Invoice_Status__c = 'Paid';
                                } else if(Balance > 0 && total != Balance){ inv.Invoice_Status__c =  'Partial Paid';
                                } else if( total == Balance){  inv.Invoice_Status__c =  'Not Paid';
                                }
                                invoicesToUpdate.add(inv);
                               
                            }
                        }
                    }
                    
                    if( invoicesToUpdate.size() > 0 ) {   update invoicesToUpdate;
                    }
                    
                    
                }
                
            }
        }
    }
    
    public static void updateBillAmt(list<String> billIds,List<Quickbooks_Connect__c> tokenInfo)
    {
        String response = QBWebService.getQBOdatainBulk(billIds,'bill',tokenInfo);
        if(response != null && response!='')
        {
            list<QBO_Bill__c> billstoUpdate = new list<QBO_Bill__c>();
            Map<String,QBO_Bill__c> mapOfbills = new Map<String,QBO_Bill__c>();
            list<QBO_Bill__c> bills = [SELECT Id, Name, Bill_Total__c,Fee__c, QB_Bill_ID__c, Total_Amount__c, Balance__c FROM QBO_Bill__c
                                       WHERE QB_Bill_ID__c in :billIds];
            for(QBO_Bill__c bill : bills)
            {
                mapOfbills.put(bill.QB_Bill_ID__c,bill);
            }
            Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(response);
            if(mapOfQuery.keySet().contains('QueryResponse'))
            {
                Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                list<Object> billList = (list<Object>) mapOfQueryResponse.get('Bill');
                for(Object billObj :billList )
                {
                    if( billList.size()>0 )
                    {
                        Map<String,Object> mapOfBill = (Map<String,Object>)billObj;
                        Double Balance;Double TotalAmt;Double fee=0;
                        String billId = String.valueOf(mapOfBill.get('Id') );
                        if( mapOfBill.keySet().contains('Balance') )
                        {
                            Balance = Double.valueOf(mapOfBill.get('Balance') );
                        }
                        if( mapOfBill.keySet().contains('TotalAmt') )
                        {
                            TotalAmt = Double.valueOf(mapOfBill.get('TotalAmt') );
                        }
                        if( mapOfBill.keySet().contains('Line') )
                        {
                            list<Object> items = (list<Object>) mapOfBill.get('Line');
                            for(Object obj:items)
                            {
                                Map<String,Object> item = (Map<String,Object>) obj;
                                Double amount = Double.valueOf(item.get('Amount'));
                                if( amount < 0 )  {  fee = fee + amount;
                                }
                            }
                        }
                        
                        if( mapOfbills.keySet().contains(billId) )
                        {
                            QBO_Bill__c bill = mapOfbills.get(billId);
                            bill.Bill_Total__c = TotalAmt;
                            bill.Balance__c = Balance;
                            bill.Fee__c = fee;
                            bill.Total_Amount__c = TotalAmt - fee;
                            if(TotalAmt==0) {
                              bill.Bill_Status__c = 'Void';  
                            }
                            else if( Balance > 0 && Balance <  TotalAmt )
                            {
                                bill.Bill_Status__c = 'Partial Paid';
                            }
                            else if( Balance == 0 ) {        bill.Bill_Status__c = 'Paid';
                            }
                            else { bill.Bill_Status__c = 'UnPaid';
                            }
                            billstoUpdate.add(bill);
                        }
                    } 
                }
                
            }
            if(billstoUpdate.size()>0) {
                update billstoUpdate;
            }
            
            
        }
    }
    
    public static String getQBOdata(String invId,String objName,List<Quickbooks_Connect__c> tokenInfo)
    {
        String queryId = '\'' + invId + '\'';
        String endPoint = Label.QboUrl + '/query?query=select%20*%20from%20'+objName+'%20where%20Id%20=%20'+queryId;
        String response = '';
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+tokenInfo[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);
        httpRes = http.send(httpReq);
        if(httpRes.getStatusCode() == 200){
            response =String.valueOf(httpRes.getBody());
            return response;
        }
        else if(httpRes.getStatusCode() == 401) {
            return null;
        }
        return null;
        
    }
    
    public static String getQBOdatainBulk(list<String> invIds,String objName,List<Quickbooks_Connect__c> tokenInfo)
    {
        String queryId = '(';
        for( String str:invIds )
        {
            queryId = queryId + '\'' + str + '\',';
        }
        queryId = queryId.removeEndIgnoreCase(',');
        queryId = queryId + ')';
        String endPoint = Label.QboUrl + '/query?query=select%20*%20from%20'+objName+'%20where%20Id%20in%20'+queryId;
        String response = '';
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+tokenInfo[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);
        httpRes = http.send(httpReq);
        if(httpRes.getStatusCode() == 200){
            response =String.valueOf(httpRes.getBody());
            return response;
        }
        else if(httpRes.getStatusCode() == 401) {
            return null;
        }
        return null;
        
    }
    
    public static void updateBillStatus(Map<String,String> billStatusMap) {
        
        list<QBO_Bill__c> billList = [select id, Bill_Status__c,QB_Bill_ID__c from QBO_Bill__c where QB_Bill_ID__c in :billStatusMap.keySet()];
        for(QBO_Bill__c bill : billList) 
        {
            bill.Bill_Status__c = billStatusMap.get(bill.QB_Bill_ID__c);
        }
        if(billList.size()>0) {
            update billList; 
        }
        
        
    } 
    
    public static Map<String,String> getInvoiceStatusMap(list<String> invoiceIds,List<Quickbooks_Connect__c> tokenInfo)
    {
        Map<String,String> invoiceStatusMap = new Map<String,String>(); 
        String response = getQBOdatainBulk(invoiceIds,'invoice',tokenInfo);
        if(response != null && response!='')
        {
            Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(response);
            if(mapOfQuery.keySet().contains('QueryResponse'))
            {
                Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                list<Object> invoiceList = (list<Object>) mapOfQueryResponse.get('Invoice');
                for(Object invoice :invoiceList )
                {
                    Map<String,Object> response_Map =   (Map<String,Object>) invoice;
                    String invoiceId = String.valueOf( response_Map.get('Id') );
                    Decimal amount = (Decimal)response_Map.get('TotalAmt');
                    Decimal balance = (Decimal)response_Map.get('Balance');
                    if(balance == 0){
                        invoiceStatusMap.put(invoiceId,'Paid'); 
                    } else if(balance > 0 && amount != balance){
                        invoiceStatusMap.put(invoiceId,'Partial Paid');
                    } else if( amount == balance){
                        invoiceStatusMap.put(invoiceId,'Not Paid'); 
                    }
                    else {
                        invoiceStatusMap.put(invoiceId,''); 
                    }
                }
            }
            
        }
        System.debug('invoiceStatusMap=>'+invoiceStatusMap);
        return invoiceStatusMap;
        
        
        
    }

}