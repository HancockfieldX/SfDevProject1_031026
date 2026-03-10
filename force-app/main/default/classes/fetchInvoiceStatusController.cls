public class fetchInvoiceStatusController {
    @AuraEnabled
    public static String fetchstatus(Id recordId){
        String msg = 'Fetched Succesfully';
        try{
            List<Invoices__c> InvoiceList = [Select Id,Invoice_Status__c,QB_Invoice_Id__c,(Select Id, QB_Bill_ID__c,Last_Bill_Payment_Date__c,Bill_Status__c,(Select Id,Bill_Payment_ID__c From Bill_Payments__r Limit 1) From QBO_Bills__r Limit 1) From Invoices__c Where Id =:recordId];
            System.debug('InvoiceList'+InvoiceList);
            If(!InvoiceList.IsEmpty()){
                if(InvoiceList[0].Invoice_Status__c == 'Paid' && InvoiceList[0].QBO_Bills__r.Size() > 0 && InvoiceList[0].QBO_Bills__r[0].Bill_Status__c == 'Paid'){
                    msg = 'Status Already Paid.';
                }else if(InvoiceList[0].QB_Invoice_Id__c == '' || InvoiceList[0].QB_Invoice_Id__c == null){
                    msg = 'Error QB Invoice Id Blank.';
                }else{
                    Invoices__c InvObj = getQboInfo(InvoiceList[0].QB_Invoice_Id__c, 'Invoice', InvoiceList[0]);
                    If(InvObj == null){
                        msg = 'Error in Fetching Invoice Details.';
                    }else{
                        If(InvoiceList[0].QBO_Bills__r.Size() > 0 && InvoiceList[0].QBO_Bills__r[0].QB_Bill_ID__c !='' && InvoiceList[0].QBO_Bills__r[0].QB_Bill_ID__c != null){
                            QBO_Bill__c BillObj = getQboBillInfo(InvoiceList[0].QBO_Bills__r[0].QB_Bill_ID__c, 'Bill', InvoiceList[0].QBO_Bills__r[0]);
                            If(BillObj != null){
                                Update BillObj;
                                InvObj.Last_Payment_Date__c = BillObj.Last_Bill_Payment_Date__c;
                                msg = 'Fetched Succesfully';
                            }else{
                                msg = 'Error in Fetching Bill Details.';
                            }
                        }else{
                            msg = 'Error Bill details not present/QBO Bill Id Blank.';
                        }
                        Update InvObj;
                    }
                }
            }
            return msg;
        } catch(Exception e){
            AuraHandledException aura_exception = new AuraHandledException(e.getMessage());
            aura_exception.setMessage(e.getMessage());
            throw aura_exception;
        }
    }

    public static Invoices__c getQboInfo(String recordId, String module,Invoices__c InvObj) {
        /*String queryId = '\'' + recordId + '\'';
        String endPoint = Label.QboUrl + '/query?query=select%20*%20from%20'+module+'%20where%20Id%20=%20'+queryId;

        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http(); 
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setTimeout(120000);
        httpReq.setHeader('Authorization' , 'Bearer '+connectSettingInfos[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);*/
        String result = qboExtension.searchInQB(recordId,module,'Id');
        
        if(result?.contains(module)){
                Map<String,Object> response_Map = qboServiceHelper.parseModule(result, module);
                Decimal amount = (Decimal)response_Map.get('TotalAmt');
                Decimal balance = (Decimal)response_Map.get('Balance');
                String lastPaymentDateinvoice  = (String)response_map.get('TxnDate');
                String status = qboServiceHelper.processResponse(result, module);
                InvObj.Invoice_Status__c = status;
                InvObj.Amount__c = amount;
                InvObj.Amount_Paid__c = amount - balance;
                InvObj.Invoice_Date__c = Date.valueOf(lastPaymentDateinvoice);
                return InvObj;
            }
        return null;
    }
    public static QBO_Bill__c getQboBillInfo(String recordId, String module,QBO_Bill__c BillObj) {
        String result = qboExtension.searchInQB(recordId,module,'Id');
        if(result?.contains(module)){
                Map<String,Object> response_Map = qboServiceHelper.parseModule(result, module);
                Decimal amount = (Decimal)response_Map.get('TotalAmt');
                Decimal balance = (Decimal)response_Map.get('Balance');
                String Status = qboServiceHelper.processResponse(result, module);
                BillObj.Bill_Status__c = Status;
                BillObj.Bill_Total__c = amount;
                BillObj.Balance__c = balance;
                if(BillObj.Bill_Payments__r.Size() > 0 && BillObj.Bill_Payments__r[0].Bill_Payment_ID__c != null && BillObj.Bill_Payments__r[0].Bill_Payment_ID__c !=''){
                    String BillPaymentDate = getQboBillPaymentInfo(BillObj.Bill_Payments__r[0].Bill_Payment_ID__c,'billpayment');
                    if(BillPaymentDate!= null){
                        Billobj.Last_Bill_Payment_Date__c = Date.valueOf(BillPaymentDate);
                    }
                }
        return BillObj;
    }
        return null;
    }
    public static String getQboBillPaymentInfo(String recordId, String module ) {
        String result = qboExtension.searchInQB(recordId,module,'Id');
        if(result?.contains(module)){
                Map<String,Object> response_Map = qboServiceHelper.parseModule(result, module);
                String lastPaymentDatebill = (String)response_Map.get('TxnDate');
                return lastPaymentDatebill;
        }
        return null;
    }
}