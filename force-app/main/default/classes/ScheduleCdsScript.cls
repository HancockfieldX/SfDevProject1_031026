global class ScheduleCdsScript implements Schedulable  {

    global void execute(SchedulableContext SC) {
        Database.executeBatch( new CDSBatchScript(),1 );
    }
}