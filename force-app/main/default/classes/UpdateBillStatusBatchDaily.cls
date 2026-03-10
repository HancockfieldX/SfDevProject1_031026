global class UpdateBillStatusBatchDaily implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts{
    Map<Id,String> errorDataMapBill = New Map<Id,String>();
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = System.label.UpdateBillStatusBatchDaily_Query;
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<QBO_Bill__c> billList) {
        Map<Id,Invoices__c> invoicesToUpdate = new Map<Id,Invoices__c>();
        List<QBO_Bill__c> billsToUpdate = new List<QBO_Bill__c>();
        
        List<QBO_Bill__c> billListToProcess = [Select Id, Invoice__c, QB_Bill_ID__c,Last_Bill_Payment_Date__c,(Select Id,Bill_Payment_ID__c From Bill_Payments__r Order by LastModifiedDate Limit 1) From QBO_Bill__c Where Id IN :billList];
        
        List<Quickbooks_Connect__c> QCList = qboServiceHelper.getToken();
        If(!billListToProcess.IsEmpty()){
            for(QBO_Bill__c eachbill : billListToProcess){
                If(eachbill.QB_Bill_ID__c !='' && eachbill.QB_Bill_ID__c != null){
                    QBO_Bill__c BillObj = fetchInvoiceStatusController.getQboBillInfo(eachbill.QB_Bill_ID__c, 'Bill', QCList, eachbill);
                    If(BillObj != null){
                        billsToUpdate.add(BillObj);
                        If(eachbill.Invoice__c != Null){
                            Invoices__c InvObj = New Invoices__c();
                            InvObj.Id = eachbill.Invoice__c;
                            InvObj.Last_Payment_Date__c = BillObj.Last_Bill_Payment_Date__c;
                            invoicesToUpdate.put(eachbill.Invoice__c,InvObj);
                        }
                    }else{
                        errorDataMapBill.put(eachbill.Id,'Error Fetching Data In API');
                    }
                }else{
                    errorDataMapBill.put(eachbill.Id,'QBO Bill Id Blank.');
                }
            }
        }
        If(Test.IsRunningTest()){
            billsToUpdate.add(New QBO_Bill__c(Id = null));
        }
        if(!invoicesToUpdate.isEmpty()){
            Database.SaveResult[] updateResults= Database.Update(invoicesToUpdate.Values(), false);
        }
        if(!billsToUpdate.isEmpty()){
            Database.SaveResult[] updateResults = Database.Update(billsToUpdate, false);
            for(Database.SaveResult result : updateResults){
                If(!result.IsSuccess()){
                    for(Database.Error error : result.getErrors()){
                        String errStr = 'Error : '+error.getStatusCode() +' - '+error.getMessage();
                        errorDataMapBill.put(result.getId(),errStr);
                    }
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(System.Label.UpdateInvoiceStatusBatchDaily_Email.Split(','));
        mail.setReplyTo('noreply@hancockclaims.com');
        mail.setSenderDisplayName('Update Bill Status Batch');
        if (!errorDataMapBill.isEmpty()) {
            List<QBO_Bill__c> billList = [Select Id, Name, CreatedDate, CreatedBy.Name, Bill_Status__c, LastModifiedDate, QB_Bill_ID__c, Case__c,Case__r.Claim_Number__c, Bill_Total__c, Balance__c, Type__c From QBO_Bill__c Where Id IN : errorDataMapBill.KeySet()];
            String finalStr = 'Id, Analysis output, Name, CreatedDate, CreatedBy.Name, Bill_Status__c, LastModifiedDate, QB_Bill_ID__c, Case__c, Case__r.Claim_Number__c, Bill_Total__c, Balance__c, Type__c \n';
            String attName = 'Bill Errors' + System.now().format('yyyy-MM-dd') + '.csv';
            for(QBO_Bill__c each :billList){
                String err = errorDataMapBill.get(each.Id);
                String recordString = '"' + each.Id + '","' + err + '","' + each.Name + '","' + each.CreatedDate + '","' + each.CreatedBy.Name + '","' + each.Bill_Status__c + '","' + each.LastModifiedDate + '","' + each.QB_Bill_ID__c + '","' + each.Case__c + '","' + each.Case__r.Claim_Number__c + '","' + each.Bill_Total__c + '","' + each.Balance__c + '","' + each.Type__c + '"\n';
                finalStr = finalStr + recordString;
            }
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName(attName);
            efa.setBody(Blob.valueOf(finalStr));
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });
        }
        String msgBody = 'The Batch job process Completed';
        mail.setSubject('Update Bill Status Batch :: Daily');
        msgBody = 'Hi <b>Team</b>,<br/><br/>' + msgBody;
        mail.setHtmlBody(msgBody);
        Messaging.SendEmailResult[] emailResults = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        System.debug('Batch process finished.');
    }
}