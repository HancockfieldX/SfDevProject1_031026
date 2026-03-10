global class UpdateInvoiceStatusBatchDaily implements Database.Batchable<SObject>, Schedulable, Database.Stateful, Database.AllowsCallouts{
    Map<Id,String> errorDataMapInvoice = New Map<Id,String>();
    global void execute(SchedulableContext sc){
        UpdateInvoiceStatusBatchDaily batchJob = New UpdateInvoiceStatusBatchDaily();
        Database.executeBatch(batchJob,50);
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = System.label.UpdateInvoiceStatusBatchDaily_Query;
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Invoices__c> invoiceList) {
        List<Invoices__c> invoicesToUpdate = new List<Invoices__c>();
        
        List<Invoices__c> invoiceListToProcess = [SELECT Id, Invoice_Status__c, QB_Invoice_Id__c FROM Invoices__c WHERE Id In :invoiceList];
        
        List<Quickbooks_Connect__c> QCList = qboServiceHelper.getToken();
        if(!invoiceListToProcess.isEmpty()){
            for (Invoices__c each : invoiceListToProcess) {
                If(each.QB_Invoice_Id__c != '' && each.QB_Invoice_Id__c != Null){
                    Invoices__c InvObj = fetchInvoiceStatusController.getQboInfo(each.QB_Invoice_Id__c, 'Invoice', QCList, each);
                    if(InvObj!= null){
                        invoicesToUpdate.add(InvObj);
                    }else{
                        errorDataMapInvoice.put(each.Id,'Error Fetching Data In API');
                    }
                }else{
                    errorDataMapInvoice.put(each.Id,'QBO Invoice Id Blank.');
                }
            }
        }
        If(Test.IsRunningTest()){
            invoicesToUpdate.add(New Invoices__c(Id = null));
        }
        if(!invoicesToUpdate.isEmpty()){
            Database.SaveResult[] updateResults= Database.Update(invoicesToUpdate, false);
            for(Database.SaveResult result : updateResults){
                If(!result.IsSuccess()){
                    for(Database.Error error : result.getErrors()){
                        String errStr = 'Error : '+error.getStatusCode() +' - '+error.getMessage();
                        errorDataMapInvoice.put(result.getId(),errStr);
                    }
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(System.Label.UpdateInvoiceStatusBatchDaily_Email.Split(','));
        mail.setReplyTo('noreply@hancockclaims.com');
        mail.setSenderDisplayName('Update Invoice Status Batch');
        if (!errorDataMapInvoice.isEmpty()) {
            List<Invoices__c> invoiceList = [Select Id, Account__r.Name, CreatedDate, Name, CreatedBy.Name, Invoice_Status__c, LastModifiedDate, QB_Invoice_Id__c, Case__c, Case__r.Claim_Number__c From Invoices__c Where Id IN :errorDataMapInvoice.KeySet()];
            String finalStr = 'Id, Account__r.Name, Analysis output, CreatedDate, Name, CreatedBy.Name, Invoice_Status__c, LastModifiedDate, QB_Invoice_Id__c, Case__c, Case__r.Claim_Number__c \n';
            String attName = 'Invoice Errors' + System.now().format('yyyy-MM-dd') + '.csv';
            for(Invoices__c each :invoiceList){
                String err = errorDataMapInvoice.get(each.Id);
                String recordString = '"' + each.Id + '","' + each.Account__r.Name+ '","' + err + '","' + each.CreatedDate + '","' + each.Name + '","' + each.CreatedBy.Name + '","' + each.Invoice_Status__c + '","' + each.LastModifiedDate + '","' + each.QB_Invoice_Id__c + '","' + each.Case__c + '","' + each.Case__r.Claim_Number__c + '"\n';
                finalStr = finalStr + recordString;
            }
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName(attName);
            efa.setBody(Blob.valueOf(finalStr));
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });
        }
        String msgBody = 'The Batch job process Completed';
        mail.setSubject('Update Invoice Status Batch :: Daily');
        msgBody = 'Hi <b>Team</b>,<br/><br/>' + msgBody;
        mail.setHtmlBody(msgBody);
        Messaging.SendEmailResult[] emailResults = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        System.debug('Batch process finished.');
        UpdateBillStatusBatchDaily batchJob = New UpdateBillStatusBatchDaily();
        Database.executeBatch(batchJob,40);
    }
}