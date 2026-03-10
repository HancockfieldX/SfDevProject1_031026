public class QboAdjustBillController {
    public Case caseObj { get; set; }
    public Id caseId { get; set; }
    
    public QboAdjustBillController(ApexPages.StandardController controller) {
        caseObj =  (Case) controller.getRecord();
        caseId = caseObj.Id;
        System.debug('The case record: ' + caseObj);
    }
    
   /* public PageReference adjustBill() { 
        Case caseObj = [select id,  Adjust_Bill_amount__c, vendor_pay_to__r.qb_vendor_id__c, PRN_Program_Fee__c from case where id=:caseId];
        qbo_bill__c billObj = [select qb_bill_Id__c from qbo_bill__c where Case__c=:caseObj.Id LIMIT 1];
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
        if(caseObj.Adjust_Bill_amount__c!=null && billObj!=null) {
            updateQbBillAmount(caseObj, billObj, connectSettingInfos, getFeeAmount(caseObj));
            QboBillHelper.updateBillObject(billObj, getFeeAmount(caseObj));
        }        
        PageReference pageRef = new PageReference('/'+caseId);
        pageRef.setRedirect(true);
        return pageRef;
    }
    
    public static void updateQbBillAmount(Case caseObj, Qbo_bill__c billObj, List<Quickbooks_Connect__c> connectSettingInfos, List<decimal> amt) {
        String endPoint = Label.QboUrl+'/bill';
        String syncToken = qboBillHelper.getSyncToken(qboExtension.getQboInfo(endPoint+'/'+billObj.qb_bill_Id__c, 'bill', connectSettingInfos, 'GET', ''));
        String syncToken1 = qboExtension.getQboInfo(endPoint, 'bill', connectSettingInfos, 'POST', getUpdateBody(billObj.qb_bill_id__c, caseObj.vendor_pay_to__r.qb_vendor_id__c, syncToken, amt));
    }
    
    public static List<decimal> getFeeAmount(Case caseObj) {
        List<decimal> amounts = new List<decimal>();
        amounts.add(caseObj.Adjust_Bill_amount__c);
        amounts.add(-(caseObj.Adjust_Bill_amount__c * caseObj.PRN_Program_Fee__c)/100);
        return amounts;
    }
    
    public static string getUpdateBody(String billId, String vendorId, String syncToken, List<decimal> amt) {
        return '{'+
            '"SyncToken": "'+syncToken+'",' +
            '"Id": "'+billId+'",'+
            '"Line": [{'+
            '"ItemBasedExpenseLineDetail": {'+
            '"ItemRef": {'+
            '"value": "'+QboBillHelper.firstLineId+'"'+
            '},'+
            '"Qty": "1"'+
            '},'+
            '"DetailType": "ItemBasedExpenseLineDetail",'+
            '"Amount": "'+amt[0]+'",'+
            '"Id": "1"'+               
            '},{'+
            '"ItemBasedExpenseLineDetail": {'+
            '"ItemRef": {'+
            '"value": "'+QboBillHelper.secondLineId+'"'+
            '},'+
            '"Qty": "-1"'+
            '},'+
            '"DetailType": "ItemBasedExpenseLineDetail",'+
            '"Amount": "'+amt[1]+'",'+
            '"Id": "2"'+  
            '}],'+
            '"VendorRef": {'+
            '"value": "'+vendorId+'"'+
            '}'+
            '}';
    }  */
}