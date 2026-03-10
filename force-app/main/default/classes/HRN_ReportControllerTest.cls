@isTest
public class HRN_ReportControllerTest {

    @isTest
    public static void getDataReportTest() {
        Date startDate = System.today().addDays(-10);
        Date endDate = System.today();

        List<Invoices__c> invoices = HRN_ReportController.getInvoicesByDateRange(startDate, endDate);
        List<QBO_Bill__c> bills = HRN_ReportController.getBillsByDateRange(startDate, endDate);
    }
}