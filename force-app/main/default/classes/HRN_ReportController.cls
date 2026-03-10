public with sharing class HRN_ReportController {
    
    @AuraEnabled(cacheable=true)
    public static List<Invoices__c> getInvoicesByDateRange(Date startDate, Date endDate) {
        if (startDate == null || endDate == null) return new List<Invoices__c>();
        return [
            SELECT Id, Name, Invoice_Date__c, Amount__c,
            Claim_Number__c, Amount_Paid__c, 
            Invoice_Status__c, Invoice_To__c, Engineering__c, 
            Engineering__r.Name, Managed_Repair_Network__r.Name, 
            Managed_Repair_Network__c, Account_Name__c, Assignment_Type__c,
            CreatedDate
            FROM Invoices__c
            WHERE Invoice_Date__c >= :startDate AND Invoice_Date__c <= :endDate
            ORDER BY Invoice_Date__c DESC
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<QBO_Bill__c> getBillsByDateRange(Date startDate, Date endDate) {
        if (startDate == null || endDate == null) return new List<QBO_Bill__c>();
        return [
            SELECT Id,Invoice__r.Claim_Number__c, Name, Invoice__r.Name, 
            Invoice__c, Bill_Payment_Total_Amount__c,Bill_Total__c, Bill_Status__c, 
            Bill_Number__c, Managed_Repair_Network__c, Managed_Repair_Network__r.Name, 
            Engineering__c, Engineering__r.Name, Invoice__r.Account_Name__c, Type__c,
            CreatedDate
            FROM QBO_Bill__c 
            WHERE CreatedDate >= :startDate AND CreatedDate <= :endDate
            ORDER BY CreatedDate DESC
        ];
    }
}