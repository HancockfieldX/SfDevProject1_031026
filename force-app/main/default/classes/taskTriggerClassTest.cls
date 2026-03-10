@isTest
public class taskTriggerClassTest {
    @isTest
    public static void testMethodTask(){
        addUtilityClass.addAccountTest();
        case c = new case();
        c.claim__c = '500';
        c.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        insert c;
        task t = new Task();
        t.Task_Automation__c = True;
        t.ActivityDate = date.today();
        t.WhatId = c.Id;
        insert t;
        t.ActivityDate = date.today() +1;
        update t;
        t.Description = 'Hello';
        update t;
        system.assertEquals('Hello', [Select work_plan__c from case where ID =:t.WhatId].work_plan__c);
    }
}