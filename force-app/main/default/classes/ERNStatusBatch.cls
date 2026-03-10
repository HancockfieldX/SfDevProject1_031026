public class ERNStatusBatch implements Database.Batchable<Id>, Schedulable{
    
    private Integer lastMinutes=1440;
    
    public ERNStatusBatch(){}
    
    public ERNStatusBatch(Integer minutes){
        this.lastMinutes = minutes;
    }
    
    public void execute(SchedulableContext SC) {
        // cron expression "0 0/15 0 ? * * *"
        // String sch = '20 30 8 10 2 ?';
        //String jobID = System.schedule('Merge Job', sch, m);
        Database.executeBatch(new ERNStatusBatch(),1);
    }
    
    public Set<Id> start(Database.BatchableContext bc){
        Set<Id> mRNSet = new Set<Id>();
        for(QBO_Bill__c bill : [select invoice__r.Engineering__c 
                                FROM QBO_Bill__c 
                                WHERE invoice__r.Engineering__r.Status__c  in ('Awaiting Payment','Ready to Pay','Invoiced')
                                AND invoice__r.Engineering__r.id != NULL
                                AND (LastModifiedDate >: DateTime.now().addMinutes(-this.lastMinutes) OR invoice__r.LastModifiedDate >: DateTime.now().addMinutes(-this.lastMinutes))
                                //AND (LastModifiedDate = THIS_YEAR OR invoice__r.LastModifiedDate = THIS_YEAR)
                                ORDER BY invoice__r.Engineering__c]){
                                    mRNSet.add(bill.invoice__r.Engineering__c)  ;
                                }
        for(Invoices__c invoice : [SELECT Invoice_Status__c ,Engineering__c,Engineering__r.Status__c, 
                                   (SELECT Id,Bill_Status__c FROM QBO_Bills__r) 
                                   FROM Invoices__c 
                                   where Engineering__c!=null
                                   AND Engineering__r.Status__c  in ('Awaiting Payment','Ready to Pay','Invoiced')
                                   AND LastModifiedDate >: DateTime.now().addMinutes(-this.lastMinutes)
                                   //AND LastModifiedDate = THIS_YEAR
                                   ORDER BY Engineering__c]){
                                       mRNSet.add(invoice.Engineering__c)  ;   
                                   }
        return mRNSet;
    }
    
    public void execute(Database.BatchableContext bc, List<Id> records){
        List<Invoices__c> invoices = [select Engineering__c, Engineering__r.Status__c,Name
                                      ,Invoice_Status__c,CreatedDate
                                      ,LastModifiedDate, Engineering__r.id, Engineering__r.name,  
                                      (select id,Bill_Status__c from QBO_Bills__r)  
                                      FROM Invoices__c
                                      WHERE Engineering__c =: records[0]
                                      ORDER BY Engineering__c];
        
        Map<Id,Engineering__c> readyToPay = new Map<Id,Engineering__c>();
        Map<Id,Engineering__c> awaitingPay = new Map<Id,Engineering__c>();
        Map<Id,Engineering__c> closedENG = new Map<Id,Engineering__c>();
        Map<Id,Engineering__c> jobInMRN = new Map<Id,Engineering__c>();
        
        for(Invoices__c inv : invoices){
            if(!inv.QBO_Bills__r.isEmpty()){
                for(QBO_Bill__c bill : inv.QBO_Bills__r){
                    if(inv.Invoice_Status__c=='Paid' && (bill.Bill_Status__c=='UnPaid' || bill.Bill_Status__c=='Not Paid' || bill.Bill_Status__c=='Partial Paid') ){
                        readyToPay.put(inv.Engineering__c,new Engineering__c(Id=inv.Engineering__c,Status__c='Ready To Pay'));
                        awaitingPay.remove(inv.Engineering__c);
                        closedENG.remove(inv.Engineering__c);
                        System.debug('readyToPay : '+inv.Engineering__c);
                    }else if(!readyToPay.containsKey(inv.Engineering__c) && (inv.Invoice_Status__c=='UnPaid' || inv.Invoice_Status__c=='Not Paid'|| inv.Invoice_Status__c=='Partial Paid' ) && (bill.Bill_Status__c=='UnPaid' || bill.Bill_Status__c=='Not Paid' || bill.Bill_Status__c=='Paid' || bill.Bill_Status__c=='Partial Paid' )  ){
                        awaitingPay.put(inv.Engineering__c,new Engineering__c(Id=inv.Engineering__c,Status__c='Awaiting Payment'));
                        closedENG.remove(inv.Engineering__c);
                        System.debug('awaitingPay : '+inv.Engineering__c);
                    }else if(!readyToPay.containsKey(inv.Engineering__c) && !awaitingPay.containsKey(inv.Engineering__c) && ((bill.Bill_Status__c=='Paid' && inv.Invoice_Status__c=='Paid') || ((bill.Bill_Status__c=='Void' || bill.Bill_Status__c=='Voided') && (inv.Invoice_Status__c =='Void' || inv.Invoice_Status__c =='Voided')))){
                        System.debug('closedENG : '+inv.Engineering__c);
                        closedENG.put(inv.Engineering__c,new Engineering__c(Id=inv.Engineering__c,Status__c='Closed'));
                    }
                }
            }
            else if((inv.Invoice_Status__c =='UnPaid' || inv.Invoice_Status__c =='Not Paid') && !awaitingPay.containskey(inv.Engineering__c) && !readyToPay.containskey(inv.Engineering__c)){
                System.debug('awaitingPay : '+inv.Engineering__c);
                closedENG.remove(inv.Engineering__c);
                awaitingPay.put(inv.Engineering__c, new Engineering__c(Id=inv.Engineering__c,Status__c='Awaiting Payment'));
            }else if((inv.Invoice_Status__c =='Paid' && (inv.Invoice_Status__c =='Void' || inv.Invoice_Status__c =='Voided'))&& !awaitingPay.containskey(inv.Engineering__c) && !readyToPay.containskey(inv.Engineering__c)){
                System.debug('closedENG : '+inv.Engineering__c);
                closedENG.put(inv.Engineering__c, new Engineering__c(Id=inv.Engineering__c,Status__c='Closed'));
            }else if(!awaitingPay.containskey(inv.Engineering__c) && !readyToPay.containskey(inv.Engineering__c) && !closedENG.containskey(inv.Engineering__c)){
                System.debug('jobInMRN : '+inv.Engineering__c);
                //closedENG.remove(inv.Engineering__c);
                //jobInMRN.put(inv.Engineering__c, new Engineering__c(Id=inv.Engineering__c,Status__c='Job In Progress'));
            }
        }
        System.debug(closedENG.values());
        for(Invoices__c inv : invoices){
            if(readyToPay.containsKey(inv.Engineering__c) && inv.Engineering__r.Status__c == 'Ready To Pay')
                readyToPay.remove(inv.Engineering__c);
            if(closedENG.containsKey(inv.Engineering__c) && inv.Engineering__r.Status__c == 'Closed')
                closedENG.remove(inv.Engineering__c);
            if(awaitingPay.containsKey(inv.Engineering__c) && inv.Engineering__r.Status__c == 'Awaiting Payment')
                awaitingPay.remove(inv.Engineering__c);
            //if(jobInMRN.containsKey(inv.Engineering__c) && inv.Engineering__r.Status__c == 'Job In Progress')
            //	jobInMRN.remove(inv.Engineering__c);
            
        }
        if(!readyToPay.isEmpty())
        	UPDATE readyToPay.values();
        if(!closedENG.isEmpty())
            UPDATE closedENG.values();
        if(!awaitingPay.isEmpty())
            UPDATE awaitingPay.values();
        //if(!jobInMRN.isEmpty())
            //UPDATE jobInMRN.values();
    }
    
    public void finish(Database.BatchableContext bc){}
}