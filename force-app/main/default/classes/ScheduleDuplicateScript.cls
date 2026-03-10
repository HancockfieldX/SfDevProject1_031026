global class ScheduleDuplicateScript  implements Schedulable{

     global void execute(SchedulableContext SC) {
        Database.executeBatch(new HancockClaimDataRefresh(), 1);
    }
}