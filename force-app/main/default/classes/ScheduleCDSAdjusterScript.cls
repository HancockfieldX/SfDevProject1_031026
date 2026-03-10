global class ScheduleCDSAdjusterScript implements Schedulable  {

    global void execute(SchedulableContext SC) {
        Database.executeBatch( new CDSAdjusterScript(),1 );
    }
}