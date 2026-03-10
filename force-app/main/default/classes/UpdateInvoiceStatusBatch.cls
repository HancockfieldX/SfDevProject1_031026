global class UpdateInvoiceStatusBatch implements Database.Batchable<Object>, Schedulable, Database.AllowsCallouts{
    
    global void execute(SchedulableContext sc){
        UpdateInvoiceStatusBatch batchJob = New UpdateInvoiceStatusBatch();
        Database.executeBatch(batchJob,50);
    }
    global List<Object> start(Database.BatchableContext BC) {
        List<Object> responseObjectList = getQboBiInfo('invoice');
        return responseObjectList;
    }
    
    global void execute(Database.BatchableContext BC, List<Object> invoiceList) {
        Map<String,ResultWrapper> InvoiceIdWithData = New Map<String,ResultWrapper>();
        for(Object each :invoiceList){
            Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(each));
            String BillId = (String)response_Map.get('Id');
            ResultWrapper rw = New ResultWrapper();
            rw.Amount = (Decimal)response_Map.get('TotalAmt');
            rw.Balance = (Decimal)response_Map.get('Balance');
            rw.TxnDate = Date.valueOf((String)response_map.get('TxnDate'));
            InvoiceIdWithData.put(BillId,rw);
            System.debug('BillId  '+BillId+'  TotalAmt'+rw.Amount+' Balance'+rw.Balance);
        }
        
        List<Invoices__c> invoicesToUpdate = new List<Invoices__c>();
        List<QBO_Bill__c> billsToUpdate = new List<QBO_Bill__c>();
        
        List<Invoices__c> invoiceListToProcess = [SELECT Id, Invoice_Status__c, QB_Invoice_Id__c, (Select Id, QB_Bill_ID__c,Last_Bill_Payment_Date__c,(Select Id,Bill_Payment_ID__c From Bill_Payments__r Limit 1) From QBO_Bills__r Limit 1) FROM Invoices__c Where QB_Invoice_Id__c IN : InvoiceIdWithData.keySet()];
        
        List<Quickbooks_Connect__c> QCList = qboServiceHelper.getToken();
        if(!invoiceListToProcess.isEmpty()){
            for (Invoices__c each : invoiceListToProcess) {
                Invoices__c InvObj = New Invoices__c();
                InvObj.Id = each.Id;
                InvObj.Invoice_Status__c = getStatus(InvoiceIdWithData.get(each.QB_Invoice_Id__c).Amount, InvoiceIdWithData.get(each.QB_Invoice_Id__c).Balance);
                InvObj.Amount__c = InvoiceIdWithData.get(each.QB_Invoice_Id__c).Amount;
                InvObj.Amount_Paid__c = InvoiceIdWithData.get(each.QB_Invoice_Id__c).Amount - InvoiceIdWithData.get(each.QB_Invoice_Id__c).Balance;
                InvObj.Invoice_Date__c = InvoiceIdWithData.get(each.QB_Invoice_Id__c).TxnDate;
                If(each.QBO_Bills__r.Size() > 0 && each.QBO_Bills__r[0].QB_Bill_ID__c !='' && each.QBO_Bills__r[0].QB_Bill_ID__c != null){
                    QBO_Bill__c BillObj = fetchInvoiceStatusController.getQboBillInfo(each.QBO_Bills__r[0].QB_Bill_ID__c, 'Bill', QCList, each.QBO_Bills__r[0]);
                    If(BillObj != null){
                        billsToUpdate.add(BillObj);
                        InvObj.Last_Payment_Date__c = BillObj.Last_Bill_Payment_Date__c;
                    }
                }
                invoicesToUpdate.add(InvObj);
            }
        }
        if(!invoicesToUpdate.isEmpty()){
            Database.Update(invoicesToUpdate, false);
        }
        if(!billsToUpdate.isEmpty()){
            Database.Update(billsToUpdate, false);
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        System.debug('Batch process finished.');
    }
    public static List<Object> getQboBiInfo(String module) {
        List<Quickbooks_Connect__c> QCList = qboServiceHelper.getToken();
        String currentDateTime = System.now().addhours(-4).format('yyyy-MM-dd\'T\'HH:mm:ss-07:00');
        currentDateTime = currentDateTime.replace(':', '%3A');
        String queryId = '%20%3E+%27' + currentDateTime + '%27';
        //String queryId = '%20%3E+%272024-10-03T13%3A20%3A30-07%3A00%27';
        String endPoint = Label.QboUrl + '/query?query=select%20*%20from%20'+module+'%20where%20Metadata.LastUpdatedTime'+queryId;

        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+QCList[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);
        httpRes = http.send(httpReq);
        if(httpRes.getStatusCode() == 200){
            system.debug('billresp' + httpRes.getBody());
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpRes.getBody());
            if (responseMap.containsKey('QueryResponse')) {
                Object queryResponse = responseMap.get('QueryResponse');
                if (queryResponse == null || (queryResponse instanceof Map<String, Object> && ((Map<String, Object>)queryResponse).isEmpty())) {
                    System.debug('QueryResponse is null or empty');
                } else {
                    String moduleProper = module.capitalize();
                    if(module =='billpayment'){moduleProper='BillPayment';}
                    Map<String,Object> queryResponseMap = (Map<String,Object>)queryResponse;
                    Integer totalCount = (Integer)queryResponseMap.get('totalCount');
                    System.debug('totalCount'+totalCount);
                    List<Object> responseObjectList = (List<Object>) queryResponseMap.get(moduleProper);
                    return responseObjectList;
                }
            } else {
                System.debug('QueryResponse key is missing');
                return new List<Object>();
            }
        }else if(httpRes.getStatusCode() == 401 || httpRes.getStatusCode() == 400) {
            system.debug('billresp' + httpRes.getBody());
            return new List<Object>();
        }
        return new List<Object>();
    }
    public static String getStatus(Decimal amount, Decimal balance) {
        if(amount == 0){
            return 'Void';
        } else if(balance == 0){
            return 'Paid';
        } else if(balance > 0 && amount != balance){
            return 'Partial Paid';
        } else if( amount == balance){
            return 'Not Paid';
        }
        return '';
    }
    public class ResultWrapper{
        public Decimal Amount;
        public Decimal Balance;
        public Date TxnDate;
    }
}