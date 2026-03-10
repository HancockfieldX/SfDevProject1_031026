global class ScheduleCasesUpdate  implements Schedulable {

    global void execute(SchedulableContext SC)
    {
        Id enggRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        list<Case> cases = [SELECT Id, Run_Texting_Scheduler__c, Date_and_Time_of_Inspection_AM_Message__c,
                            Date_and_Time_of_Inspection_PM_Message__c FROM Case 
                            WHERE RecordTypeId=:enggRecordTypeId AND Run_Texting_Scheduler__c=true];
        for(Case cs:cases)
        {
            cs.Run_Texting_Scheduler__c = false;
            if( cs.Date_and_Time_of_Inspection_AM_Message__c != null )
            {
                cs.Date_and_Time_of_Inspection_AM_Message__c = cs.Date_and_Time_of_Inspection_AM_Message__c.addMinutes(1);
            }
            if( cs.Date_and_Time_of_Inspection_PM_Message__c != null )
            {
                cs.Date_and_Time_of_Inspection_PM_Message__c = cs.Date_and_Time_of_Inspection_PM_Message__c.addMinutes(1);
            }
        }
        if(cases.size()>0)
        {
            update cases;
        }
        
    }
}