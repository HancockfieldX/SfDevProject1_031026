global class ScheduleCasesVendors   implements Schedulable  {
    
    global void execute(SchedulableContext SC)
    {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        list<Case> cases = [SELECT Id,Vendor_Assignment_File_Issue_Refresh__c FROM Case 
                            WHERE RecordTypeId=:mrnRecordTypeId AND Vendor_Assignment_File_Issue_Refresh__c=true Limit 30 for Update];
        for(Case cs:cases)
        {
            cs.Vendor_Assignment_File_Issue_Refresh__c = false;
           
        }
        if(cases.size()>0)
        {
            update cases;
        }
        
    }
}