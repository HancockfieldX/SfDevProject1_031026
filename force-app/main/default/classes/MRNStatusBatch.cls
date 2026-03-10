public class MRNStatusBatch implements Database.Batchable<Id>, Schedulable{
    private Integer lastMinutes=1440;
    
    public MRNStatusBatch(){}
    
    public MRNStatusBatch(Integer minutes){
        this.lastMinutes = minutes;
    }
    
    public void execute(SchedulableContext SC) {
        // cron expression "0 0/15 0 ? * * *"
        // String sch = '20 30 8 10 2 ?';
		//String jobID = System.schedule('Merge Job', sch, m);
        Database.executeBatch(new MRNStatusBatch(),1);
    }
    
    public Set<Id> start(Database.BatchableContext bc){
        Set<Id> mRNSet = new Set<Id>();
        for(QBO_Bill__c bill : [select invoice__r.Managed_Repair_Network__c 
                FROM QBO_Bill__c 
                WHERE invoice__r.Managed_Repair_Network__r.PRN_Claim_Status__c NOT in ('Closed','Job Not Sold','Job in Progress','Closed','Estimate Approved','Estimate in QA',
                                                                            'Job Start Pending','Pending Client Approval','QA Revisions Pending','Subrogation') 
                AND invoice__r.Managed_Repair_Network__r.id != NULL
                AND (LastModifiedDate >: DateTime.now().addMinutes(-this.lastMinutes) OR invoice__r.LastModifiedDate >: DateTime.now().addMinutes(-this.lastMinutes))
                AND invoice__r.Managed_Repair_Network__r.PRN_Job_Completed__c = true 
                                ORDER BY invoice__r.Managed_Repair_Network__c]){
                                  mRNSet.add(bill.invoice__r.Managed_Repair_Network__c);
                                }
        for(Invoices__c invoice : [select Managed_Repair_Network__c 
                FROM Invoices__c
                WHERE Managed_Repair_Network__r.PRN_Claim_Status__c NOT in ('Closed','Job Not Sold','Job in Progress','Closed','Estimate Approved','Estimate in QA',
                                                                            'Job Start Pending','Pending Client Approval','QA Revisions Pending','Subrogation') 
                AND Managed_Repair_Network__r.id != NULL
                AND LastModifiedDate >: DateTime.now().addMinutes(-this.lastMinutes)
                AND Managed_Repair_Network__r.PRN_Job_Completed__c = true 
                                   ORDER BY Managed_Repair_Network__c]){
                                    mRNSet.add(invoice.Managed_Repair_Network__c)  ;   
                                   }
        return mRNSet;
    }
    
    public void execute(Database.BatchableContext bc, List<Id> records){
        List<Invoices__c> invoices = [select Managed_Repair_Network__c, Managed_Repair_Network__r.PRN_Claim_Status__c,Name,Invoice_Status__c,CreatedDate
                                      ,LastModifiedDate, Managed_Repair_Network__r.id, Managed_Repair_Network__r.name,  
                                      (select id,Bill_Status__c from QBO_Bills__r)  
                                      FROM Invoices__c
                                      WHERE Managed_Repair_Network__c =: records[0]
                                      ORDER BY Managed_Repair_Network__c];
        Map<Id,Managed_Repair_Network__c> readyToPay = new Map<Id,Managed_Repair_Network__c>();
        Map<Id,Managed_Repair_Network__c> awaitingPay = new Map<Id,Managed_Repair_Network__c>();
        Map<Id,Managed_Repair_Network__c> closedMRN = new Map<Id,Managed_Repair_Network__c>();
        Map<Id,Managed_Repair_Network__c> jobInMRN = new Map<Id,Managed_Repair_Network__c>();
        
        for(Invoices__c inv : invoices){
            if(!inv.QBO_Bills__r.isEmpty()){
                for(QBO_Bill__c bill : inv.QBO_Bills__r){
                    if(inv.Invoice_Status__c=='Paid' && (bill.Bill_Status__c=='UnPaid' || bill.Bill_Status__c=='Not Paid' || bill.Bill_Status__c=='Partial Paid') ){
                        readyToPay.put(inv.Managed_Repair_Network__c,new Managed_Repair_Network__c(Id=inv.Managed_Repair_Network__c,PRN_Claim_Status__c='Ready To Pay'));
                        awaitingPay.remove(inv.Managed_Repair_Network__c);
                        closedMRN.remove(inv.Managed_Repair_Network__c);
                        System.debug('readyToPay : '+inv.Managed_Repair_Network__c);
                    }else if(!readyToPay.containsKey(inv.Managed_Repair_Network__c) && (inv.Invoice_Status__c=='UnPaid' || inv.Invoice_Status__c=='Not Paid'|| inv.Invoice_Status__c=='Partial Paid' ) && (bill.Bill_Status__c=='UnPaid' || bill.Bill_Status__c=='Not Paid' || bill.Bill_Status__c=='Paid' || bill.Bill_Status__c=='Partial Paid' )  ){
                        awaitingPay.put(inv.Managed_Repair_Network__c,new Managed_Repair_Network__c(Id=inv.Managed_Repair_Network__c,PRN_Claim_Status__c='Awaiting Payment'));
                        closedMRN.remove(inv.Managed_Repair_Network__c);
                        System.debug('awaitingPay : '+inv.Managed_Repair_Network__c);
                    }else if(!readyToPay.containsKey(inv.Managed_Repair_Network__c) && !awaitingPay.containsKey(inv.Managed_Repair_Network__c) && ((bill.Bill_Status__c=='Paid' && inv.Invoice_Status__c=='Paid') || (bill.Bill_Status__c=='Void' && inv.Invoice_Status__c=='Void'))){
                        System.debug('closedMRN : '+inv.Managed_Repair_Network__c);
                        closedMRN.put(inv.Managed_Repair_Network__c,new Managed_Repair_Network__c(Id=inv.Managed_Repair_Network__c,PRN_Claim_Status__c='Closed',Closure_Reason__c='Other (Please explain the reason)'));
                    }
                }
            }
            else if((inv.Invoice_Status__c =='UnPaid' || inv.Invoice_Status__c =='Not Paid') 
                    && !awaitingPay.containskey(inv.Managed_Repair_Network__c) 
                    && !readyToPay.containskey(inv.Managed_Repair_Network__c)){
                       closedMRN.remove(inv.Managed_Repair_Network__c);
                System.debug('awaitingPay : '+inv.Managed_Repair_Network__c);
                awaitingPay.put(inv.Managed_Repair_Network__c, new Managed_Repair_Network__c(Id=inv.Managed_Repair_Network__c,PRN_Claim_Status__c='Awaiting Payment'));
            }else if((inv.Invoice_Status__c =='Paid' || inv.Invoice_Status__c =='Void' )
                     && !awaitingPay.containskey(inv.Managed_Repair_Network__c) 
                     && !readyToPay.containskey(inv.Managed_Repair_Network__c)){
                System.debug('closedMRN : '+inv.Managed_Repair_Network__c);
                closedMRN.put(inv.Managed_Repair_Network__c, new Managed_Repair_Network__c(Id=inv.Managed_Repair_Network__c,PRN_Claim_Status__c='Closed',Closure_Reason__c='Other (Please explain the reason)'));
            }else if(!awaitingPay.containskey(inv.Managed_Repair_Network__c) && !readyToPay.containskey(inv.Managed_Repair_Network__c) && !closedMRN.containskey(inv.Managed_Repair_Network__c)){
                System.debug('jobInMRN : '+inv.Managed_Repair_Network__c);
                //closedMRN.remove(inv.Managed_Repair_Network__c);
                //jobInMRN.put(inv.Managed_Repair_Network__c, new Managed_Repair_Network__c(Id=inv.Managed_Repair_Network__c,PRN_Claim_Status__c='Job In Progress'));
            }
        }
        
        for(Invoices__c inv : invoices){
            if(readyToPay.containsKey(inv.Managed_Repair_Network__c) && inv.Managed_Repair_Network__r.PRN_Claim_Status__c == 'Ready To Pay')
                readyToPay.remove(inv.Managed_Repair_Network__c);
            if(closedMRN.containsKey(inv.Managed_Repair_Network__c) && inv.Managed_Repair_Network__r.PRN_Claim_Status__c == 'Closed')
                closedMRN.remove(inv.Managed_Repair_Network__c);
            if(awaitingPay.containsKey(inv.Managed_Repair_Network__c) && inv.Managed_Repair_Network__r.PRN_Claim_Status__c == 'Awaiting Payment')
                awaitingPay.remove(inv.Managed_Repair_Network__c);
            //if(jobInMRN.containsKey(inv.Managed_Repair_Network__c) && inv.Managed_Repair_Network__r.PRN_Claim_Status__c == 'Job In Progress')
            //	jobInMRN.remove(inv.Managed_Repair_Network__c);
            
        }
        UPDATE readyToPay.values();
        UPDATE closedMRN.values();
        UPDATE awaitingPay.values();
       // UPDATE jobInMRN.values();
    }
    
    public void finish(Database.BatchableContext bc){}
}