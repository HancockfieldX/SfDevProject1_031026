global class ScheduleCasesTaskUpdate  implements Schedulable {
    
    global void execute(SchedulableContext SC)
    {
        Date d1 = Date.today();
        list<Case> cases =  [SELECT Id, Task_Due_Date__c, CaseNumber FROM Case  
                             WHERE Task_Due_Date__c = :d1 AND PRN_Claim_Status__c != 'Closed'];
        
        list<Reporting_Task_Object__c> rtos = [SELECT Id, Task_Due_Today__c, Tasks_Completed_Today__c, Date_of_Task_Report__c 
                                               FROM Reporting_Task_Object__c
                                               WHERE Date_of_Task_Report__c = :d1];
        if(rtos.size()>0)
        {
            Reporting_Task_Object__c  rto = rtos[0];
            Double task_Completed = rto.Task_Due_Today__c - cases.size(); 
            rto.Tasks_Completed_Today__c = task_Completed;
            update rto;
        }
        else
        {
            Reporting_Task_Object__c  rto = new Reporting_Task_Object__c(); 
            rto.Date_of_Task_Report__c = Date.today();
            rto.Task_Due_Today__c = cases.size();
            insert rto; 
        }
        
        
        
    }
}