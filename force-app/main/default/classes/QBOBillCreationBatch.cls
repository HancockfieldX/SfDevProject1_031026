global class QBOBillCreationBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable{
	global Database.QueryLocator start(Database.BatchableContext BC) {
        DateTime dt = System.Now().addHours(-1);
        String query = 'SELECT Id,Name,CreatedDAte,Case__r.Bill_Execute_batch__c,QBO_Bill_Retry_Count__c  from Invoices__c Where Id Not IN (Select Invoice__c from QBO_Bill__c) AND Invoice_Status__c != \'Paid\' AND Case__r.Status NOT IN (\'Closed\',\'Cancelled\',\'Canceled\') AND Case__r.Vendor_Pay_To__r.qb_vendor_id__c != null AND (QBO_Bill_Retry_Count__c = null OR QBO_Bill_Retry_Count__c < 3) AND CreatedDate > 2023-07-01T00:00:00Z AND CreatedDate < :dt order by CreatedDate DESC limit 1';
        return  Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Invoices__c> invList) {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        try{
            for(Invoices__c invObj:invList){
                if(invObj.Case__c != null){
                    Case cse = getCaseDetail(invObj.Case__c);
                    Decimal invAmount = QboExtentionHelper.getCalculatedInvoiceAmount(cse); 
                    if(invAmount != null && invAmount >= 0){
                        QboBillHelper.processBillInQBONonFuture(invObj.Case__c, connectSettingInfos[0].id, invObj.Id, invObj.Name, QboExtentionHelper.getInvoiceType(cse), invAmount);
                    }
                }
            }
        }catch(Exception e){
            system.debug('Error:'+e.getMessage());
        }
        updateTryCount(invList);
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations like sending email
    }
    
    global Case getCaseDetail(String caseId){
        Case caseObj = new Case();
        try{
        	caseObj = [select id,Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,
                        Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, service_date__c, Vendor_Pay_To__r.qb_vendor_id__c, invoice_amount__c, 
                        QB_Invoice_Amount__c, Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c, 
                        Claim__c, Insured__c, Adjuster_Name__c, sent_to_qbo__c, Create_New_Supplement_Invoice__c, Supplement_Amount__c, surcharge__c,
                        Policyholder_Owner_Name__c,CaseNumber,Depreciation__c,Assignment_Type__c,State__c,ALE_Dates_Memo__c
                        from case where id=:caseId];  
        }catch(QueryException e){}
        return caseObj;
    }
    
    global void updateTryCount(List<Invoices__c> invlist){
        for(Invoices__c inv:invlist){
            if(inv.QBO_Bill_Retry_Count__c == null){
                inv.QBO_Bill_Retry_Count__c = 1;
            }else{
                inv.QBO_Bill_Retry_Count__c = inv.QBO_Bill_Retry_Count__c+1;
            }
            try{
                update inv;
            }catch(DMLException e){}
        }
    }
    
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new QBOBillCreationBatch());
    }
}