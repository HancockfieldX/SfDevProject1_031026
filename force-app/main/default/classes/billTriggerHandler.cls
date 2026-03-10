public class billTriggerHandler {
    
    public static void onBeforeInsert(List<QBO_Bill__c> newList) {
        checkStatusVoidSetAmountZero(newList,New Map<Id, QBO_Bill__c>(),true);
    }
    
    public static void onBeforeUpdate(List<QBO_Bill__c> newList, Map<Id, QBO_Bill__c> oldMap) {
        checkStatusVoidSetAmountZero(newList,oldMap,false);
    }
    
    
    public static void onAfterInsert(List<QBO_Bill__c> newList) {
        updateCaseBillInformation(newList, null);
        list<String> caseIds = new list<String>();
        for(QBO_Bill__c bill : newList)
        {
            if( bill.Case__c!=null )
            {
               caseIds.add(bill.Case__c ); 
            }
            
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) )  {
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 )  {
            invoiceTriggerHandler.updateRolluponCases(caseIds);
        }
    }
    
    public static void onAfterUpdate(List<QBO_Bill__c> newList, Map<Id, QBO_Bill__c> oldMap) {
        updateCaseBillInformation(newList, oldMap);
        list<String> caseIds = new list<String>();
        for(QBO_Bill__c bill : newList)
        {
            if( bill.Case__c!=null )
            {
               caseIds.add(bill.Case__c ); 
            }
            
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) )  {
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 )  {
            invoiceTriggerHandler.updateRolluponCases(caseIds);
        }
    }
    
    public static void onAfterDelete(List<QBO_Bill__c> newList) {
        list<String> caseIds = new list<String>();
        for(QBO_Bill__c bill : newList){
            if( bill.Case__c!=null ){
               caseIds.add(bill.Case__c ); 
            }
            
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) ){
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 ){
            invoiceTriggerHandler.updateRolluponCases(caseIds);
        }
    }
    
    public static void onAfterUnDelete(List<QBO_Bill__c> newList) {
        list<String> caseIds = new list<String>();
        for(QBO_Bill__c bill : newList) {
            if( bill.Case__c!=null ){
               caseIds.add(bill.Case__c ); 
            }
            
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) ){
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 ){
            invoiceTriggerHandler.updateRolluponCases(caseIds);
        }
    }
    
    
    private static void updateCaseBillInformation(List<QBO_Bill__c> newList, Map<Id, Qbo_bill__c> oldMap){
        Set <ID> caseToUpdate = new Set<ID>();
        for(Qbo_bill__c bil : newList){
            if(oldMap == null && bil.Case__c != Null){
                caseToUpdate.add(bil.Case__c); 
            }
            
            if(oldMap != null && bil.Case__c != Null && (bil.bill_status__c != oldMap.get(bil.Id).bill_status__c || 
                                  bil.total_amount__c != oldMap.get(bil.Id).total_amount__c || 
                                  bil.last_bill_payment_date__c != oldMap.get(bil.Id).last_bill_payment_date__c)){
                                      caseToUpdate.add(bil.Case__c);                 
                                  }
        }
        If(!caseToUpdate.IsEmpty()){
            MAP<ID, Case> newMap = new MAP<ID, Case>([Select ID, CaseNumber, Full_bill_information__c From Case Where ID IN:caseToUpdate]);
            List<Qbo_bill__c> billDataToPush = [Select ID, bill_number__c, bill_status__c, last_bill_payment_date__c, total_amount__c, case__r.full_bill_information__c From Qbo_bill__c Where case__c IN:caseToUpdate  Order by Case__c, bill_number__c ASC];
            List<Case> caselist = new List<Case>();
            integer count = 0;
            for(Qbo_bill__c i : billDataToPush){
                If(i.case__c != null){
                    case ca = newMap.get(i.case__c);
                    String billpaydate = '';
                    if(i.last_bill_payment_date__c != null){billpaydate = String.valueof(i.last_bill_payment_date__c.format());} else{billpaydate = '';}
                    if(!caselist.contains(ca)){
                        ca.full_bill_information__c = 'BILL: ' + i.bill_number__c + ' ' + i.bill_status__c + ' - Amt: $' + i.total_amount__c +  ' - BillPayDate: ' + billpaydate;   
                        caseList.add(ca);
                        count++;
                    }else {
                        system.debug(count); 
                        ca.full_bill_information__c = ca.full_bill_information__c + '\n' + 
                            'BILL: ' + i.bill_number__c + ' ' + i.bill_status__c + ' - Amt: $' + i.total_amount__c  + ' - BillPayDate: ' + billpaydate;
                        
                    }
                }
            }
            If(!caseList.IsEmpty())
                update caseList;
        }
    }
    public static void checkStatusVoidSetAmountZero(List<Qbo_bill__c> newList, Map<Id, Qbo_bill__c> oldMap, Boolean IsInsert) {
        for(Qbo_bill__c each : newList){
            If(each.Bill_Status__c != null && each.Bill_Status__c != '' && each.Bill_Status__c.toLowerCase() == 'void' && (IsInsert || ((each.Bill_Total__c != 0 && each.Bill_Total__c != oldMap.get(each.Id).Bill_Total__c) || each.Bill_Status__c != oldMap.get(each.Id).Bill_Status__c))){
                each.Bill_Total__c = 0;
            }
        }
    }
}