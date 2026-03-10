global class CDSScheduler implements Schedulable{
    global void execute(SchedulableContext sc){
        //Scheduled to run CDS api every 15 mins
        CDSWebService.runCDSAPI();
    }
}