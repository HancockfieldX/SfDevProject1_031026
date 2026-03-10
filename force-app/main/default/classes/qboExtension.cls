public class qboExtension {
    public Case cas { get; set; }
    public Id caseId { get; set; }
    public Id mrnId { get; set; }
    public String objecttype { get; set; }
    
    public qboExtension(ApexPages.StandardController controller) {
        Sobject obj = controller.getRecord();
        String objtype =  String.valueOf(obj.getSObjectType()) ;
        objecttype = objtype;
        if( objtype.equalsIgnoreCase('Managed_Repair_Network__c') )
        {
            Managed_Repair_Network__c mrn = (Managed_Repair_Network__c) controller.getRecord();
            Case cs = [select id,CaseNumber  FROM Case WHERE Managed_Repair_Network__c=:mrn.Id ];
            cas = cs;
            caseId = cas.Id; 
            mrnId = mrn.Id;
        }
        else
        {
            cas =  (Case) controller.getRecord();
            caseId = cas.Id;
        }
        
    }
    //Must create all Products with same name in QBO as Claim_Job_type__c
    public PageReference sendToQbo() {
        Boolean allowToSend = false;
        Case caseObj = [select id,Estimate_Amount__c,Corrected_Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,
                        Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, service_date__c, Vendor_Pay_To__r.qb_vendor_id__c, invoice_amount__c, 
                        QB_Invoice_Amount__c, Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c, 
                        Claim__c, Insured__c, Adjuster_Name__c, sent_to_qbo__c, Create_New_Supplement_Invoice__c, Supplement_Amount__c, surcharge__c,
                        Policyholder_Owner_Name__c,CaseNumber,Depreciation__c,Assignment_Type__c,State__c,ALE_Dates_Memo__c
                        from case where id=:caseId];        
        Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'qboExtension sendToQbo';
        history.API_Request__c = caseObj.Id;
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try {
            if(validateInvoice(caseObj) && caseObj.sent_to_qbo__c == true){
                Decimal invAmount = QboExtentionHelper.getCalculatedInvoiceAmount(caseObj);          
                if(validateInvoiceAmount(invAmount)){
                    //List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info'];
                    List<Invoices__c> invoiceList = getInvoiceStatus(caseObj);
                    Invoices__c invObj;
                    
                    if(invoiceList != null){
                        invObj = invoiceList[invoiceList.size()-1];
                    }
                    //Modify Type
                    history.API_Request__c =  JSON.serialize(caseObj);
                    if(QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.modifyType) {
                        updateInvoiceAmountInQbo(caseObj, String.valueOf(invAmount), invObj);
                        sendInvoiceToCustomer(caseObj, invObj.qb_Invoice_Id__c);
                        QboExtentionHelper.updateInvAmtCase(caseObj, invAmount);
                        QboExtentionHelper.updateInvAmt(invObj, invAmount, null);
                        QboBillHelper.processBillInQBO(caseObj.Id, invObj.Id, invObj.Name, QboExtentionHelper.modifyType, invAmount);
                        //Change the sent to qbo checkbox to true (checked) so it can not be sent again
                        updateSentToQboStatus(caseObj); 
                    } else {
                        Map<string, string> invoiceInfo = compileInvoice(String.valueOf(invAmount));
                        sendInvoice(invoiceInfo, 'invoice', caseObj);
                        //Change the sent to qbo checkbox to true (checked) so it can not be sent again
                        updateSentToQboStatus(caseObj);
                    }                
                } else {
                    updateCaseLog(caseObj, 'Invoice amount is negative');
                }                      
            }
            else {
                reqId = 'updateCaseLog';
                historyResponse = getErrorMsg(caseObj);
                updateCaseLog(caseObj, getErrorMsg(caseObj));         
            }
        }
        catch( Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            ReqStatus = 'Error';      
            historyResponse = String.valueOf(e.getLineNumber())+ ' ' +String.valueOf(e.getCause())+ ' ' +String.valueOf(e.getMessage());
        }
    history.Request_Id__c = reqId;
        history.Status__c = ReqStatus;
        history.API_Response__c = historyResponse;
        insert history;
        if( objecttype.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            PageReference pageRef = new PageReference('/'+mrnId);
            pageRef.setRedirect(true);
            return pageRef; 
        }
        else
        {
            PageReference pageRef = new PageReference('/'+caseId);
            pageRef.setRedirect(true);
            return pageRef;
        }
        
    }
    
    public static void updateSupplementInvoice(Invoices__c invObj, Decimal invoiceAmount){
        if(invoiceAmount != null){
            invObj.Amount__c = invoiceAmount;
        }
        update invObj;
    }
    
    public static boolean validateInvoiceAmount(Decimal amt) {
        if(amt<0){
            return false;
        } else {
            return true;
        }
    }
    
    public static boolean validateInvoice(Case caseObj) {
        String estimateAmount = caseObj.Estimate_Amount__c?.replaceAll('[^.\\d]','');
        estimateAmount = caseObj.Corrected_Estimate_Amount__c != null ? String.ValueOf(caseObj.Corrected_Estimate_Amount__c) : estimateAmount;
        if(caseObj.Service_Provided__c!=null && (caseObj.Corrected_Estimate_Amount__c!=null || caseObj.Estimate_Amount__c != null) && isNumericValue(estimateAmount)) {
            return true;
        }else {
            return false;
        }
    }
    
    public static Decimal getInvoiceAmount(case obj){
        String estimateAmount = obj.Estimate_Amount__c.replaceAll('[^.\\d]','');
        estimateAmount = obj.Corrected_Estimate_Amount__c != null ? String.ValueOf(obj.Corrected_Estimate_Amount__c) : estimateAmount;
        decimal estAmount = decimal.valueOf(estimateAmount);
        decimal invAmount = estAmount;
        
        if(obj.Apply_Deductible__c==true && obj.Deductible_Amount__c!=null && estAmount>0){
            invAmount = invAmount-obj.Deductible_Amount__c;
        }
        if(obj.Depreciation__c!=null) {
            invAmount = invAmount - obj.Depreciation__c; 
        }
        if(obj.Insurance_Carrier_Already_Paid__c!=null) {
            invAmount = invAmount - obj.Insurance_Carrier_Already_Paid__c; 
        }
        if(invAmount == 0){
            return estAmount;
        }
        
        return invAmount;
    }
    
    public static Map<string, string> compileInvoice(String estimateAmt){
        Map<string, string> invoiceInfo = new Map<string, string>();
        invoiceInfo.put('Amount', estimateAmt);
        invoiceInfo.put('Qty', '1');
        invoiceInfo.put('UnitPrice', estimateAmt);
        
        return invoiceInfo;
    }
    
    public static void sendInvoice(Map<string, string> invoiceInfo, String module, Case caseObj){
        String endPoint = module+'?include=invoiceLink' ; //+ '?minorversion=55';
        String serviceDate = '';
        
        String[] productData = getProduct(caseObj.Service_Provided__c).split(';;');
        String prodId = productData[0];
        String productDescription = productData[1];
        
        if(caseObj.service_date__c != null){
            serviceDate = String.valueOf(caseObj.service_date__c);
        }
        if(prodId == null){
            updateCaseLog(caseObj, 'Claim Job Type does not exist in QBO as Product');
        } else {
            String insuredName = caseObj.Policyholder_Owner_Name__c;
            if(insuredName!= null && insuredName.length() > 31)
            {
                insuredName = insuredName.substring(0, 30);
            }
            String ClaimNumber = caseObj.Claim__c;
            if(ClaimNumber!= null && ClaimNumber.length() > 31)
            {
                ClaimNumber = ClaimNumber.substring(0, 30);
            }
            String adjusterName = caseObj.CaseNumber + ' / ' + String.valueOf(caseObj.Assignment_Type__c);
            if(caseObj.State__c != null && caseObj.State__c != '' )
            {
                String state = getStateName(caseObj.State__c);
                String StateResponse = qboExtension.searchInQB(state, 'Department','Name');
                if(StateResponse != null && StateResponse!='')
                {
                    /*Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(StateResponse);
                    if(mapOfQuery.keySet().contains('QueryResponse'))
                    {
                        Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                        list<Object> departmentList = (list<Object>) mapOfQueryResponse.get('Department');
                        if( departmentList != null && departmentList.size()>0 )
                        {
                            Map<String,Object> mapOfDepartment = (Map<String,Object>)departmentList[0];
                            String stateId = String.valueOf( mapOfDepartment.get( 'Id') );
                            state = String.valueOf( mapOfDepartment.get( 'Name'));
                            invoiceInfo.put('stateId',stateId);
                            invoiceInfo.put('stateName',state);
                        }
                    }*/
                    QBQueryResponse response = (QBQueryResponse) JSON.deserialize(StateResponse,QBQueryResponse.class);
        			List<QBQueryResponse.Department> queryResDep = response.QueryResponse.Department;
        			if(queryResDep != null && !queryResDep.isEmpty()){
            			invoiceInfo.put('stateId',queryResDep[0].Id);
                        invoiceInfo.put('stateName',queryResDep[0].Name);
        			}
                }
            }
            System.debug('invoiceInfo'+invoiceInfo);
            if(caseObj.Vendor_Pay_To__c != null && caseObj.Vendor_Pay_To__r.QB_Vendor_Id__c != null )
            {
                String vendorResponse  = qboExtension.searchInQB(caseObj.Vendor_Pay_To__r.QB_Vendor_Id__c, 'Vendor','Id');
                
                if(vendorResponse != null && vendorResponse!='')
                {
                    /*Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(vendorResponse);
                    if(mapOfQuery.keySet().contains('QueryResponse'))
                    {
                        Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                        list<Object> VendorList = (list<Object>) mapOfQueryResponse.get('Vendor');
                        if( VendorList != null && VendorList.size()>0 )
                        {
                            Map<String,Object> mapOfVendor = (Map<String,Object>)VendorList[0];
                            */
                    QBQueryResponse response = (QBQueryResponse) JSON.deserialize(vendorResponse,QBQueryResponse.class);
        			List<QBQueryResponse.Vendor> queryResVen = response.QueryResponse.Vendor;
        			if(queryResVen != null && !queryResVen.isEmpty()){
            				String vendorName = queryResVen[0].DisplayName;
                            vendorName = vendorName.replaceAll('%', '%25');vendorName = vendorName.replaceAll(' ', '%20');
                            vendorName = vendorName.replaceAll('>', '%3E'); vendorName = vendorName.replaceAll('<', '%3C');
                           
                    	String classResponse  = qboExtension.searchInQB(vendorName, 'Class','Name');
                            if(classResponse != null && classResponse!='')
                            {
                                Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(classResponse);
                                if(mapOfQuery.keySet().contains('QueryResponse'))
                                {
                                    mapOfQuery = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                                    list<Object> ClassList = (list<Object>) mapOfQuery.get('Class');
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
            System.debug('invoiceInfo'+invoiceInfo);
            invoiceInfo.put('primaryEmail', getCustomerEmail(caseObj.Service_Provider_Billing__r.qb_customer_id__c));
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
            String invResponse = createInvoiceInQb(invoiceInfo, caseObj, endPoint);
            
            System.debug('invResponse=>'+invResponse);
            String qbInvoiceId = getInvoiceId(invResponse);
            String qbInvoiceDocNumber = getInvoiceDocNumber(invResponse);
            String paymentLink = qboExtension.getInvoicePaymentLink(invResponse);
            String qbEmailTime = sendInvoiceToCustomer(caseObj, qbInvoiceId); 
            QboExtentionHelper.updateInvAmtCase(caseObj, Decimal.valueOf(invoiceInfo.get('Amount')));
            Invoices__c invObj = createInvoice(caseObj, qbInvoiceId, qbInvoiceDocNumber, qbEmailTime, paymentLink);
            QboBillHelper.processBillInQBO(caseObj.id, invObj.Id, invObj.Name, QboExtentionHelper.getInvoiceType(caseObj), Decimal.valueOf(invoiceInfo.get('Amount')));
           updateCustomerEmail(caseObj.Service_Provider_Billing__r.qb_customer_id__c, caseObj.Service_Provider_Billing__c);
        
        
        }
    }
    
    public static String createInvoiceInQb(Map<string, string> invoiceInfo, Case caseObj, String endPoint) {
        //String accessToken = connectSettingInfos[0].access_token__c;
        //System.debug('getInvoiceBody'+ getInvoiceBody(invoiceInfo));
        if(caseObj.Peer_Comp__c == true && caseObj.surcharge__c == true){
        	invoiceInfo.put('Surcharge', '125.00');
            //return getQboInfo(endPoint, 'invoice',  'POST', getInvoiceBodyWithSurcharge(invoiceInfo));
        }
        return getQboInfo(endPoint, 'invoice',  'POST', QBInvoice.toJSONInvoice(QBService.mapInvoice(invoiceInfo)));
    }
    
    public static String getMemoDescription(Case caseObj){
        String Estimate_Amount = caseObj.Corrected_Estimate_Amount__c != null ? String.valueOf(caseObj.Corrected_Estimate_Amount__c) : String.valueOf(caseObj.Estimate_Amount__c);
        String memo = '';
        memo += 'Claim Number: ' + caseObj.claim__c + '   ';
        //if(caseObj.Estimate_Amount__c != null){memo += 'Estimate Amount: ' + String.valueOf(caseObj.Estimate_Amount__c) + '   ';}
        if(caseObj.Corrected_Estimate_Amount__c != null || caseObj.Estimate_Amount__c != null){memo += 'Estimate Amount: ' + Estimate_Amount + '   ';}
        if(caseObj.Deductible_Amount__c != null){memo += 'Deductible Amount: $' + String.valueOf(caseObj.Deductible_Amount__c) + '   ';}
        if(caseObj.Insurance_Carrier_Already_Paid__c != null){memo += 'Insurance Carrier Already Paid: $' + String.valueOf(caseObj.Insurance_Carrier_Already_Paid__c) + '   ';}
        if(caseObj.Invoice_Amount__c != null){memo += 'Net Amount: $' + String.valueOf(caseObj.Invoice_Amount__c) + '   ';}
        return memo;
    }
    
    public static string sendInvoiceToCustomer(Case caseObj, String qbInvoiceId) {
        String qbEmailTime = sendEmail(qbInvoiceId);
        //update connectSettingInfos[0];
        return qbEmailTime;
    }
    /*  moved to QBService mapinvoice
    public static string getInvoiceBody(Map<string, string> invoiceInfo){
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
        String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
        String AdjusterName_field_Id = label.AdjusterName_field_Id;
        DateTime today = DateTime.now().addDays(30);
        String formattedDate = today.format('yyyy-MM-dd');
        System.debug('formattedDate=>'+formattedDate);
        
        
        String body = '{'+
            '"DueDate": "' + formattedDate + '",'+
            '"Line": [{'+
            '"Description": "'+invoiceInfo.get('productDescription')+'",'+
            '"SalesItemLineDetail": {'+
            '"Qty": "'+invoiceInfo.get('Qty')+'",'+
            '"UnitPrice": "'+invoiceInfo.get('UnitPrice')+'",'+
            '"ServiceDate": "'+invoiceInfo.get('ServiceDate')+'",'+
            '"ItemRef": {'+                   
            '"name": "'+invoiceInfo.get('productName')+'",'+
            '"value": "'+invoiceInfo.get('productId')+'"'+
            '}';
        if(invoiceInfo.get('classId') != null)
        {
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+
                '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
        }
        body = body + '},'+
            '"DetailType": "SalesItemLineDetail",'+
            '"Amount": "'+invoiceInfo.get('Amount')+'"'+                
            '}],'+
            '"CustomerRef": {'+
            '"value": "'+invoiceInfo.get('CustomerID')+'"'+  
            '},'; 
        String ALEDatesMemo = invoiceInfo.get('ALEDatesMemo');
        if( ALEDatesMemo != null && ALEDatesMemo != '' )
        {
            body = body + '"CustomerMemo": {'+
                '"value": "'+ALEDatesMemo+'"'+
                '}, ';
        }
        
        body = body + '"BillEmail": {'+
            '"Address": "automation@hancockclaims.com"'+ //automation@hancockclaims.com
            '},'+
            '"CustomField": [{'+
            '"DefinitionId": "'+Insured_Name_Custom_Field_Id+'",'+
            '"Name": "Insured Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+invoiceInfo.get('InsuredName')+'"'+
            '},{'+
            '"DefinitionId": "'+Claim_Number_Field_Id+'",'+
            '"Name": "Claim Number",'+
            '"Type": "StringType",'+
            '"StringValue": "'+invoiceInfo.get('ClaimNumber')+'"'+
            '},{'+
            '"DefinitionId": "'+AdjusterName_field_Id+'",'+
            '"Name": "Adjuster Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+invoiceInfo.get('AdjusterName')+'"'+
            '}'+
            '], "AllowOnlineACHPayment" : true';
        if(invoiceInfo.get('stateId') != null)
        {
            body = body +   ',"DepartmentRef": {'+'"value": "'+invoiceInfo.get('stateId')+'",'+
                '"name": "'+invoiceInfo.get('state')+'"'+ '}'; 
        }
        
        
        
        body = body +  '}';
        return body;
        
    }
    
    
    public static string getInvoiceBodyWithSurcharge(Map<string, string> invoiceInfo){
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
        String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
        String AdjusterName_field_Id = label.AdjusterName_field_Id;
        String PRNCaseNumber_field_Id = label.PRNCaseNumber_field_Id;
        invoiceInfo.put('Surcharge', '125.00');
        
        DateTime today = DateTime.now().addDays(30);
        String formattedDate = today.format('yyyy-MM-dd');
        System.debug('formattedDate=>'+formattedDate);
        
        
        String body =  '{'+
            '"DueDate": "' + formattedDate + '",'+
            '"Line": [{'+
            '"Description": "'+invoiceInfo.get('productDescription')+'",'+
            '"DetailType": "SalesItemLineDetail",'+
            '"Amount": "'+invoiceInfo.get('Amount')+'",'+
            '"SalesItemLineDetail": {'+
            '"Qty": "'+invoiceInfo.get('Qty')+'",'+
            '"UnitPrice": "'+invoiceInfo.get('UnitPrice')+'",'+
            '"ServiceDate": "'+invoiceInfo.get('ServiceDate')+'",'+
            '"ItemRef": {'+                   
            '"name": "'+invoiceInfo.get('productName')+'",'+
            '"value": "'+invoiceInfo.get('productId')+'"'+
            '}';
        if(invoiceInfo.get('classId') != null)
        {
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+
                '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
        }
        body = body + '}'+
            '},'+
            '{'+
            '"Description": "Comparative Estimate Surcharge - Approved by AIIC Management",'+
            '"DetailType": "SalesItemLineDetail",'+
            '"Amount": "'+invoiceInfo.get('Surcharge')+'",'+
            '"SalesItemLineDetail": {'+
            '"Qty": "'+invoiceInfo.get('Qty')+'",'+
            '"UnitPrice": "'+invoiceInfo.get('Surcharge')+'",'+
            '"ServiceDate": "'+invoiceInfo.get('ServiceDate')+'",'+
            '"ItemRef": {'+                   
            '"value": "120",'+ //TODO CHANGE WHEN WE MOVE TO PROD
            '"name": "MRP Program:Comparative Estimate Surcharge - AIIC"'+
            '}';
        if(invoiceInfo.get('classId') != null)
        {
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+
                '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
        }
        body = body + '}'+
            '}],'+
            '"CustomerRef": {'+
            '"value": "'+invoiceInfo.get('CustomerID')+'"'+  
            '},';
        String ALEDatesMemo = invoiceInfo.get('ALEDatesMemo');
        if( ALEDatesMemo != null && ALEDatesMemo != '' )
        {
            body = body + '"CustomerMemo": {'+
                '"value": "'+ALEDatesMemo+'"'+
                '}, ';
        }
          body = body +   '"BillEmail": {'+
            '"Address": "automation@hancockclaims.com"'+ //
            '},'+
            '"CustomField": [{'+
            '"DefinitionId": "'+Insured_Name_Custom_Field_Id+'",'+
            '"Name": "Insured Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+invoiceInfo.get('InsuredName')+'"'+
            '},{'+
            '"DefinitionId": "'+Claim_Number_Field_Id+'",'+
            '"Name": "Claim Number",'+
            '"Type": "StringType",'+
            '"StringValue": "'+invoiceInfo.get('ClaimNumber')+'"'+
            '},{'+
            '"DefinitionId": "'+AdjusterName_field_Id+'",'+
            '"Name": "Adjuster Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+invoiceInfo.get('AdjusterName')+'"'+
            '}'+
            '], "AllowOnlineACHPayment" : true';
        if(invoiceInfo.get('stateId') != null)
        {
            body = body +   ',"DepartmentRef": {'+'"value": "'+invoiceInfo.get('stateId')+'",'+
                '"name": "'+invoiceInfo.get('state')+'"'+ '}'; 
        }
        
        
        
        body = body +  '}';
        
        return body;
    }
    */
    public static Invoices__c createInvoice(Case caseObj, String qbInvoiceId, String qbInvoiceDocNumber, String qbEmailTime, String paymentLink)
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
        if(caseObj.Peer_Comp__c && caseObj.surcharge__c){
            invObj.Amount__c = caseObj.QB_Invoice_Amount__c + 125.00;
        }else{
            invObj.Amount__c = caseObj.QB_Invoice_Amount__c;
        }
        invObj.type__c = QboExtentionHelper.getInvoiceType(caseObj);
        invObj.Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c;
        invObj.Invoice_Date__c = system.today();
        invObj.Invoice_Payment_link__c = paymentLink;
        insert invObj;
        return invObj;
    }
    
    public static void updateInvoiceWithBillId(Id invoiceId, Id billId){
        Invoices__c invoice;
        if(invoiceId != null){
            invoice = [Select id, Bill__c from Invoices__c where id = :invoiceId];
        }
        
        if(invoice != null && billId != null){
            invoice.Bill__c = billId;
            update invoice;
        }
    }
    
    public static void updateCaseLog(Case caseObj, String msg) {
        caseObj.Last_Unsuccessful_QBO_Sync_Time__c = system.now();
        caseObj.QBO_Unsuccessful_Sync_Message__c = msg;
        update caseObj;
    }
    
    public static void updateSentToQboStatus(Case caseObj){
        caseObj.sent_to_qbo__c = false;
        caseObj.surcharge__c = false;
        //caseObj.Peer_Comp__c = false;
        update caseObj;
    }
    
    public static String getCustomerEmail(String customerId){
        String endPoint = 'customer/'+customerId;
        return getQboInfo(endPoint, 'customer', 'GET', '');
    }
    
    public static String getInvoiceId(String respBody){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('Invoice');
        return (String)response_Map.get('Id');        
    }
    
    public static String getInvoiceDocNumber(String respBody){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('Invoice');
        return (String)response_Map.get('DocNumber');        
    }
    
    public static String getPrimaryEmail(String respBody){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('Customer');
        Map<String, Object> emailMap = (Map<String, Object>)response_Map.get('PrimaryEmailAddr');
        return (String)emailMap.get('Address');
    }
    
    public static string getProduct(String prodName){
        prodName = prodName.replaceAll('%', '%25');
        prodName = prodName.replaceAll(' ', '%20');
        prodName = prodName.replaceAll('>', '%3E');
        prodName = prodName.replaceAll('<', '%3C');
        prodName = prodName.replaceAll('&', '%26');
        String endPoint = 'query?query=SELECT%20id,%20name,%20description%20from%20Item%20where%20name='+'\''+ prodName + '\'';
		return getQboInfo(endPoint, 'product', 'GET', '');
    }
    
    public static string getProductData(String respBody) {
        /*Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('QueryResponse');
        if(response_Map.get('Item')!=null){
            List<Object> itemsLists = (List<Object>)response_Map.get('Item');
            if(itemsLists.size()>0){
                Object txnObj = itemsLists[0];            
                Map<String, Object> itemsAttributes = (Map<String, Object>)txnObj;
                String productId = (String)itemsAttributes.get('Id');
                String productDescription = (String)itemsAttributes.get('Description');
                if(productDescription!=null)
                {
                    System.debug('productDescription'+productDescription);
                    productDescription = productDescription.replaceAll('\n', ' '); 
                    System.debug('productDescription'+productDescription); 
                }
                
                return productId+';;'+productDescription;
            }
        }*/
        QBQueryResponse response = (QBQueryResponse) JSON.deserialize(respBody,QBQueryResponse.class);
        QBQueryResponse.QueryResponse queryRes = response.QueryResponse;
        if(queryRes.Item != null && !queryRes.Item.isEmpty()){
            return queryRes.Item[0].Id+';;'+queryRes.Item[0].Description;
        }
        return null;
    }
    
    public static string getAccountData(String respBody) {
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('QueryResponse');
        if(response_Map.get('Account')!=null){
            List<Object> itemsLists = (List<Object>)response_Map.get('Account');
            if(itemsLists.size()>0){
                Object txnObj = itemsLists[0];            
                Map<String, Object> itemsAttributes = (Map<String, Object>)txnObj;
                String accountId = (String)itemsAttributes.get('Id');
                String accountDescription = (String)itemsAttributes.get('Description');
                return accountId+';;'+accountDescription;
            }
        }
        return null;
    }
    
    public static String sendEmail(String invoiceId)
    {
        String endPoint = 'invoice/'+invoiceId+'/send';
        return getQboInfo(endPoint, 'send', 'POST', '');
    }
    
    public static String getEmailTime(String respBody){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('Invoice');
        Map<String, Object> deliveryInfo = (Map<String, Object>)response_Map.get('DeliveryInfo');
        return (String)deliveryInfo.get('DeliveryTime');
    }
    
    public static string getErrorMsg(Case caseObj) {
        String errormsg = null;
        String eaNullMsg = 'Please add Estimate Amount';
        String eaNonNumber = 'Estimate Amount must be number';
        String blankAccount = 'Account is not linked with Case';
        String blankQbCustId = 'QB Customer Id is not found from Account';
        String blankQbVendId = 'QB Vendor Id is not found from Account';
        
        String estimateAmount = caseObj.Estimate_Amount__c.replaceAll('[^.\\d]','');
        estimateAmount = caseObj.Corrected_Estimate_Amount__c != null ? String.ValueOf(caseObj.Corrected_Estimate_Amount__c) : estimateAmount;
        if(caseObj.Service_Provided__c==null) {
            errormsg = 'Please fill Claim Job type to sync';
        }
        if (caseObj.Service_Provider_Billing__c==null) {
            errormsg = errormsg==null ? blankAccount: errormsg+', '+blankAccount;
        }
        if (caseObj.Service_Provider_Billing__r.qb_customer_id__c==null) {
            errormsg = errormsg==null ? blankQbCustId: errormsg+', '+blankQbCustId;
        }
        if (caseObj.Vendor_Pay_To__r.qb_vendor_id__c==null) {
            errormsg = errormsg==null ? blankQbVendId: errormsg+', '+blankQbCustId;
        }
        //if (caseObj.Estimate_Amount__c==null) {
        if (caseObj.Corrected_Estimate_Amount__c==null && caseObj.Estimate_Amount__c==null) {
            errormsg = errormsg==null ? eaNullMsg: errormsg+', '+eaNullMsg;
        } else if (!isNumericValue(estimateAmount)) {
            errormsg = errormsg==null ? eaNonNumber: errormsg+', '+eaNonNumber;
        }
        return errormsg;
    }
    
    public static string getQboInfo(String endPoint, String module, String method, String reqbody) {
        //HttpResponse httpRes = QBCallout.calloutHelper(endpoint,method,reqbody);
        HttpResponse httpRes = new HttpResponse();
        String body;
        /*Http http = new Http();
        httpReq.setMethod(method);
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+connectSettingInfos[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        if(module=='send'){
            httpReq.setHeader('Content-Type' , 'application/octet-stream');
        }
        httpReq.setHeader('Accept' , 'application/json');
        if(method=='POST') {
            
            httpReq.setBody(reqBody);
        }
        httpRes = http.send(httpReq);
		*/
        if(method=='POST') {
            
            body = reqBody;
        }
        httpRes = QBCallout.calloutHelper(endpoint, method, body);
        System.debug('getBody'+httpRes.getBody());
        System.debug('getStatusCode'+httpRes.getStatusCode());
        if(httpRes.getStatusCode() == 200){
            String res = processResponse(httpRes.getBody(), module);
            return res;
        }else if(httpRes.getStatusCode() == 401) {             
            return null;
        }        
        return null;
    }
    
    public static String processResponse(String resp, String module){
        if(module=='product'){
            return getProductData(resp);
        } if(module=='account'){
            return getAccountData(resp);
        }else if(module=='customer'){
            return getPrimaryEmail(resp);
        } else if(module=='send'){
            return getEmailTime(resp);
        } else {
            return resp;
        }
    }
    
    public static void updateInvoiceAmountInQbo(Case caseObj, String invAmount, Invoices__c invObj){        
        String endPoint = 'invoice/'+invObj.qb_Invoice_Id__c;
        
        String syncToken = getSyncToken(getQboInfo(endPoint, 'invoice', 'GET', ''));
        
        String serviceDate = '';
        if(caseObj.service_date__c != null){
            serviceDate = String.valueOf(caseObj.service_date__c);
        }
        
        String[] productData = getProduct(caseObj.Service_Provided__c).split(';;');
        String prodId = productData[0];
        String productDescription = productData[1];
        
        Map<string, string> invoiceInfo = new Map<string, string>(); 
        invoiceInfo.put('Amount', invAmount);
        invoiceInfo.put('Qty', '1');
        invoiceInfo.put('UnitPrice', invAmount);
        invoiceInfo.put('ServiceDate', serviceDate);
        invoiceInfo.put('productId', prodId);
        invoiceInfo.put('productDescription', productDescription);
        invoiceInfo.put('productName', caseObj.Service_Provided__c);
        String syncToken1 = getQboInfo(endPoint, 'invoice', 'POST', getInvLine(invoiceInfo, syncToken, invObj.qb_Invoice_Id__c));
    }
    
    public static String getInvLine(Map<string, string> invoiceInfo, String syncToken, String invId){        
        return '{'+
            '"SyncToken": "'+syncToken+'",'+
            '"Id": "'+invId+'",'+ 
            '"sparse": true,'+ 
            '"Line": [{'+
            '"Description": "'+invoiceInfo.get('productDescription')+'",'+
            '"SalesItemLineDetail": {'+
            '"Qty": "1",'+
            '"ServiceDate": "'+invoiceInfo.get('ServiceDate')+'",'+
            '"UnitPrice": "'+invoiceInfo.get('Amount')+'",'+
            '"ItemRef": {'+                   
            '"name": "'+invoiceInfo.get('productName')+'",'+
            '"value": "'+invoiceInfo.get('productId')+'"'+
            '}'+
            '},'+
            '"DetailType": "SalesItemLineDetail",'+
            '"Amount": "'+invoiceInfo.get('Amount')+'"'+                
            '}]'+
            '}';
    }
    
    public static String getSyncToken(String resp){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(resp);
        response_Map = (Map<String, Object>)response_Map.get('Invoice');
        return (String)response_Map.get('SyncToken');
    }
    
    public static List<Invoices__c> getInvoiceStatus(Case caseObj) {
        List<invoices__c> invs = [select Invoice_Status__c, Name, qb_Invoice_Id__c from invoices__c where Case__c=:caseObj.id];
        if(invs.size() > 0) {
            return invs;
        }
        return null;
    }
    
    public static Boolean isNumericValue(String s){
        Boolean ReturnValue;
        try{
            Decimal.valueOf(s);
            ReturnValue = TRUE; 
        } catch (Exception e) {
            ReturnValue = FALSE;
        }
        return ReturnValue;
    }
    
    public static String getStateName( String stateAbbr ) {
        if(stateAbbr.length()>2)
        {
            return stateAbbr;
        }
        else
        {
            Map<String,String> mapOfStates = new Map<String,String>();
            list<State_Mapping__mdt> states = [SELECT Abbreviation__c, State__c, DeveloperName FROM State_Mapping__mdt];
            for(State_Mapping__mdt state:states )
            {
                if(state.Abbreviation__c.equalsIgnoreCase(stateAbbr))
                {
                    return state.State__c;  
                }
                
            }
            return stateAbbr;
            
        }
    }
    
    
    
    public static String searchInQB(String str,String objName,String fieldName) {
        String queryId = '\'' + str + '\'';
        String endPoint = 'query?query=select%20*%20from%20'+objName+'%20where%20'+fieldName+'%20=%20'+queryId;
        String response = '';
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        /*Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Bearer '+tokenInfo[0].Access_token__c);
        httpReq.setHeader('Content-Type' , 'application/json');
        httpReq.setHeader('Accept' , 'application/json');
        system.debug('EndPoint-->'+ endPoint);
        httpRes = http.send(httpReq);*/
        httpRes = QBCallout.calloutHelper(endPoint,'GET',null);
        if(httpRes.getStatusCode() == 200){
            response =String.valueOf(httpRes.getBody());
            return response;
        }
        else if(httpRes.getStatusCode() == 401) {
            return null;
        }
        return null;
        
    }
    
    @future(callout=true)
    public static void updateCustomerEmail(String customerId, String accountId) {
        List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where Name ='QuickBooks Setting Info']; 
        String customerResponse = qboExtension.searchInQB(customerId, 'customer','Id');
        if(customerResponse != null && customerResponse!='')
        {
            Map<String,Object> mapOfQuery = (Map<String,Object>) JSON.deserializeUntyped(customerResponse);
            if(mapOfQuery.keySet().contains('QueryResponse'))
            {
                Map<String,Object> mapOfQueryResponse = (Map<String,Object>)mapOfQuery.get('QueryResponse');
                list<Object> customerList = (list<Object>) mapOfQueryResponse.get('Customer');
                if( customerList != null && customerList.size()>0 )
                {
                    Map<String,Object> mapOfCustomer = (Map<String,Object>)customerList[0];
                    if(mapOfCustomer.keySet().contains('PrimaryEmailAddr'))
                    {
                        Map<String,Object> mapOfPrimaryEmailAddr = (Map<String,Object>)mapOfCustomer.get('PrimaryEmailAddr');
                        String emailAddress = String.valueOf( mapOfPrimaryEmailAddr.get('Address') ); Account acc = new Account();
                        acc.Id = accountId; acc.Primary_Email_Address__c = emailAddress; update acc; 
                    }
                }
            }
        }
    }
    public static String getInvoicePaymentLink(String respBody){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('Invoice');
        return (String)response_Map.get('InvoiceLink');        
    }
}