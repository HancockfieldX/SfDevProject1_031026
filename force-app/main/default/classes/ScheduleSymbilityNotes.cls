global class ScheduleSymbilityNotes  implements Schedulable{

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new SymbilityNotesBatch(), 1);
    }
}