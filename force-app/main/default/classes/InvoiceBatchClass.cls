global class InvoiceBatchClass implements Database.Batchable<sObject>, Database.AllowsCallouts {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String str = '\''+ '5002D000006jqubQAA' + '\'';
        //String query = 'SELECT Id, Invoice_Number_MFN__c, Managed_Repair_Network__c, Service_Provider_Billing__c from case where Id ='+str;
        String query = 'SELECT Id, Invoice_Number_MFN__c, Managed_Repair_Network__c, Service_Provider_Billing__c from case where Invoice_Number_MFN__c!=null and Invoice_Execute_Batch__c=true';
        system.debug('--'+query);
        return Database.getQueryLocator(query);
    }
    //Review all the data how invoice ids are stored in case
    //Refresh the token manually first
	//Service provider must be filled in
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        list<string> invoiceIds = new list<string>();
        Map<String, Case> caseInfo = new Map<String, Case>();
        Case caseObj = caseList[0];
        
        invoiceIds = getAllInvoiceIds(caseObj.Invoice_Number_MFN__c);
        system.debug('Total Cases'+caseList.size()+' Doc Nums going for processing '+invoiceIds);
        Map<String, Map<String, String>> invoiceInfoMap = new Map<String, Map<String, String>>();
        for(string inv : invoiceIds ) {
            Map<String, Map<String, String>> invInfo = pullDataFromQBO(inv); 
            if (invInfo != null) {
                invoiceInfoMap.putAll(invInfo);  
            }
            System.debug('invInfo'+invInfo);
        }
            createInvoiceInSF(invoiceInfoMap, caseObj); 
        
    }   
     
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }
    
    public static list<string> getAllInvoiceIds(String invMFN) {
        list<string> invoiceIds = new list<string>();
        for(string inv:invMFN.split(', ')){
            if(inv != null && inv != '') {
                invoiceIds.add(inv);
            }
        }
        return invoiceIds;
    }
    
    //query invoice using document number / invoice ids
    public static string getQueryUrl(String invoiceIds) {
        return Label.QboUrl+'/query?query=SELECT%20*%20from%20Invoice%20where%20DocNumber%20like%20\''+ invoiceIds+'%25\'';
    }
    
    public static string getAccessToken() {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        return connectSettingInfos[0].access_token__c;
    }
    
    public static Map<String, Map<String, String>> pullDataFromQBO(String invoiceIds) {
        String qUrl = getQueryUrl(invoiceIds);
        system.debug('---qUrl---'+qUrl);
        String accessToken = getAccessToken();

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
                      
            system.debug('---getBody---'+httpRes.getBody());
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
                String privateNote = (String)invAttributes.get('PrivateNote');
                //Get customer information
                String CustomerName = 'null';
                Object customerRef = (Object) invAttributes.get('CustomerRef');
                if(customerRef != null){
                    Map<String, Object> customerRefAttributes = (Map<String, Object>) customerRef;
                    customerName = (String) customerRefAttributes.get('name');
                }

                String invoiceDescription = getInvoiceDescription(invAttributes);
                String lastPaymentDate = getLastPaymentDate(invAttributes);
                String invoiceStatus = getInvStatus(invoiceBal, invoiceTotalAmt);
                if(privateNote == 'Voided'){invoiceStatus = 'Voided';}
                
                Map<String, String> invoiceSubObjInfo = new Map<String, String>();
                //Generate a map that uses '-' to parse each value
                invoiceSubObjInfo.put(
                    invoiceId,//key
                    invoiceStatus+'ApexStringSaperator'//[0]
                    +invoiceTotalAmt+'ApexStringSaperator'//[1]
                    +invoiceDate.replace('-', '/')+'ApexStringSaperator'//[2]
                    +invoiceBal+'ApexStringSaperator'//[3]
                    +lastPaymentDate.replace('-', '/')+'ApexStringSaperator'//[4]
                    +customerName+'ApexStringSaperator'//[5]
                    +invoiceDocNumber+'ApexStringSaperator'//[6]
                    +invoiceDescription//[7]
                    );

                invoiceObjInfo.put(invoiceId, invoiceSubObjInfo);
            }
            System.debug('invoiceObjInfo'+invoiceObjInfo);
            return invoiceObjInfo;
        }
        return null;
    }

    public static String getInvoiceDescription(Map<String, Object> invAttributes){
        List<Object> lineData = (List<Object>) invAttributes.get('Line');
        //Only look the first line data array
        Map<String,Object> tempMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(lineData[0]));
        String invoiceDescription = (String) tempMap.get('Description');
        if(invoiceDescription == ''){invoiceDescription = 'null';}
        
        return invoiceDescription;
    }

    public static void createInvoiceInSF(Map<String, Map<String, String>> invoiceInfo, Case caseObj) {
        Map<String, String> invoiceInfoMap = new Map<String, String>();
        List<Invoices__c> invObjs = new List<Invoices__c>();
		Set<Case> caseListUp = new Set<Case>();
        List<Case> caseListUpdate = new List<Case>();
        for(String invoiceId:invoiceInfo.keySet()) {
            
            invoiceInfoMap = invoiceInfo.get(invoiceId);
            //Case caseObj = caseInfo.get(docNum);
            
            String docNum = null;
            String invStatus = null;
            String customerName;
            String invoiceDescription;
            Date invTxnDate = null;
            Date lastPaymentDate = null;
            Decimal invAmt = 0;
            Decimal invBalance = 0;
            Decimal invAmountPaid = 0;
            
            caseObj.Invoice_Executed__c = true;
            caseObj.Invoice_Execute_Batch__c = false;
            caseListUp.add(caseObj);
            
            for(String qId:invoiceInfoMap.KeySet()){
                List<string> tempVal = invoiceInfoMap.get(qId).split('ApexStringSaperator');
                System.debug('tempVal'+tempVal);
                invStatus = tempVal[0];
                invAmt = Decimal.valueOf(tempVal[1]);
                invTxnDate = setStringToDateFormat(tempVal[2]);
                invBalance = Decimal.valueOf(tempVal[3]);
                invAmountPaid = invAmt - invBalance;
                if(tempVal.size()>3 && tempVal[4] != 'null'){lastPaymentDate = setStringToDateFormat(tempVal[4]);}
                if(tempVal.size()>4 && tempVal[5] != 'null'){customerName = tempVal[5];}
                if(tempVal.size()>5 && tempVal[6] != 'null'){docNum = tempVal[6];}
                if(tempVal.size()>6 && tempVal[7] != 'null'){ invoiceDescription= tempVal[7];}

            }

            Invoices__c[] invoiceList = [SELECT Id, QB_Invoice_Id__c, Case__c,Temp_Invoice_Name__c 
                                         FROM Invoices__c WHERE QB_Invoice_Id__c = :invoiceId AND Case__c = :caseObj.Id];
            if(invoiceList.size()>0){
                for(Invoices__c inObj: invoiceList){
                    system.debug('UPDATE INVOICE: ' + invoiceId);
                    inObj.name = 'Invoice '+docNum;
                    inObj.Invoice_Status__c =invStatus;
                    inObj.Amount__c = invAmt;
                    inObj.Invoice_Date__c = invTxnDate;
                    inObj.Amount_Paid__c = invAmountPaid;
                    inObj.Last_Payment_Date__c = lastPaymentDate;
                    inObj.Customer_name__c = customerName;
                    inObj.invoice_description__c = invoiceDescription;
                    inObj.Temp_Invoice_Name__c = docNum;
                    invObjs.add(inObj);
                }
            }else{
                system.debug('CREATE INVOICE: ' + invoiceId);
                Invoices__c inObj = new Invoices__c(
                    name = 'Invoice '+docNum,
                    QB_Invoice_Id__c = invoiceId,
                    Invoice_Status__c = invStatus,
                    case__c = caseObj.Id,
                    account__c = caseObj.Service_Provider_Billing__c,
                    Amount__c = invAmt,
                    Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c,
                    Invoice_Date__c = invTxnDate,
                    Temp_Invoice_Name__c = docNum,
                    Amount_Paid__c = invAmountPaid,
                    Last_Payment_Date__c = lastPaymentDate,
                    Customer_name__c = customerName,
                    invoice_description__c = invoiceDescription
                );
                invObjs.add(inObj);
            }
        }
        upsert invObjs;
        for(Case caseOb:caseListUp) {
            caseListUpdate.add(caseOb);
        }
        update caseListUpdate;
    }

    public static String getLastPaymentDate(Map<String, Object> invoiceMap){
        List<Object> invoiceLinkedTxn = (List<Object>) invoiceMap.get('LinkedTxn');
        if(invoiceLinkedTxn != null && invoiceLinkedTxn.size()>0){
            Map<String,Object> objMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(invoiceLinkedTxn[0]));
            String paymentId = (String) objMap.get('TxnId');
            Map<String, Object> paymentMap = getPaymentObjectFromQbo(paymentId);
            if(paymentId != null){
                String paymentDate = (String) paymentMap.get('TxnDate');
                system.debug(paymentDate);
                return paymentDate; 
            }
        }
        return 'null';
    }

    public static Map<String, Object> getPaymentObjectFromQbo(String paymentId) {
        String endPoint = generatePaymentEndpointUrl(paymentId);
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
            Map<String, Object> responseMap = parsePaymentModule(httpRes.getBody());
            System.debug('Response Map:: ' + responseMap);
            return responseMap;
        }else if(httpRes.getStatusCode() == 401) {             
            system.debug('---UNAUTHORIZED ENDPOINT---');
            return null;
        }
        return null;
    }

    public static String generatePaymentEndpointUrl(String id){
        String str = '\''+id + '\'';
        return Label.QboUrl+'/query?query=select%20*%20from%20payment%20where%20Id%20=%20'+str;
    }

    public static Map<String,Object> parsePaymentModule(String respBody) {
        Map<String,Object> responseMap = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        Object queryResponse = (Object) responseMap.get('QueryResponse');
        Map<String,Object> queryResponseMap = (Map<String,Object>)queryResponse;
        System.debug(queryResponse);
        
        List<Object> payment = (List<Object>) queryResponseMap.get('Payment');
        Map<String,Object> paymentMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(payment[0]));
       
        return paymentMap;
    }
    
    public static string getInvStatus(Decimal invoiceBal, Decimal invoiceTotalAmt) {
        if(invoiceTotalAmt==0) {
           return 'Void'; 
        }
        else if(invoiceBal==0) {
            return 'Paid';
        } else if(invoiceTotalAmt > invoiceBal && invoiceBal!=0) {
            return 'Partial Paid';
        } else if (invoiceTotalAmt == invoiceBal){
            return 'UnPaid';
        }
        return null;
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