global class billInvoiceUpdateBatch implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, CaseNumber,Full_Invoice_Information__c,Full_Bill_Information__c,Invoice_Count__c,(Select ID,Name, temp_invoice_name__c,QB_Invoice_Id__c, invoice_date__c,Invoice_status__c, Last_Payment_date__c, amount__c, case__r.Full_Invoice_information__c From Invoices__r),(Select ID, bill_number__c, bill_status__c, last_bill_payment_date__c, total_amount__c, case__r.full_bill_information__c From QBO_Bills__r) FROM Case where Invoice_Number_MFN__c!=null and Status!=\'Closed\' and PRN_Claim_Status__c!=\'Closed\'';
        return  Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Case> caseList) {
        
        for(Case ca : caseList) {
            list<QBO_Bill__c> bills = ca.QBO_Bills__r;
            list<Invoices__c> invoices = ca.Invoices__r;
            if(invoices != null ) {
                for(Invoices__c i : invoices){
                    decimal size = ca.invoice_count__c ;
                    String idate = '';
                    String recdate = '';
                    if(i.Invoice_Date__c != null){idate = String.valueof(i.Invoice_Date__c.format());} else{idate = '';}
                    if(i.Last_Payment_Date__c != null){recdate = String.valueof(i.Last_Payment_Date__c.format());} else{ recdate = '';}
                    
                    if(ca.Full_Invoice_Information__c == null || ca.Full_Invoice_Information__c == '' ){
                        ca.Full_Invoice_Information__c = 'INV: ' + i.Temp_Invoice_Name__c + ' ' + i.Invoice_Status__c + ' - Amt: $' + i.Amount__c + ' - InvDate: ' + idate + ' - RecDate: ' + recdate;   
                        
                    }
                    else {
                        
                        ca.Full_Invoice_Information__c = ca.Full_Invoice_Information__c + '\n' + 
                            'INV: ' + i.Temp_Invoice_Name__c + ' ' + i.Invoice_Status__c + ' - Amt: $' + i.Amount__c + ' - InvDate: ' + idate + ' - RecDate: ' + recdate;
                        
                    }
                }
                
            }
            
            if(bills != null ) {
                for(Qbo_bill__c i : bills){
                    String billpaydate = '';
                    if(i.last_bill_payment_date__c != null){billpaydate = String.valueof(i.last_bill_payment_date__c.format());} else{billpaydate = '';}
                    if(ca.full_bill_information__c == null || ca.full_bill_information__c == ''){
                        ca.full_bill_information__c = 'BILL: ' + i.bill_number__c + ' ' + i.bill_status__c + ' - Amt: $' + i.total_amount__c +  ' - BillPayDate: ' + billpaydate;   
                        
                    }
                    else {
                        ca.full_bill_information__c = ca.full_bill_information__c + '\n' + 
                            'BILL: ' + i.bill_number__c + ' ' + i.bill_status__c + ' - Amt: $' + i.total_amount__c  + ' - BillPayDate: ' + billpaydate;
                        
                    }
                }
                
            }
            
        }
        
        Database.SaveResult [] updateResult = Database.update(caseList, false);
        
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
}