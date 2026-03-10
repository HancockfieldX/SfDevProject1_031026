global class ScheduleHancockBatch  implements Schedulable{

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new HancockClaimDataRefresh(), 1);
    }
}