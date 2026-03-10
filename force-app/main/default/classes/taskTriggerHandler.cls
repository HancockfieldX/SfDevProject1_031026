public class taskTriggerHandler {
    private static Id taskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
    
    public static void onBeforeInsert(List<Task> newList) {
        
    }
    
    public static void onBeforeUpdate(List<Task> newList, Map<Id, Task> oldMap) {
    }
    
    public static void onAfterInsert(List<Task> newList) {
    }
    
    public static void onAfterUpdate(List<Task> newList, Map<Id, Task> oldMap) {
        populateTaskDueDate(newList, oldMap);
    }
    
    private static void populateTaskDueDate(List<Task> newList,Map<ID,Task> oldMap){
        Map <ID, date> caseTaskToUpdate = new Map<ID, date>();
        Map <ID, String> caseTaskWorkPlan = new MAP<ID, String>();
        for(Task t : newList){
            if ((t.ActivityDate != oldMap.get(t.Id).ActivityDate) && t.task_automation__c == True && t.whatId.getsObjectType() == Case.sObjectType){
                caseTaskToUpdate.put(t.WhatId, t.Activitydate);
            }
                if ((t.Description != oldMap.get(t.Id).Description) && t.task_automation__c == True && t.whatId.getsObjectType() == Case.sObjectType){
                caseTaskWorkPlan.put(t.WhatId, t.Description);
            }           
        }
        List<Case> caseUpdate = new List<Case>();
        List<Case> caseUpdateWorkPlan = new List<Case>();
        for(Case c : [Select ID, task_due_date__c From Case Where ID IN:caseTaskToUpdate.keyset()]){
            c.Task_Due_Date__c = caseTaskToUpdate.get(c.id);
            caseUpdate.add(c);
        }
        if(caseUpdate.size() > 0){
            system.debug(caseUpdate);
            update caseUpdate;
        }
        for(Case cwork : [Select ID, work_plan__c From Case Where ID IN:caseTaskWorkPlan.keyset()]){
            cwork.work_plan__c = caseTaskWorkPlan.get(cwork.id);
            caseUpdateWorkPlan.add(cwork);
        }
        if(caseUpdateWorkPlan.size() > 0){
            system.debug(caseUpdateWorkPlan);
            update caseUpdateWorkPlan;
        }
    }
}