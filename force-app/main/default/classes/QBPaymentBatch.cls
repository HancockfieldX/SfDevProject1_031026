global class QBPaymentBatch  implements Database.Batchable<String>, Database.AllowsCallouts, Database.Stateful{
    global String quickbookIds;
    global String paymentType;
    global list<String> billInvoiceIds = new list<String>();
    global Map<String,Object> billPaymentObjectMap = new Map<String,Object>();
    global QBPaymentBatch( String quickbookIds1, String paymentType1)
    {
        quickbookIds = quickbookIds1;
        paymentType =paymentType1;
    }
    
    
    global  list<String> start(Database.BatchableContext bc) {
        list<String> ids = new list<String>();
        List<Quickbooks_Connect__c> tokenInfo = qboServiceHelper.getToken();
        System.debug('quickbookIds=>'+quickbookIds);
        if( paymentType.equalsIgnoreCase('payment') ) {
            String invoicesPaid = qboServiceHelper.getQboInfo(quickbookIds, 'payment', tokenInfo);
            if(invoicesPaid != null ) {
                list<String> invoices = invoicesPaid.split(',');
                for(String invoice : invoices) {
                    if( invoice != null && invoice != '' ) {
                        ids.add(invoice);
                    }
                }
            }
       
        }
        else if( paymentType.equalsIgnoreCase('billpayment') ) {
            String billsPaid = qboServiceHelper.getQboInfo( quickbookIds , 'billpayment', tokenInfo);
            billPaymentObjectMap = qboServiceHelper.getBillPaymentMap();
            if(billsPaid != null ) {
                list<String> bills = billsPaid.split(',');
                for(String bill : bills) {
                    if( bill != null && bill != '' ) {
                        ids.add(bill);
                    }
                }
            }
            
        }
        System.debug('ids=>'+ids);
        billInvoiceIds = ids;
        return ids;
    }
    
    global  void execute(Database.BatchableContext BC, list<String>  qbIds) {
        List<Quickbooks_Connect__c> tokenInfo = qboServiceHelper.getToken();
        if( paymentType.equalsIgnoreCase('payment') ) {
            QBWebService.updateInvoiceAmt(qbIds,tokenInfo,'invoicePaid');
            
        }  
        else if( paymentType.equalsIgnoreCase('billpayment') )  {
            QBWebService.updateBillAmt(qbIds,tokenInfo);
            if(qbIds != null  && billPaymentObjectMap != null && !billPaymentObjectMap.isEmpty())
            {
                qboServiceHelper.createBillPaymentObject(qbIds, billPaymentObjectMap);
            }
            
            
            
        }
        
        
        
    }
    
    global  void finish(Database.BatchableContext BC) {
        if(billInvoiceIds.size()>0) {
            if( paymentType.equalsIgnoreCase('payment') ) {
                list<Case> casesToUpdate = qboServiceHelper.getLinkedCasesInvoice(billInvoiceIds);
                qboServiceHelper.updateCaseStatus('payment',casesToUpdate);
            }
            else if( paymentType.equalsIgnoreCase('billpayment') )  {
                list<Case> casesToUpdate = qboServiceHelper.getLinkedCasesBill(billInvoiceIds);
                qboServiceHelper.updateCaseStatus('billpayment', casesToUpdate);
            }
            
        }
        
    }
}