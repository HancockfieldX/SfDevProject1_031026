public class invoiceTriggerHandler {
    
    public static void onBeforeInsert(List<Invoices__c> newList) {
        checkStatusVoidSetAmountZero(newList,New Map<Id, Invoices__c>(),true);
    }
    
    public static void onBeforeUpdate(List<Invoices__c> newList, Map<Id, Invoices__c> oldMap) {
        checkStatusVoidSetAmountZero(newList,oldMap,false);
    }
    
    
    public static void onAfterInsert(List<Invoices__c> newList) {
        updateCaseInvoiceInformation(newList, null);
        list<String> caseIds = new list<String>();
        for(Invoices__c invoice : newList)
        {
             if( invoice.Case__c!=null )
             {
                caseIds.add(invoice.Case__c ); 
             }
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) )  {
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 )  {
            updateRolluponCases(caseIds);
        }
    }
    
    public static void onAfterUpdate(List<Invoices__c> newList, Map<Id, Invoices__c> oldMap) {
        updateCaseInvoiceInformation(newList, oldMap);
        sendEmails(newList, oldMap);
        list<String> caseIds = new list<String>();
        for(Invoices__c invoice : newList)
        {
             if( invoice.Case__c!=null )
             {
                caseIds.add(invoice.Case__c ); 
             }
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) )
        {
            Database.executeBatch( new RollupBatchHelper(caseIds), 10); 
        }
        else if( caseIds.size() > 0 )  {
            updateRolluponCases(caseIds);
        }       
    }
    
    public static void onAfterDelete(List<Invoices__c> newList) {
        list<String> caseIds = new list<String>();
        for(Invoices__c invoice : newList){
             if( invoice.Case__c!=null ){
                caseIds.add(invoice.Case__c ); 
             }
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) ){
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 ){
            updateRolluponCases(caseIds);
        }
    }
    
    public static void onAfterUnDelete(List<Invoices__c> newList) {
        list<String> caseIds = new list<String>();
        for(Invoices__c invoice : newList){
             if( invoice.Case__c!=null ){
                caseIds.add(invoice.Case__c ); 
             }
        }
        if( ( !System.isFuture() ) && caseIds.size() > 20 && ( !System.isBatch() ) ){
            Database.executeBatch( new RollupBatchHelper(caseIds), 10);
        }
        else if( caseIds.size() > 0 ){
            updateRolluponCases(caseIds);
        }
    }
    
    private static void updateCaseInvoiceInformation(List<Invoices__c> newList, Map<Id, Invoices__c> oldMap){
        Set <ID> caseToUpdate = new Set<ID>();
        for(Invoices__c Inv : newList){
            if(oldMap == null && inv.Case__c != Null){
                caseToUpdate.add(inv.Case__c); 
            }	
            
            if(oldMap != null && inv.Case__c != Null && (inv.Invoice_Status__c != oldMap.get(Inv.Id).Invoice_Status__c || 
               inv.Amount__c != oldMap.get(Inv.Id).Amount__c || 
               inv.Last_Payment_Date__c != oldMap.get(Inv.Id).Last_Payment_Date__c)){
                   caseToUpdate.add(inv.Case__c);                 
               }
        }
        system.debug(casetoupdate);
        If(!casetoupdate.IsEmpty()){
            MAP<ID, Case> newMap = new MAP<ID, Case>([Select ID, CaseNumber,Full_Invoice_information__c,invoice_count__c, Invoice_Number_MFN__c  
                                                      From Case Where ID IN:caseToUpdate]);
            List<Case> caselist = new List<Case>();
            List<invoices__c> invoicelist = [Select ID,Name, temp_invoice_name__c,QB_Invoice_Id__c, invoice_date__c,Invoice_status__c, Last_Payment_date__c, amount__c, case__r.Full_Invoice_information__c From Invoices__c Where case__c IN:caseToUpdate Order by Case__c, Temp_invoice_name__c ASC];
            integer count = 0;
            for(Invoices__c i : invoiceList){
                If(i.case__c != Null){
                    case ca = newMap.get(i.case__c);
                    decimal size = ca.invoice_count__c ;
                    String idate = '';
                    String recdate = '';
                    if(i.Invoice_Date__c != null){idate = String.valueof(i.Invoice_Date__c.format());} else{idate = '';}
                    if(i.Last_Payment_Date__c != null){recdate = String.valueof(i.Last_Payment_Date__c.format());} else{ recdate = '';}
                    
                    if(!caselist.contains(ca)){
                        ca.Full_Invoice_Information__c = 'INV: ' + i.Temp_Invoice_Name__c + ' ' + i.Invoice_Status__c + ' - Amt: $' + i.Amount__c + ' - InvDate: ' + idate + ' - RecDate: ' + recdate;   
                        caseList.add(ca);
                        count++;
                        system.debug(count);
                    }
                    else {
                        count++;
                        ca.Full_Invoice_Information__c = ca.Full_Invoice_Information__c + '\n' + 
                            'INV: ' + i.Temp_Invoice_Name__c + ' ' + i.Invoice_Status__c + ' - Amt: $' + i.Amount__c + ' - InvDate: ' + idate + ' - RecDate: ' + recdate;
                        
                    }
                    String name = i.temp_invoice_name__c;
                    System.debug('name'+name);
                    System.debug('Invoice_Number_MFN__c'+ca.Invoice_Number_MFN__c);
                    if(name != null )
                    {
                        String invoiceNumber  = name;
                        String qbId  = i.QB_Invoice_Id__c;
                        System.debug('qbId'+qbId);
                        if(ca.Invoice_Number_MFN__c == null )
                        {
                            ca.Invoice_Number_MFN__c = '';
                        }
                        System.debug('Invoice_Number_MFN__c'+ca.Invoice_Number_MFN__c);
                        if(  ! ca.Invoice_Number_MFN__c.containsIgnoreCase(invoiceNumber) )
                        {
                            String invoiceMFN = ca.Invoice_Number_MFN__c + ', ' + invoiceNumber; 
                            if(invoiceMFN.length() < 255)
                            {
                                ca.Invoice_Number_MFN__c  = invoiceMFN;
                            }
                        }
                        System.debug('Invoice_Number_MFN__c'+ca.Invoice_Number_MFN__c);
                        System.debug('Invoice number'+qbId);
                        if(ca.Invoice_Number_MFN__c != null && ca.Invoice_Number_MFN__c.contains( qbId ) )
                        {
                            ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.remove(qbId);
                        }
                        if(ca.Invoice_Number_MFN__c.startsWith(',')) {  ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.removeStart(',');
                                                                     }
                        if(ca.Invoice_Number_MFN__c.endsWith(','))  {  ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.removeEnd(',');
                                                                    }
                        ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(',  ,', ',');
                        ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(', ,', ',');
                        ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(',', ', ');
                        ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll('  ', ' ');
                        ca.Invoice_Number_MFN__c = ca.Invoice_Number_MFN__c.replaceAll(',,', ',');
                        
                        System.debug('Invoice_Number_MFN__c'+ca.Invoice_Number_MFN__c);
                    }
                }
            }
            If(!caseList.IsEmpty())
                update caseList;
        }
    }
    
    public static void sendEmails(List<Invoices__c> newList, Map<Id, Invoices__c> oldMap)
    {
        list<String> inoviceIds = new list<String>();
        list<String> fileIds = new list<String>();
        if( oldMap != null )
        {
            for(Invoices__c  invoice:newList)
            {
                Invoices__c  oldInvoice = oldMap.get(invoice.Id);
                if(invoice.Resend_Email__c == true && oldInvoice.Resend_Email__c != true )
                {
                    inoviceIds.add(invoice.Id);
                    fileIds.add(invoice.Email_File_Id__c );
                }
                else if( invoice.Pause_Invoice_Emails__c  == true &&  invoice.PRN_Job_Completed__c  == true && oldInvoice.PRN_Job_Completed__c != true )
                {
                   inoviceIds.add(invoice.Id);
                   fileIds.add(invoice.Email_File_Id__c );
                }
            }
           Map<ID, ContentVersion> files = new Map<ID, ContentVersion>([SELECT Id, Title,PathOnClient, VersionData FROM ContentVersion
                                                                       WHERE Id in :fileIds]);
            for(Invoices__c  invoice:newList)
            {
                if( inoviceIds.contains(invoice.Id)  && invoice.Invoice_Status__c != null && (! invoice.Invoice_Status__c.equalsIgnoreCase('Paid')) && (! invoice.Invoice_Status__c.equalsIgnoreCase('Partial Paid'))
                   && !( invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Swyfft')  && invoice.Case_Record_Type__c.equalsIgnoreCase('Engineering') )
                   && !( invoice.Account_Name__c != null && invoice.Account_Name__c.containsIgnoreCase('Southern Fidelity Insurance') 
                         && invoice.Case__r.Claim_Subcategory_Job_Type__c != null  && ( ! invoice.Case__r.Claim_Subcategory_Job_Type__c.equalsIgnoreCase('Invoke')  )   )  ) 
                {
                    if( invoice.Email_File_Id__c!=null && invoice.Email_File_Id__c != '' ) {
                        ContentVersion contVersion = files.get(invoice.Email_File_Id__c);
                        invoiceTriggerHandler.sendEmail( contVersion.PathOnClient , contVersion.VersionData, invoice.Case__c, invoice.Id);
                    }
                   
                }
            }
            
        }
    }
    
    public static void updateRolluponCases(list<String> caseIds)
    {
        list<Invoices__c> invoices = [SELECT Id, Name, Amount__c, Invoice_Status__c, Invoice_Date__c, Case__c FROM Invoices__c WHERE case__c in :caseIds];
        list<QBO_Bill__c> bills = [SELECT Id, Name, Bill_Status__c, Bill_Total__c, Case__c, Fee__c, QB_Bill_ID__c, Total_Amount__c, Balance__c, Bill_Number__c FROM QBO_Bill__c
                                   WHERE case__c in :caseIds];
        
        Map<Id,Double> mapOfInvoiceAmount = new Map<Id,Double>();
        Map<Id,Double> mapOfInvoiceCount = new Map<Id,Double>();
        Map<Id,Double> mapOfPaidInvoiceCount = new Map<Id,Double>();
        Map<Id,Double> mapOfVoidInvoiceCount = new Map<Id,Double>();
        Map<Id,Date> mapOfInvoiceDate = new Map<Id,Date>();
        Map<Id,Double> mapOfBillBalance = new Map<Id,Double>();
        Map<Id,Double> mapOfBillTotalAmt = new Map<Id,Double>();
        Map<Id,Double> mapOfBillCount = new Map<Id,Double>();
        Map<Id,Double> mapOfBillPaidCount = new Map<Id,Double>();
        Map<Id,Double> mapOfBillVoidCount = new Map<Id,Double>();
        Map<Id,Double> mapOfBillPartialPaidCount = new Map<Id,Double>();
        
        
        for(Invoices__c  invoice:invoices)
        {
            Id caseId = invoice.Case__c;
            if( invoice.Amount__c != null && mapOfInvoiceAmount.keySet().contains(caseId) ) {
                Double totalAmount = mapOfInvoiceAmount.get(caseId);
                totalAmount = totalAmount + invoice.Amount__c;
                mapOfInvoiceAmount.put(caseId,totalAmount);
            }
            else if( invoice.Amount__c != null ) {
                Double totalAmount = 0;
                totalAmount = totalAmount + invoice.Amount__c;
                mapOfInvoiceAmount.put(caseId,totalAmount);
            }
            
            if( mapOfInvoiceCount.keySet().contains(caseId) ) {
                Double totalAmount = mapOfInvoiceCount.get(caseId);
                totalAmount = totalAmount + 1;
                mapOfInvoiceCount.put(caseId,totalAmount);
            }
            else{
                Double totalAmount = 1;
                mapOfInvoiceCount.put(caseId,totalAmount);
            }
            
            if( invoice.Invoice_Date__c != null && mapOfInvoiceDate.keySet().contains(caseId) )  {
                Date invoiceDate  = mapOfInvoiceDate.get(caseId);
               if( invoice.Invoice_Date__c < invoiceDate )
               {
                  mapOfInvoiceDate.put(caseId,invoice.Invoice_Date__c); 
               }
            }
            else if( invoice.Invoice_Date__c != null ){
                mapOfInvoiceDate.put(caseId,invoice.Invoice_Date__c);
            }
            
            
            if( invoice.Invoice_Status__c != null && invoice.Invoice_Status__c.equalsIgnoreCase('Paid') ) {
                if( mapOfPaidInvoiceCount.keySet().contains(caseId) ) {
                    Double totalAmount = mapOfPaidInvoiceCount.get(caseId);
                    totalAmount = totalAmount + 1;
                    mapOfPaidInvoiceCount.put(caseId,totalAmount);
                }
                else{
                    Double totalAmount = 1;
                    mapOfPaidInvoiceCount.put(caseId,totalAmount);
                } 
            }
            if( invoice.Invoice_Status__c != null && invoice.Invoice_Status__c.equalsIgnoreCase('Void') ) {
                if( mapOfVoidInvoiceCount.keySet().contains(caseId) ) {
                    Double totalAmount = mapOfVoidInvoiceCount.get(caseId);
                    totalAmount = totalAmount + 1;
                    mapOfVoidInvoiceCount.put(caseId,totalAmount);
                }
                else{
                    Double totalAmount = 1;
                    mapOfVoidInvoiceCount.put(caseId,totalAmount);
                } 
            }
            
        }
        
        for(QBO_Bill__c  bill:bills)
        {
            Id caseId = bill.Case__c;
            
            if( bill.Balance__c != null && mapOfBillBalance.keySet().contains(caseId) ) {
                Double totalBalance = mapOfBillBalance.get(caseId);
                totalBalance = totalBalance + bill.Balance__c;
                mapOfBillBalance.put(caseId,totalBalance);
            }
            else if( bill.Balance__c != null ){
                Double totalBalance = 0;
                totalBalance = totalBalance + bill.Balance__c;
                mapOfBillBalance.put(caseId,totalBalance);
            }
            
            
            if( bill.Bill_Total__c != null && mapOfBillTotalAmt.keySet().contains(caseId) ) {
                Double billTotal = mapOfBillTotalAmt.get(caseId);
                billTotal = billTotal + bill.Bill_Total__c;
                mapOfBillTotalAmt.put(caseId,billTotal);
            }
            else if( bill.Bill_Total__c != null ){
                Double billTotal = 0;
                billTotal = billTotal + bill.Bill_Total__c;
                mapOfBillTotalAmt.put(caseId,billTotal);
            }
            
             if( mapOfBillCount.keySet().contains(caseId) ) {
                Double Count = mapOfBillCount.get(caseId);
                Count = Count + 1;
                mapOfBillCount.put(caseId,Count);
            }
            else{
                Double Count = 1;
                mapOfBillCount.put(caseId,Count);
            }
            
            if( bill.Bill_Status__c != null && bill.Bill_Status__c.equalsIgnoreCase('Paid') ) {
                
                if( mapOfBillPaidCount.keySet().contains(caseId) ) {
                    Double totalAmount = mapOfBillPaidCount.get(caseId);
                    totalAmount = totalAmount + 1;
                    mapOfBillPaidCount.put(caseId,totalAmount);
                }
                else{
                    Double totalAmount = 1;
                    mapOfBillPaidCount.put(caseId,totalAmount);
                } 
            }
            if( bill.Bill_Status__c != null && bill.Bill_Status__c.equalsIgnoreCase('Void') ) {
                
                if( mapOfBillVoidCount.keySet().contains(caseId) ) {
                    Double totalAmount = mapOfBillVoidCount.get(caseId);
                    totalAmount = totalAmount + 1;
                    mapOfBillVoidCount.put(caseId,totalAmount);
                }
                else{
                    Double totalAmount = 1;
                    mapOfBillVoidCount.put(caseId,totalAmount);
                } 
            }
            if( bill.Bill_Status__c != null && bill.Bill_Status__c.equalsIgnoreCase('Partial Paid') ) {
                
                if( mapOfBillPartialPaidCount.keySet().contains(caseId) ) {
                    Double totalAmount = mapOfBillPartialPaidCount.get(caseId);
                    totalAmount = totalAmount + 1;
                    mapOfBillPartialPaidCount.put(caseId,totalAmount);
                }
                else{
                    Double totalAmount = 1;
                    mapOfBillPartialPaidCount.put(caseId,totalAmount);
                } 
            }
            
        }
        
        
        Map<ID, Case> caseMap = new Map<ID, Case>([SELECT Id,Invoice_Amount_Roll_Up__c,Invoice_Count__c,Invoice_Count_Paid__c
                                                FROM Case WHERE id in :caseIds For Update]);
        
        list<Case> casestoUpdate = new list<Case>();
        for(Id caseId : caseMap.keySet() )
         {
             Case cs = caseMap.get(caseId);
             cs = caseRollUpBlank(cs);
             if(mapOfInvoiceAmount.keySet().contains(caseId))
             {
                 cs.Invoice_Amount_Roll_Up__c = mapOfInvoiceAmount.get(caseId);
             }
             if(mapOfInvoiceCount.keySet().contains(caseId))
             {
                 cs.Invoice_Count__c = mapOfInvoiceCount.get(caseId);
             }
             if(mapOfPaidInvoiceCount.keySet().contains(caseId))
             {
                 cs.Invoice_Count_Paid__c = mapOfPaidInvoiceCount.get(caseId);
             }
             if(mapOfVoidInvoiceCount.keySet().contains(caseId))
             {
                 cs.Invoice_Count_Void__c = mapOfVoidInvoiceCount.get(caseId);
             }
             if(mapOfInvoiceDate.keySet().contains(caseId))
             {
                 cs.Oldest_Invoice_Date__c = mapOfInvoiceDate.get(caseId);
             }
             if(mapOfBillBalance.keySet().contains(caseId))
             {
                 cs.Balance_Remaining_Roll_Up_Summary__c = mapOfBillBalance.get(caseId);
             }
             if(mapOfBillTotalAmt.keySet().contains(caseId))
             {
                 cs.Bill_Amount_Roll_Up__c = mapOfBillTotalAmt.get(caseId);
             }
             if(mapOfBillCount.keySet().contains(caseId))
             {
                 cs.Bill_Count__c = mapOfBillCount.get(caseId);
             }
             if(mapOfBillPaidCount.keySet().contains(caseId))
             {
                 cs.Bill_Count_Paid__c = mapOfBillPaidCount.get(caseId);
             }
             if(mapOfBillVoidCount.keySet().contains(caseId))
             {
                 cs.Bill_Count_Void__c = mapOfBillVoidCount.get(caseId);
             }
             if(mapOfBillPartialPaidCount.keySet().contains(caseId))
             {
                 cs.Bill_Count_Partial_Paid__c = mapOfBillPartialPaidCount.get(caseId);
             }
             casestoUpdate.add(cs);
         }
         System.debug('casestoUpdate=>'+casestoUpdate);
         update casestoUpdate;
    }
    
     
    public static void sendEmail(String fileName, blob filedata, String caseId,String invoiceId )
    {
        // Define the email
        Id whatId = invoiceId;
        String recipient = null;
        String AccountPrimaryEmail = null;
        Case cs = [SELECT Id, CaseNumber,  AccountId,Service_Provider_Billing__r.Primary_Email_Address__c,Service_Provider_Billing__c
                                FROM Case
                                WHERE id=:caseId];
        if( cs.Service_Provider_Billing__c != null  )
        {
            AccountPrimaryEmail = cs.Service_Provider_Billing__r.Primary_Email_Address__c;
        }
        
        Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage(); 
        // Create the email attachment   
        list<Messaging.EmailFileAttachment> attachments = new list<Messaging.EmailFileAttachment>();
        
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName(fileName );
        efa.setBody( filedata );
        attachments.add(efa);
        
        
        // Here I am accessing current user email id to whom we are sending email
        String templateId = null;
        list<EmailTemplate> templates = [SELECT Id, Name, DeveloperName FROM EmailTemplate where name='Send Invoice Template'];
        if(templates.size()>0)
        {
            templateId = templates[0].Id;
        }
        List<OrgWideEmailAddress> lstEmailAddress=[select Id from OrgWideEmailAddress WHERE Address='invoices@hancockclaims.com'];
        emailToSend.setOrgWideEmailAddressId(lstEmailAddress[0].Id);
        recipient = label.PRN_FIle_listener; 
        if( recipient != null && recipient != ''  && templateId!= null)
        {
            if(AccountPrimaryEmail!= null && AccountPrimaryEmail != '')
            {
                list<String> recipientList =  new list<String>();
                if( AccountPrimaryEmail.contains(',') )
                {
                    recipientList = AccountPrimaryEmail.split(',');
                }else
                {
                    recipientList.add(AccountPrimaryEmail);
                }
                emailToSend.setToAddresses(recipientList);  
                System.debug('recipientList'+recipientList);
            }
            
            System.debug('recipient'+recipient);
            emailToSend.setTemplateId(templateId);
            emailToSend.setWhatId(whatId);
            emailToSend.setTargetObjectId(recipient); 
            emailToSend.setFileAttachments( attachments );
            
            
            Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {emailToSend});   
        }
    }
    
    public static void checkStatusVoidSetAmountZero(List<Invoices__c> newList, Map<Id, Invoices__c> oldMap, Boolean IsInsert) {
        for(Invoices__c each : newList){
            If(each.Invoice_Status__c != null && each.Invoice_Status__c != '' && each.Invoice_Status__c.toLowerCase() == 'void' && (IsInsert || ((each.Amount__c != 0 && each.Amount__c != oldMap.get(each.Id).Amount__c) || each.Invoice_Status__c != oldMap.get(each.Id).Invoice_Status__c))){
                each.Amount__c = 0;
            }
        }
    }
   
    public static Case caseRollUpBlank(Case cs){
        cs.Invoice_Amount_Roll_Up__c = Null;
        cs.Invoice_Count__c = Null;
        cs.Invoice_Count_Paid__c = Null;
        cs.Invoice_Count_Void__c = Null;
        cs.Oldest_Invoice_Date__c = Null;
        cs.Balance_Remaining_Roll_Up_Summary__c = Null;
        cs.Bill_Amount_Roll_Up__c = Null;
        cs.Bill_Count__c = Null;
        cs.Bill_Count_Paid__c = Null;
        cs.Bill_Count_Void__c = Null;
        cs.Bill_Count_Partial_Paid__c = Null;
        return cs;
    }
}