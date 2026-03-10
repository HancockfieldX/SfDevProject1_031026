global class ScheduleHancockRequests implements Schedulable{

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new HancockRequestsBatch(), 1);
    }
}