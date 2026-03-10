public class QboAdjustInvoiceController {
    public Case cas { get; set; }
    public Id caseId { get; set; }
    
    public QboAdjustInvoiceController(ApexPages.StandardController controller) {
        cas =  (Case) controller.getRecord();
        caseId = cas.Id;
        System.debug('The case record: ' + cas); 
    }
	/*
    public PageReference adjustInvoice() {
        Case caseObj = [select id, Adjust_Invoice__c, Adjust_Invoice_amount__c, Service_Provider_Billing__r.qb_customer_id__c,Service_Provided__c
                        FROM Case where id=:caseId]; 
        Invoices__c invObj = [select qb_Invoice_Id__c from invoices__c where qb_Invoice_Id__c=:caseObj.Adjust_Invoice__c];
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
		String emailTime = updateQbInvoiceAmount(caseObj, invObj, connectSettingInfos);
        QboExtentionHelper.updateInvAmt(invObj, caseObj.Adjust_Invoice_amount__c, emailTime);
        PageReference pageRef = new PageReference('/'+caseId);
        pageRef.setRedirect(true);
        return pageRef;
    }
    
    public static string updateQbInvoiceAmount(Case caseObj, Invoices__c invObj, List<Quickbooks_Connect__c> connectSettingInfos) {
        String endPoint = Label.QboUrl+'/invoice';
        String syncToken = qboExtension.getSyncToken(qboExtension.getQboInfo(endPoint+'/'+invObj.qb_Invoice_Id__c, 'invoice', connectSettingInfos, 'GET', ''));
        Map<string, string> invoiceInfo = new Map<string, string>();
        invoiceInfo.put('Amount', '50');
        invoiceInfo.put('Qty', '1');
        invoiceInfo.put('UnitPrice', '10');
        invoiceInfo.put('ServiceDate', String.valueOf( Date.today() ));
        invoiceInfo.put('productId', 'prodId');
        invoiceInfo.put('productDescription', 'productDescription');
        invoiceInfo.put('productName', caseObj.Service_Provided__c);
        String syncToken1 = qboExtension.getQboInfo(endPoint, 'invoice', connectSettingInfos, 'POST', qboExtension.getInvLine( invoiceInfo , syncToken, invObj.qb_Invoice_Id__c));
        return sendInvoiceToCustomer(caseObj, invObj.qb_Invoice_Id__c, connectSettingInfos);
    }
    
    public static String sendInvoiceToCustomer(Case caseObj, String qbInvoiceId, List<Quickbooks_Connect__c> connectSettingInfos) {
        QboExtension.getCustomerEmail(caseObj.Service_Provider_Billing__r.qb_customer_id__c, connectSettingInfos);
        String qbEmailTime = QboExtension.sendEmail(qbInvoiceId, connectSettingInfos);
        update connectSettingInfos[0];
        return qbEmailTime;
    }
*/
}