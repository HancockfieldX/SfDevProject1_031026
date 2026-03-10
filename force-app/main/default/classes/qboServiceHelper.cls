public class qboServiceHelper {

    private static Map<String, Object> billPaymentMap;
    private static Map<String, Object> invoicePaymentMap;

    private static Decimal billBalance;
    private static Decimal invoiceBalance;

    private static Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();

    public static void updateCaseInfo(String objId, String module, String status){
        if(module == 'invoice'){
            List<invoices__c> invoiceList = [select id, Invoice_Status__c from invoices__c where QB_Invoice_Id__c=:objId];
            if(invoiceList.size() > 0) {
                invoiceList[0].Invoice_Status__c = status;
            }
            update invoiceList;
        }else if(module == 'bill'){
            List<QBO_Bill__c> billList = [select id, Bill_Status__c from QBO_Bill__c where QB_Bill_ID__c=:objId];
            if(billList.size()>0) {
                billList[0].Bill_Status__c = status;
                billList[0].Balance__c = getBillBalance();
            }
            update billList;
        }
    }
    
  
    //Update exisitng bill to void and set all values to 0.00
    public static void voidBill(String billId){
        if(billId != null){
            List<QBO_Bill__c> billList = [SELECT Id, Bill_Status__c, Bill_Total__c, Fee__c, Total_Amount__c FROM QBO_Bill__c WHERE QB_Bill_ID__c = :billId limit 1];
            if(billList.size() > 0){
                billList[0].Bill_Status__c = 'Void';
                billList[0].Balance__c = 0.00;
                billList[0].Bill_Total__c = 0.00;
                billList[0].Fee__c = 0.00;
                billList[0].Total_Amount__c = 0.00;
            }
            update billList;
        }
    }
    
    public static void createBillPaymentObject(list<String> billIds, Map<String, Object> billPaymentMap){
        String id = (String) billPaymentMap.get('Id');
        String txnDate = (String) billPaymentMap.get('TxnDate');
        String payType = (String) billPaymentMap.get('PayType');
        String billPaymentNote = (String) billPaymentMap.get('PrivateNote');
        
        Object vendorRef = (Object) billPaymentMap.get('VendorRef');
        Map<String, Object> vendorRefAttributes = (Map<String, Object>) vendorRef;
        String vendorName = (String) vendorRefAttributes.get('name');

        Map<String, Decimal> billToAmount = mapBillAmountsFromBillPayment( billPaymentMap);

        list<QBO_Bill__c> sfBills = [SELECT Id, QB_Bill_ID__c  FROM QBO_Bill__c WHERE QB_Bill_ID__c in  :billIds];
		list<Bill_Payment__c> billPayments = new list<Bill_Payment__c>();
        Date paymentDate;
        for(QBO_Bill__c sfBill:sfBills)
        {
            Bill_Payment__c billPayment = new Bill_Payment__c();
            billPayment.Name = 'Bill Payment ' + id;
            billPayment.Bill_Payment_ID__c = id;
            billPayment.QBO_Bill__c = sfBill.Id;
            billPayment.Payment_Date__c = setStringToDateFormat(txnDate);
            paymentDate = setStringToDateFormat(txnDate);
            billPayment.Vendor_Name__c = vendorName;
            billPayment.Payment_Type__c = payType;
            billPayment.Bill_Payment_Note__c = billPaymentNote;
            Decimal billAmount = billToAmount.get( sfBill.QB_Bill_ID__c );
            if(billAmount != null){
                billPayment.Bill_Payment_Amount__c = billAmount;
            }  
            billPayments.add(billPayment);
        }
        if( billPayments.size() > 0 ) {
            insert billPayments;
        }
        

        updateBillLastPaymentDate(sfBills, paymentDate);
    }

    public static void updateBillLastPaymentDate(list<QBO_Bill__c> sfBills, Date paymentDate){
        for(QBO_Bill__c sfBill:sfBills)
        {
            sfBill.Last_Bill_Payment_Date__c = paymentDate;
        }
        
        update sfBills;
    }

    public static Map<String, Decimal> mapBillAmountsFromBillPayment( Map<String,Object> billPaymentMap){
        Map<String, Decimal> billToAmount = new Map<String,Decimal>();
        List<Object> lineData = (List<Object>) billPaymentMap.get('Line');
        for (Object ld : lineData){
            Map<String,Object> tempMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(ld));
            Decimal billAmount = (Decimal) tempMap.get('Amount');
            List<Object> linkedTxnObj = (List<Object>) tempMap.get('LinkedTxn');
            Map<String, Object> linkedTxnMap = (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(linkedTxnObj[0]));
            String tempBillId = (String) linkedTxnMap.get('TxnId');

            billToAmount.put(tempBillId, billAmount);
        }
        return billToAmount;
    }

   

    public static string parseInvoiceResult(String resp, String module) {
        Map<String,Object> response_Map = parseModule(resp, module);
        Decimal amount = (Decimal)response_Map.get('TotalAmt');
        Decimal balance = (Decimal)response_Map.get('Balance');
        setBillBalance(balance); 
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

    public static string getQboInfo(String recordId, String module, List<Quickbooks_Connect__c> connectSettingInfos) {
        String queryId = '\'' + recordId + '\'';
        String endPoint = Label.QboUrl + '/query?query=select%20*%20from%20'+module+'%20where%20Id%20=%20'+queryId;

        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+connectSettingInfos[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);
        httpRes = http.send(httpReq);
        if(httpRes.getStatusCode() == 200){
            String res = processResponse(httpRes.getBody(), module);
            return res;
        }else if(httpRes.getStatusCode() == 401) {
            return null;
        }

        return '';
    }

    public static String processResponse(String resp, String module){
        if(module=='payment'){
            return parsePaymentResult(resp, module);
        } else if(module=='billpayment'){
            return parseBillPaymentResult(resp, module);
        }else {
            return parseInvoiceResult(resp, module);
        }
    }

    public static Map<String,Object> parseModule(String respBody, String module) {
        String moduleProper = module.capitalize();
        if(module =='billpayment'){moduleProper='BillPayment';}
        Map<String,Object> responseMap = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        Object queryResponse = (Object) responseMap.get('QueryResponse');
        Map<String,Object> queryResponseMap = (Map<String,Object>)queryResponse;
        List<Object> responseObjectList = (List<Object>) queryResponseMap.get(moduleProper);

        return (Map<String,Object>)System.JSON.deserializeUntyped(JSON.serialize(responseObjectList[0]));
    }

    public static string parsePaymentResult(String resp, String module){
        Map<String,Object> response_Map = parseModule(resp, module);
        //set the invoice payment map to retrieve last payment date and payment balance
        setInvoicePaymentMap(response_Map);

        if(response_Map.get('Line')!=null){
            //list of all the invoices associated with the invoice payment
            List<Object> invoiceLists = (List<Object>)response_Map.get('Line');
            String invoicesPaid = '';

            if(invoiceLists.size()>0){
                for(Object invObj : invoiceLists){
                    Map<String, Object> invAttributes = (Map<String, Object>)invObj;

                    List<Object> txnObj = (List<Object>)invAttributes.get('LinkedTxn');
                    List<Object> attribMapList = new List<Object>();
    
                    Object ob1 = txnObj[0];
                    Map<String, Object> subAttribMap = (Map<String, Object>)ob1;
                    String invoiceId = (String)subAttribMap.get('TxnId');
                    String TxnType = (String)subAttribMap.get('TxnType');
                    if( TxnType.equalsIgnoreCase('Invoice') ) {
                        invoicesPaid += invoiceId + ',';
                    }
                    
                }
                return invoicesPaid.removeEnd(',');      
            }
        }
        return null;
    }

    public static String parseBillPaymentResult(String resp, String module){
        Map<String,Object> responseMap = parseModule(resp, module);
        setBillPaymentMap(responseMap);

        if(responseMap.get('Line')!=null){
            //list of all the bills associated with the bill payment
            List<Object> billLists = (List<Object>)responseMap.get('Line');
            system.debug(billLists.size());
            String billsPaid ='';

            if(billLists.size()>0){
                for(Object billObj : billLists){
                    Map<String, Object> billAttributes = (Map<String, Object>)billObj;
    
                    List<Object> txnObj = (List<Object>)billAttributes.get('LinkedTxn');
                    List<Object> attribMapList = new List<Object>();
                    Object ob1 = txnObj[0];
                    Map<String, Object> subAttribMap = (Map<String, Object>)ob1;
                    String billId = (String)subAttribMap.get('TxnId');
                    String TxnType = (String)subAttribMap.get('TxnType');
                    if( TxnType.equalsIgnoreCase('Bill') ) {
                       billsPaid += billId + ',';  
                    }
                   
                } 
                return billsPaid.removeEnd(',');            
            }
        }
        return null;
    }

    
    public static List<Case> getLinkedCasesInvoice( list<String> moduleIds) {
         Map<String,List<Case>> invoiceCaseListMap = new Map<String, List<Case>>(); 
        List<String> caseListIds = new List<String>();
        List<Case> caseList = new List<Case>();
        //get the bill using the bill id 
        List<invoices__c> invoiceList = [select id, QB_Invoice_Id__c, case__c from invoices__c where QB_Invoice_Id__c in :moduleIds];
        for(invoices__c invoice : invoiceList) {
            caseListIds.add(invoice.case__c); 
        }
        if(invoiceList.size() > 0){
            caseList = [select id, Claim_Job_type__c,Invoice_Count__c, Invoice_Count_Paid__c, Bill_Count__c, Bill_Count_Paid__c, Invoice_Amount_Roll_Up__c,  PRN_Claim_Status__c, PRN_Job_Completed__c, RecordTypeId from Case where  id in :caseListIds]; //
            system.debug(caseList);
        }
        
        return caseList;
    }
    
    public static list<Case> getLinkedCasesBill( list<String> moduleIds) {
        Map<String,List<Case>> billCaseListMap = new Map<String, List<Case>>(); 
        List<String> caseListIds = new List<String>();
        List<Case> caseList = new List<Case>();
        //get the bill using the bill id 
        List<QBO_Bill__c> billList = [select id, QB_Bill_ID__c, case__c from QBO_Bill__c where QB_Bill_ID__c in :moduleIds];
        for(QBO_Bill__c bill : billList) {
            caseListIds.add(bill.case__c); 
        }
        if(billList.size() > 0){
            caseList = [select id, Claim_Job_type__c,Invoice_Count__c, Invoice_Count_Paid__c, Bill_Count__c, Bill_Count_Paid__c, Invoice_Amount_Roll_Up__c,  PRN_Claim_Status__c, PRN_Job_Completed__c, RecordTypeId from Case where  id in :caseListIds]; //
            system.debug(caseList);
        }
       
        
        
        return caseList;
    }
    

    public static void updateCaseStatus(String module, List<Case> cases){
        
        List<Case> casesToUpdate = new List<Case>();
        List<String> caseIds = new List<String>();
        List<Case> casesToUpdateInitialStep = new List<Case>();
        Map<Id, Case> casesToUpdateMap = new Map<Id, Case>();
        Map<Id, list<QBO_Bill__c>> mapOfBill = new Map<Id, list<QBO_Bill__c>>();
        Map<Id, list<Invoices__c>> mapOfInvoice = new Map<Id, list<Invoices__c>>();
        Map<Id, Boolean> mapOfPaidCase = new Map<Id, Boolean>();
        for(Case cs:cases)
        {
            caseIds.add(cs.Id);
        }
        list<QBO_Bill__c> bills = [SELECT Id, Name, Bill_Status__c ,Case__c,Bill_Total__c FROM QBO_Bill__c WHERE case__c in :caseIds];
        list<Invoices__c> invoices = [SELECT Id, Name, Case__c, Invoice_Status__c,Amount__c  FROM Invoices__c WHERE case__c in :caseIds];
        System.debug('bills'+bills);
        System.debug('invoices'+invoices);
        for(QBO_Bill__c  bill:bills )
        {
            if( mapOfBill.keySet().contains(bill.Case__c ) )
            {
                list<QBO_Bill__c> tempBills = mapOfBill.get(bill.Case__c);
                tempBills.add(bill);
                mapOfBill.put(bill.Case__c,tempBills);
            }
            else
            {
                list<QBO_Bill__c> tempBills = new list<QBO_Bill__c>();
                tempBills.add(bill);
                mapOfBill.put(bill.Case__c,tempBills);
                
            }
        }
        
        for(Invoices__c  invoice:invoices )
        {
            if( mapOfInvoice.keySet().contains(invoice.Case__c ) )
            {
                list<Invoices__c> tempInvoice = mapOfInvoice.get(invoice.Case__c);
                tempInvoice.add(invoice);
                mapOfInvoice.put(invoice.Case__c,tempInvoice);
            }
            else
            {
                list<Invoices__c> tempInvoice = new list<Invoices__c>();
                tempInvoice.add(invoice);
                mapOfInvoice.put(invoice.Case__c,tempInvoice);
                
            }
        }
        
        for(Case cs:cases)
        {
            Boolean isPaid = true;
             list<QBO_Bill__c> tempbills = mapOfBill.get(cs.id);
             list<Invoices__c> tempinvoices = mapOfInvoice.get(cs.id);
            if( tempinvoices ==null || tempbills == null ||  tempinvoices.size()>0 && tempbills.size() != tempinvoices.size()) {
                 isPaid = false; 
            }
            if(tempbills != null && !tempbills.isEmpty()){
                for(QBO_Bill__c  tempbill:tempbills )
                {
                    if( (tempbill.Bill_Status__c != null &&   !tempbill.Bill_Status__c.equalsIgnoreCase('Paid') ) 
                       || (tempbill.Bill_Total__c == null || tempbill.Bill_Total__c == 0   ) )
                    {
                       isPaid = false; 
                    }
                }
            }
            if(tempinvoices != null && !tempinvoices.isEmpty()){
                for(Invoices__c  tempinvoice:tempinvoices )
                {
                    if( ( tempinvoice.Invoice_Status__c != null &&  !tempinvoice.Invoice_Status__c.equalsIgnoreCase('Paid') )
                       || (tempinvoice.Amount__c  == null || tempinvoice.Amount__c  == 0   )  )
                    {
                       isPaid = false; 
                    }
                }
            }
            mapOfPaidCase.put(cs.Id,isPaid);
        }
        
        
        if(cases.size() > 0){
            for(Case c : cases){
                boolean statsChanged = false;
                if(c.RecordTypeId == mrnRecordTypeId){
                    if(module == 'payment'){
                        c.PRN_Claim_Status__c = 'Ready to Pay';
                        statsChanged = true;
                    }else if (module == 'billpayment'){
                        c.PRN_Claim_Status__c = 'Awaiting Payment';
                        statsChanged = true;
                    }
                }
                else
                {
                    if(module == 'payment'){
                        c.Status = 'Ready to Pay';
                        statsChanged = true;
                    }else if (module == 'billpayment'){
                        c.Status = 'Awaiting Payment';
                        statsChanged = true;
                    }
                }
                
                
                System.debug('casesToUpdate'+casesToUpdate);
                Boolean runClosedCheck = true;
                
                //if claim job type is Peer/Comp then manual intervention is needed, so don't automate
                if(c.Claim_Job_type__c == 'ALE' || c.Claim_Job_type__c == 'Managed Repair' || c.Claim_Job_type__c == 'Peer / Comp' || c.Claim_Job_type__c == 'General Contractor'){
                    //if the job completed checkbox is not checked manually then dont update the status
                    if(c.PRN_Job_Completed__c == false){ runClosedCheck = false; } //update status
                }
                //check that all invoices are Paid
                if(runClosedCheck == true){
                    Boolean isPaid = mapOfPaidCase.get(c.Id); 
                    if( isPaid ){
                        if(c.RecordTypeId == mrnRecordTypeId){
                            //update the case status to closed
                            c.PRN_Claim_Status__c = 'Closed';
                        }else{
                            c.Status = 'Closed';
                        }
                        statsChanged = true;
                    }
                }
                if( statsChanged ) {
                    casesToUpdate.add(c);  
                }
            }
            System.debug('casesToUpdate'+casesToUpdate);
            //update casesToUpdate;
        }
    }

    public static List<Quickbooks_Connect__c> getToken(){
        return [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
    }

    public static Date setStringToDateFormat(String myDate) {
        myDate = myDate.replace('/', '-');
        String[] myDateOnly = myDate.split('-');
        Integer myIntDate = integer.valueOf(myDateOnly[2]);
        Integer myIntMonth = integer.valueOf(myDateOnly[1]);
        Integer myIntYear = integer.valueOf(myDateOnly[0]);
        return Date.newInstance(myIntYear, myIntMonth, myIntDate);
    }

    public static void setBillPaymentMap(Map<String,Object> bpMap){
        billPaymentMap = bpMap;
    }

    public static Map<String, Object> getBillPaymentMap(){
        return billPaymentMap;
    }

    public static void setInvoicePaymentMap(Map<String,Object> ipMap){
        invoicePaymentMap = ipMap;
    }

    public static Map<String, Object> getInvoicePaymentMap(){
        return invoicePaymentMap;
    }

    public static void setBillBalance(Decimal balance){
        billBalance = balance;
    }

    public static Decimal getBillBalance(){
        return billBalance;
    }
}