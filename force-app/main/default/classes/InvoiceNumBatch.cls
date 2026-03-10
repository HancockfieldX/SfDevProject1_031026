global class InvoiceNumBatch  implements Database.Batchable<String>, Database.AllowsCallouts{
    
    global list<String> caseIdList;
    
    global InvoiceNumBatch(list<String> tempCaseIds)
    {
        caseIdList = tempCaseIds;
    }
    
    global list<String> start(Database.BatchableContext BC)
    {
        return caseIdList;
    }
    
    global  void execute(Database.BatchableContext BC, list<String>  csIds)
    {
        list<Id> caseIds = new list<Id>();
        list<Case> casetoupdate = new list<Case>();
        Map<Id,list<Invoices__c>> mapOfInvoice = new Map<Id,list<Invoices__c>>();
        Map<Id,Case> mapOfCase = new Map<Id,Case>();
        list<Case>  cases = [Select Id,CaseNumber,invoice_number_mfn__c   FROM Case 
                             WHERE status!='Closed' AND prn_claim_status__c!='Closed' AND invoice_number_mfn__c != null AND id in :csIds];
        for(Case cs:cases)
        {
            caseIds.add(cs.Id);
            mapOfCase.put(cs.Id,cs);
        }
        list<Invoices__c> invoices = [SELECT Id, Name, QB_Invoice_Id__c, Temp_Invoice_Name__c, Case__c FROM Invoices__c
                                      WHERE Case__c in :caseIds];
        for(Invoices__c invoice :invoices)
        {
            if( mapOfInvoice.keySet().contains(invoice.case__c) )
            {
                list<Invoices__c> relatedInv = mapOfInvoice.get(invoice.case__c);
                relatedInv.add(invoice);
                mapOfInvoice.put( invoice.case__c , relatedInv );
                
            }
            else
            {
                list<Invoices__c> relatedInv = new list<Invoices__c>();
                relatedInv.add(invoice);
                mapOfInvoice.put( invoice.case__c , relatedInv ); 
            }
        }
        System.debug('size=>'+mapOfInvoice.keySet().size());
        
        for(id caseId:mapOfInvoice.keySet())
        {
            list<Invoices__c> invoiceList = mapOfInvoice.get(caseId);
            Case ca = mapOfCase.get(caseId);
            for(Invoices__c i : invoiceList)
            {
                String invoiceNumber = i.temp_invoice_name__c;
                String qbId  = i.QB_Invoice_Id__c;
                if(ca.Invoice_Number_MFN__c == null )
                {
                    ca.Invoice_Number_MFN__c = '';
                }
                if(  ! ca.Invoice_Number_MFN__c.containsIgnoreCase(invoiceNumber) )
                {
                    String invoiceMFN = ca.Invoice_Number_MFN__c + ', ' + invoiceNumber; 
                    if(invoiceMFN.length() < 255)
                    {
                        ca.Invoice_Number_MFN__c  = invoiceMFN;
                    }
                }
                if(ca.Invoice_Number_MFN__c != null && ca.Invoice_Number_MFN__c.contains( qbId ) )
                {
                    ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.remove(qbId);
                }
                if(ca.Invoice_Number_MFN__c.startsWith(',')) {  ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.removeStart(',');
                                                             }
                if(ca.Invoice_Number_MFN__c.endsWith(','))  {  ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.removeEnd(',');
                                                            }
                ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(',  ,', ',');
                ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(', ,', ',');
                ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(',', ', ');
                ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll('  ', ' ');
                ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(',,', ',');
                
            }
            casetoupdate.add(ca);
        }
        System.debug('cases'+casetoupdate[0]);
        System.debug('casesSize'+casetoupdate.size());
        update casetoupdate;
    }
    
    global  void finish(Database.BatchableContext BC)
    {
        
    }
    
    
}