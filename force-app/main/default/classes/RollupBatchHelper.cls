global class RollupBatchHelper   implements Database.Batchable<String>, Database.AllowsCallouts {

    
    global list<String> caseIds;
    global RollupBatchHelper(list<String> tempcaseIds)
    {
       caseIds =  tempcaseIds;
    }
        
        
        
    global list<String> start(Database.BatchableContext BC)
    {
       return caseIds; 
    }
    
     global void execute(Database.BatchableContext BC, List<String> caseIdList)
     {
         Map<Id,Double> mapOfInvoiceAmount = new Map<Id,Double>();
         Map<Id,Double> mapOfInvoiceCount = new Map<Id,Double>();
         Map<Id,Double> mapOfPaidInvoiceCount = new Map<Id,Double>();
         Map<Id,Double> mapOfVoidInvoiceCount = new Map<Id,Double>();
         Map<Id,Date> mapOfInvoiceDate = new Map<Id,Date>();
         Map<Id,Double> mapOfBillBalance = new Map<Id,Double>();
         Map<Id,Double> mapOfBillTotalAmt = new Map<Id,Double>();
         Map<Id,Double> mapOfBillCount = new Map<Id,Double>();
         Map<Id,Double> mapOfBillPaidCount = new Map<Id,Double>();
         Map<Id,Double> mapOfBillVoidCount = new Map<Id,Double>();
         Map<Id,Double> mapOfBillPartialPaidCount = new Map<Id,Double>();
         
         list<AggregateResult> agrsResult =[select Case__c,sum(Amount__c) amt from Invoices__c 
                                                      WHERE Case__c in:caseIdList group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Double amount  = (Double) agrs.get('amt');
             mapOfInvoiceAmount.put(caseId, amount);
         }
         
         agrsResult =[select Case__c,Count(Id) num from Invoices__c 
                                                      WHERE Case__c in:caseIdList group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfInvoiceCount.put(caseId, num);
         }
         
          agrsResult =[select Case__c,Count(Id) num from Invoices__c 
                                                      WHERE Case__c in:caseIdList AND Invoice_Status__c='Paid' group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfPaidInvoiceCount.put(caseId, num);
         }
         
         agrsResult =[select Case__c,Count(Id) num from Invoices__c 
                                                      WHERE Case__c in:caseIdList AND Invoice_Status__c='Void' group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfVoidInvoiceCount.put(caseId, num);
         }
         
         agrsResult =[select Case__c,Min(Invoice_Date__c) dt from Invoices__c 
                                                      WHERE Case__c in:caseIdList group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Date num  = Date.valueOf(agrs.get('dt')) ;
             mapOfInvoiceDate.put(caseId, num);
         }
         
        agrsResult =[select Case__c,SUM(Balance__c) amt from QBO_Bill__c 
                                                      WHERE Case__c in:caseIdList group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Double amt  = Double.valueOf(agrs.get('amt')) ;
             mapOfBillBalance.put(caseId, amt);
         }
         
           agrsResult =[select Case__c,SUM(Bill_Total__c) amt from QBO_Bill__c 
                                                      WHERE Case__c in:caseIdList group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Double amt  = Double.valueOf(agrs.get('amt')) ;
             mapOfBillTotalAmt.put(caseId, amt);
         }
         
         
           agrsResult =[select Case__c,Count(Id) num from QBO_Bill__c 
                                                      WHERE Case__c in:caseIdList group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfBillCount.put(caseId, num);
         }
         
            agrsResult =[select Case__c,Count(Id) num from QBO_Bill__c 
                                                      WHERE Case__c in:caseIdList AND Bill_Status__c='Paid' group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfBillPaidCount.put(caseId, num);
         }
         
         agrsResult =[select Case__c,Count(Id) num from QBO_Bill__c 
                                                      WHERE Case__c in:caseIdList AND Bill_Status__c='Void' group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfBillVoidCount.put(caseId, num);
         }
         
         agrsResult =[select Case__c,Count(Id) num from QBO_Bill__c 
                                                      WHERE Case__c in:caseIdList AND Bill_Status__c='Partial Paid' group by Case__c];
         for(AggregateResult  agrs: agrsResult)
         {
             Id caseId  = (id) agrs.get('Case__c'); 
             Integer num  = Integer.valueOf(agrs.get('num')) ;
             mapOfBillPartialPaidCount.put(caseId, num);
         }
         
         
         Map<ID, Case> caseMap = new Map<ID, Case>([SELECT Id,Invoice_Amount_Roll_Up__c,Invoice_Count__c,Invoice_Count_Paid__c
                                                FROM Case WHERE id in :caseIdList For Update]);
        
         list<Case> casestoUpdate = new list<Case>();
         
         for(Id caseId : caseMap.keySet() )
         {
             Case cs = caseMap.get(caseId);
             cs = invoiceTriggerHandler.caseRollUpBlank(cs);
             if(mapOfInvoiceAmount.keySet().contains(caseId))
             {
                 cs.Invoice_Amount_Roll_Up__c = mapOfInvoiceAmount.get(caseId);
             }
             if(mapOfInvoiceCount.keySet().contains(caseId))
             {
                 cs.Invoice_Count__c = mapOfInvoiceCount.get(caseId);
             }
             if(mapOfPaidInvoiceCount.keySet().contains(caseId))
             {
                 cs.Invoice_Count_Paid__c = mapOfPaidInvoiceCount.get(caseId);
             }
             if(mapOfVoidInvoiceCount.keySet().contains(caseId))
             {
                 cs.Invoice_Count_Void__c = mapOfVoidInvoiceCount.get(caseId);
             }
             if(mapOfInvoiceDate.keySet().contains(caseId))
             {
                 cs.Oldest_Invoice_Date__c = mapOfInvoiceDate.get(caseId);
             }
             if(mapOfBillBalance.keySet().contains(caseId))
             {
                 cs.Balance_Remaining_Roll_Up_Summary__c = mapOfBillBalance.get(caseId);
             }
             if(mapOfBillTotalAmt.keySet().contains(caseId))
             {
                 cs.Bill_Amount_Roll_Up__c = mapOfBillTotalAmt.get(caseId);
             }
             if(mapOfBillCount.keySet().contains(caseId))
             {
                 cs.Bill_Count__c = mapOfBillCount.get(caseId);
             }
             if(mapOfBillPaidCount.keySet().contains(caseId))
             {
                 cs.Bill_Count_Paid__c = mapOfBillPaidCount.get(caseId);
             }
             if(mapOfBillVoidCount.keySet().contains(caseId))
             {
                 cs.Bill_Count_Void__c = mapOfBillVoidCount.get(caseId);
             }
             if(mapOfBillPartialPaidCount.keySet().contains(caseId))
             {
                 cs.Bill_Count_Partial_Paid__c = mapOfBillPartialPaidCount.get(caseId);
             }
             casestoUpdate.add(cs);
         }
         System.debug('casestoUpdate=>'+casestoUpdate);
         update casestoUpdate;
         
         
         
     }
    
    global void finish(Database.BatchableContext BC) {
       
    }
    
}