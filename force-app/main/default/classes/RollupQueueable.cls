public class RollupQueueable implements Queueable { 
    
    public list<String> caseIds;
    
    public RollupQueueable(list<String> tempcaseIds)
    {
        caseIds = tempcaseIds;
    }
    
    public void execute(QueueableContext context) { 
        System.debug('caseIds=>'+caseIds);
         Database.executeBatch( new RollupBatchHelper(caseIds), 20);
    }
}