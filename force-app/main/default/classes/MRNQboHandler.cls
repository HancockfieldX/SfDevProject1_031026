public class MRNQboHandler {
    
    public static void sendInvoicesToQBO(list<Case> newlist) {
        for(Case cs : newlist) {
            list<String> caseIDList = new list<String>();
            caseIDList.add(cs.Id);
            System.enqueueJob(new SendToQBO(caseIDList));
        }
        
    }
    
    public static void sendToQbo(String caseId) {
        Boolean allowToSend = false;
        Case caseObj = [select id,Estimate_Amount__c, Corrected_Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,
                        Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, service_date__c, Vendor_Pay_To__r.qb_vendor_id__c, invoice_amount__c, 
                        QB_Invoice_Amount__c, Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c, 
                        Claim__c, Insured__c, Adjuster_Name__c, sent_to_qbo__c, Create_New_Supplement_Invoice__c, Supplement_Amount__c, surcharge__c,
                        Policyholder_Owner_Name__c,CaseNumber,Depreciation__c,Assignment_Type__c,State__c,ALE_Dates_Memo__c
                        from case where id=:caseId];        
        
        if(qboExtension.validateInvoice(caseObj) && caseObj.sent_to_qbo__c == true){
            Decimal invAmount = QboExtentionHelper.getCalculatedInvoiceAmount(caseObj);          
            if(qboExtension.validateInvoiceAmount(invAmount)){
                List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
                List<Invoices__c> invoiceList = qboExtension.getInvoiceStatus(caseObj);
                Invoices__c invObj;
                
                if(invoiceList != null){
                    invObj = invoiceList[invoiceList.size()-1];
                }
                //Modify Type
                if(QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.modifyType) {
                    qboExtension.updateInvoiceAmountInQbo(caseObj, String.valueOf(invAmount), invObj);
                    qboExtension.sendInvoiceToCustomer(caseObj, invObj.qb_Invoice_Id__c);
                    QboExtentionHelper.updateInvAmtCase(caseObj, invAmount);
                    QboExtentionHelper.updateInvAmt(invObj, invAmount, null);
                    QboBillHelper.processBillInQBO(caseObj.Id, invObj.Id, invObj.Name, QboExtentionHelper.modifyType, invAmount);
                    //Change the sent to qbo checkbox to true (checked) so it can not be sent again
                    qboExtension.updateSentToQboStatus(caseObj); 
                } else {
                    Map<string, string> invoiceInfo = qboExtension.compileInvoice(String.valueOf(invAmount));
                    sendInvoice(invoiceInfo, 'invoice', caseObj, connectSettingInfos);
                    //Change the sent to qbo checkbox to true (checked) so it can not be sent again
                    qboExtension.updateSentToQboStatus(caseObj);
                }                
            } else {
                qboExtension.updateCaseLog(caseObj, 'Invoice amount is negative');
            }                      
        } else {
            qboExtension.updateCaseLog(caseObj, qboExtension.getErrorMsg(caseObj));         
        }
        
        
    }
    
    
    public static void sendInvoice(Map<string, string> invoiceInfo, String module, Case caseObj, List<Quickbooks_Connect__c> connectSettingInfos){
        String endPoint = Label.QboUrl+'/' +module+ '?minorversion=55';
        String serviceDate = '';
        
        String[] productData = qboExtension.getProduct(caseObj.Service_Provided__c).split(';;');
        String prodId = productData[0];
        String productDescription = productData[1];
        
        if(caseObj.service_date__c != null){
            serviceDate = String.valueOf(caseObj.service_date__c);
        }
        if(prodId == null){ qboExtension.updateCaseLog(caseObj, 'Claim Job Type does not exist in QBO as Product');
        } else {
            String insuredName = caseObj.Policyholder_Owner_Name__c;
            if(insuredName!= null && insuredName.length() > 31) { insuredName = insuredName.substring(0, 30);
            }
            String ClaimNumber = caseObj.Claim__c;
            if(ClaimNumber!= null && ClaimNumber.length() > 31)  {     ClaimNumber = ClaimNumber.substring(0, 30);
            }
            String adjusterName = caseObj.CaseNumber + ' / ' + String.valueOf(caseObj.Assignment_Type__c);
            if(caseObj.State__c != null && caseObj.State__c != '' )
            {
                String state = qboExtension.getStateName(caseObj.State__c);
                String StateResponse = qboExtension.searchInQB(state, 'Department','Name');
                if(StateResponse != null && StateResponse!='')
                {
                    Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(StateResponse);
                    if(mapOfQuery.keySet().contains('QueryResponse'))
                    {
                        Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                        list<Object> departmentList = (list<Object>) mapOfQueryResponse.get('Department');
                        if( departmentList != null && departmentList.size()>0 )
                        {
                            Map<String,Object> mapOfDepartment = (Map<String,Object>)departmentList[0];
                            String stateId = String.valueOf( mapOfDepartment.get( 'Id') ); state = String.valueOf( mapOfDepartment.get( 'Name'));
                            invoiceInfo.put('stateId',stateId);  invoiceInfo.put('stateName',state);
                        }
                    }
                }
            }
            System.debug('invoiceInfo'+invoiceInfo);
            if(caseObj.Vendor_Pay_To__c != null && caseObj.Vendor_Pay_To__r.QB_Vendor_Id__c != null )
            {
                String vendorResponse  = qboExtension.searchInQB(caseObj.Vendor_Pay_To__r.QB_Vendor_Id__c, 'Vendor','Id');
                
                if(vendorResponse != null && vendorResponse!='')
                {
                    Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(vendorResponse);
                    if(mapOfQuery.keySet().contains('QueryResponse'))
                    {
                        Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                        list<Object> VendorList = (list<Object>) mapOfQueryResponse.get('Vendor');
                        if( VendorList != null && VendorList.size()>0 )
                        {
                            Map<String,Object> mapOfVendor = (Map<String,Object>)VendorList[0];
                            String vendorName = String.valueOf( mapOfVendor.get( 'DisplayName'));
                            vendorName = vendorName.replaceAll('%', '%25');vendorName = vendorName.replaceAll(' ', '%20');
                            vendorName = vendorName.replaceAll('>', '%3E'); vendorName = vendorName.replaceAll('<', '%3C');
                            String classResponse  = qboExtension.searchInQB(vendorName, 'Class','Name');
                            if(classResponse != null && classResponse!='')
                            {
                                mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(classResponse);
                                if(mapOfQuery.keySet().contains('QueryResponse'))
                                {
                                    mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                                    list<Object> ClassList = (list<Object>) mapOfQueryResponse.get('Class');
                                    if(ClassList != null && ClassList.size()>0 )
                                    {
                                        Map<String,Object> mapOfClass = (Map<String,Object>)ClassList[0];
                                        String classId = String.valueOf( mapOfClass.get('Id') ); String className = String.valueOf( mapOfClass.get('Name') );
                                        invoiceInfo.put('classId',classId ); invoiceInfo.put('className',className );
                                        
                                    }
                                }
                            }
                            
                        }
                    }
                }
            }
            System.debug('invoiceInfo'+invoiceInfo);
            invoiceInfo.put('primaryEmail', qboExtension.getCustomerEmail(caseObj.Service_Provider_Billing__r.qb_customer_id__c));
            invoiceInfo.put('productId', prodId);
            invoiceInfo.put('productDescription', productDescription);
            invoiceInfo.put('productName', caseObj.Service_Provided__c);
            invoiceInfo.put('CustomerID', caseObj.Service_Provider_Billing__r.qb_customer_id__c);
            invoiceInfo.put('ClaimNumber', ClaimNumber);
            invoiceInfo.put('InsuredName',insuredName );
            invoiceInfo.put('AdjusterName', adjusterName);
            invoiceInfo.put('PRNCaseNumber', caseObj.CaseNumber);
            invoiceInfo.put('ALEDatesMemo', caseObj.ALE_Dates_Memo__c);
            invoiceInfo.put('ServiceDate', serviceDate);
            System.debug('invoiceInfo'+invoiceInfo);
            String invResponse = qboExtension.createInvoiceInQb(invoiceInfo, caseObj, endPoint);
            
            System.debug('invResponse=>'+invResponse);
            String qbInvoiceId = qboExtension.getInvoiceId(invResponse);
            String qbInvoiceDocNumber = qboExtension.getInvoiceDocNumber(invResponse);
            String qbEmailTime = qboExtension.sendInvoiceToCustomer(caseObj, qbInvoiceId);QboExtentionHelper.updateInvAmtCase(caseObj, Decimal.valueOf(invoiceInfo.get('Amount')));
            Invoices__c invObj = createInvoice(caseObj, qbInvoiceId, qbInvoiceDocNumber, qbEmailTime);
            QboBillHelper.processBillInQBO(caseObj.id, invObj.Id, invObj.Name, QboExtentionHelper.getInvoiceType(caseObj), Decimal.valueOf(invoiceInfo.get('Amount'))); 
            
            qboExtension.updateCustomerEmail(caseObj.Service_Provider_Billing__r.qb_customer_id__c, caseObj.Service_Provider_Billing__c);
            
            
        }
    }
    
    
    public static Invoices__c createInvoice(Case caseObj, String qbInvoiceId, String qbInvoiceDocNumber, String qbEmailTime)
    {
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'Invoice ' + qbInvoiceDocNumber;
        invObj.Temp_Invoice_Name__c = qbInvoiceDocNumber;
        invObj.QB_Email_Time__c = qbEmailTime;
        invObj.QB_Invoice_Id__c = qbInvoiceId;
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.Service_Provider_Billing__c;
        // Check if Surcharge and Peer Comp are active and add surcharge amount
        if(caseObj.Peer_Comp__c && caseObj.surcharge__c){   invObj.Amount__c = caseObj.QB_Invoice_Amount__c + 125.00;
        }else{
            invObj.Amount__c = caseObj.QB_Invoice_Amount__c;
        }
        invObj.type__c = QboExtentionHelper.getInvoiceType(caseObj);
        invObj.Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c;
        invObj.Invoice_Date__c = system.today();
        insert invObj;
        return invObj;
    } 
    
    
}