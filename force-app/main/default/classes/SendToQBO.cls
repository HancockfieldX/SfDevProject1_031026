public class SendToQBO implements Queueable, Database.AllowsCallouts {
    
    public list<String> cases = new list<String>();
    
    public SendToQBO(list<String> qbCases) {
        cases = qbCases;
    }
    public void execute(QueueableContext context) {
       
        for(String csId : cases) {
            MRNQboHandler.sendToQbo(csId);
        }
        
    }
}