global class QboBillHelper {
    public static string firstLineId = label.QB_FirstlineId; //'7';//34-Prod
    public static string secondLineId = label.QB_SecondlineId; //'89';//   '9';//50-Prod
    
    @future (callout=true)
    public static void processBillInQBO(Id caseId, String invId, String invoiceName, String invType, Decimal invAmount) {
        //Pre Req: 21, 22 Create 2 new lines in QBO
		Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'QboBillHelper processBillInQBO';
        history.API_Request__c = caseId;
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try {
        Case caseObj = [select id,CaseNumber,Assignment_Type__c,Insured__c, Claim__c,Claim_number__c, Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Depreciation__c, Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,Engineering_Id__c,
                         Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, Vendor_Pay_To__r.qb_vendor_id__c,ALE_Dates_Memo__c, 
						invoice_amount__c, QB_Invoice_Amount__c,  Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c, Create_New_Supplement_Invoice__c, 
						Bill_Expense_Category__c, Supplement_Amount__c,State__c from case where id=:caseId];
        
        //List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where id=:connectSettingId];
        
        String endPoint = '/bill';

        if (QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.modifyType && validateBill(caseObj)) {
            List<Decimal> listOfAmounts = getAmount(caseObj, invAmount);
            String[] accountData = getAccount(caseObj.Bill_Expense_Category__c).split(';;');
            history.API_Request__c = 'updateBillInQbo invId=>'+invId;
            updateBillInQbo(invId, invoiceName, caseObj, listOfAmounts, accountData);
            
        } else if((QboExtentionHelper.getInvoiceType(caseObj)!=QboExtentionHelper.secondType || QboExtentionHelper.getInvoiceType(caseObj)!=QboExtentionHelper.thirdType)  
                   && validateBill(caseObj)) {
                       List<Decimal> listOfAmounts = getAmount(caseObj, invAmount);
                       if(listOfAmounts.size()>1) {
                           Map<string, string> invoiceInfo = new Map<string, string>();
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
                                           String stateId = String.valueOf( mapOfDepartment.get( 'Id') );
                                           state = String.valueOf( mapOfDepartment.get( 'Name'));
                                           invoiceInfo.put('stateId',stateId);
                                           invoiceInfo.put('stateName',state);
                                       }
                                   }
                               }
                           }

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
                               invoiceInfo.put('CustomerID',caseObj.Service_Provider_Billing__r.qb_customer_id__c );
                           }
                           String billNumber = invoiceName.replaceAll('[^0-9]', '') + '-' + caseObj.Claim__c;
                           if(billNumber.length()>21)
                           {
                               billNumber = billNumber.substring(0, 20);
                           }
                           String memoDescription = getBillMemoDescription(caseObj);
                           String adjuster = caseObj.CaseNumber +' / '+ String.valueOf( caseObj.Assignment_Type__c );
                           
                           String[] accountData = getAccount(caseObj.Bill_Expense_Category__c).split(';;');
                           string bodyLine = prepareVendorBody(caseObj.Vendor_Pay_To__r.qb_vendor_id__c, billNumber, memoDescription, listOfAmounts, accountData,caseObj.Insured__c, caseObj.Claim__c ,adjuster, invoiceInfo  );
						   history.API_Request__c = bodyLine;
                           System.debug('bodyLine=>'+bodyLine);
                           String qboBillId = getBillId(QboExtension.getQboInfo(endPoint, 'bill', 'POST', bodyLine));
                           Id billId = createBillObject(qboBillId, billNumber, caseObj, invId, QboExtentionHelper.getInvoiceType(caseObj), listOfAmounts);
                           qboExtension.updateInvoiceWithBillId(invId, billId);
                           if(caseObj.Peer_Comp_Reopened__c){turnOffPeerCompinCase(caseObj);}
                       }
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
    }
    
    public static void updateBillInQbo(String invId, String invoiceName, Case caseObj, List<Decimal> amounts, String[] accountData) {
        String endPoint = '/bill';
        QBO_Bill__c billObj = [select id, qb_bill_id__c, Total_Amount__c, Bill_Total__c, fee__c from QBO_Bill__c where Invoice__c = :invId];
        if(billObj!=null) {
            String syncToken = getSyncToken(QboExtension.getQboInfo(endPoint+'/'+billObj.qb_bill_id__c, 'bill', 'GET', ''));
            String billNumber = invoiceName + '-' + caseObj.claim__c;
            String memoDescription = getBillMemoDescription(caseObj);
            String Assignment_Type = '';
            if( caseObj.Assignment_Type__c != null ) {
                Assignment_Type = caseObj.Assignment_Type__c;
            }
            String adjuster = caseObj.CaseNumber +' / '+ Assignment_Type;
            String billId = QboExtension.getQboInfo(endPoint, 'bill', 'POST', getUpdateBody(billObj.qb_bill_id__c, billNumber, caseObj.Vendor_Pay_To__r.qb_vendor_id__c, syncToken, memoDescription, amounts, accountData,caseObj.Insured__c, caseObj.Claim__c ,adjuster  ));
            
            updateBillObject(billObj, amounts);
        }
        
    }
    public static boolean validateBill(Case caseObj) {
        if(caseObj.Vendor_Pay_To__r.qb_vendor_id__c==null) {
            QboExtension.updateCaseLog(caseObj, QboExtension.getErrorMsg(caseObj));
            return false;
        } else {
            return true;
        }        
    }

    public static String getBillMemoDescription(Case caseObj){
        String memo = '';
        memo += 'Claim Number : ' + caseObj.claim__c + '   ';
        if(caseObj.Estimate_Amount__c != null){memo += 'Estimate Amount: ' + String.valueOf(caseObj.Estimate_Amount__c) + '   ';}
        if(caseObj.Deductible_Amount__c != null){memo += 'Deductible Amount: $' + String.valueOf(caseObj.Deductible_Amount__c) + '   ';}
        if(caseObj.Insurance_Carrier_Already_Paid__c != null){memo += 'Insurance Carrier Already Paid: $' + String.valueOf(caseObj.Insurance_Carrier_Already_Paid__c) + '   ';}
        if(caseObj.Invoice_Amount__c != null){memo += 'Net Amount: $' + String.valueOf(caseObj.Invoice_Amount__c) + '   ';}
        if(caseObj.ALE_Dates_Memo__c != null && caseObj.ALE_Dates_Memo__c != '') {memo = memo + '  ALE Dates Memo:' +  caseObj.ALE_Dates_Memo__c; }
        
        return memo;
    }

    public static String getAccount(String accountName){
        accountName = accountName.replaceAll(' ', '%20');
        String endPoint = '/query?query=SELECT%20id,%20name,%20description%20from%20Account%20where%20name='+'\''+ accountName + '\''; 
        String accountData = QboExtension.getQboInfo(endPoint, 'account', 'GET', '');
        
        return accountData;
    } 
   
    public static string prepareVendorBody(String vendorId, String billNumber, String memoDescription,  List<decimal> amt, String[] accountData,String InsuredName,String ClaimNumber , String adjuster,Map<string, string> invoiceInfo) {
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
        String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
        String AdjusterName_field_Id = label.AdjusterName_field_Id;
        DateTime today = DateTime.now().addDays(30);
        String formattedDate = today.format('yyyy-MM-dd');
        System.debug('formattedDate=>'+formattedDate);
        
        String body =  '{'+
            '"DueDate": "' + formattedDate + '",'+
            '"PrivateNote": "' + memoDescription + '",'+
            '"DocNumber": "' + billNumber + '",'+
            '"Line": [{'+
            '"AccountBasedExpenseLineDetail": {'+
            '"AccountRef": {'+
            '"value": "'+accountData[0]+'"'+
            '}';
        if(invoiceInfo.get('classId') != null)
        {
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+
                '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
        }
        if(invoiceInfo.get('CustomerID') != null)
        {
            body = body + ',"CustomerRef": { "value": "'+invoiceInfo.get('CustomerID')+'" }'; 
        }
        
        body = body +  '},'+
            '"DetailType": "AccountBasedExpenseLineDetail",'+
            '"Amount": "'+amt[0]+'",'+
            '"Id": "'+ accountData[0] +'",'+ 
            '"Description": "'+accountData[1]+'"'+       
            '},{'+
            '"AccountBasedExpenseLineDetail": {'+
            '"AccountRef": {'+
            '"value": "'+secondLineId+'"'+
            '}';
        if(invoiceInfo.get('classId') != null)
        {
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+
                '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
        }
        if(invoiceInfo.get('CustomerID') != null)
        {
            body = body + ',"CustomerRef": { "value": "'+invoiceInfo.get('CustomerID')+'" }'; 
        }
        body = body +  '},'+
            '"DetailType": "AccountBasedExpenseLineDetail",'+
            '"Amount": "'+amt[1]+'",'+
            '"Id": "2"'+  
            '}],'+
            '"VendorRef": {'+
            '"value": "'+vendorId+'"'+
            '},'+
            '"CustomField": [{'+
            '"DefinitionId": "'+Insured_Name_Custom_Field_Id+'",'+
            '"Name": "Insured Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+InsuredName+'"'+
            '},{'+
            '"DefinitionId": "'+Claim_Number_Field_Id+'",'+
            '"Name": "Claim Number",'+
            '"Type": "StringType",'+
            '"StringValue": "'+ClaimNumber+'"'+
            '},{'+
            '"DefinitionId": "'+AdjusterName_field_Id+'",'+
            '"Name": "Adjuster Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+adjuster+'"'+
            '}'+
            ']';
        if(invoiceInfo.get('stateId') != null)
        {
            body = body +   ',"DepartmentRef": {'+'"value": "'+invoiceInfo.get('stateId')+'",'+
                '"name": "'+invoiceInfo.get('state')+'"'+ '}'; 
        }
        body = body + '}';
        return body;
    }
    
    public static string getUpdateBody(String billId, String billNumber, String vendorId, String syncToken, String memoDescription, List<decimal> amt, String[] accountData,String InsuredName,String ClaimNumber , String adjuster) {
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
       String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
       String AdjusterName_field_Id = label.AdjusterName_field_Id;
        
        return '{'+
            '"DocNumber": "' +  billNumber +'",'+
            '"SyncToken": "'+syncToken+'",' +
            '"Id": "'+billId+'",'+
            '"PrivateNote": "' + memoDescription + '",'+
            '"Line": [{'+
            '"AccountBasedExpenseLineDetail": {'+
            '"AccountRef": {'+
            '"value": "'+firstLineId+'"'+
            '}'+
            '},'+
            '"DetailType": "AccountBasedExpenseLineDetail",'+ 
            '"Amount": "'+amt[0]+'",'+ 
            '"Id": "'+ accountData[0] +'"'+ 
            '},{'+
            '"AccountBasedExpenseLineDetail": {'+
            '"AccountRef": {'+
            '"value": "'+secondLineId+
            '"'+
            '}'+
            '},'+
            '"DetailType": "AccountBasedExpenseLineDetail",'+
            '"Amount": "'+amt[1]+'",'+
            '"Id": "2"'+  
            '}],'+
            '"VendorRef": {'+
            '"value": "'+vendorId+'"'+
            '},'+
            '"CustomField": [{'+
            '"DefinitionId": "'+Insured_Name_Custom_Field_Id+'",'+
            '"Name": "Insured Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+InsuredName+'"'+
            '},{'+
            '"DefinitionId": "'+Claim_Number_Field_Id+'",'+
            '"Name": "Claim Number",'+
            '"Type": "StringType",'+
            '"StringValue": "'+ClaimNumber+'"'+
            '},{'+
            '"DefinitionId": "'+AdjusterName_field_Id+'",'+
            '"Name": "Adjuster Name",'+
            '"Type": "StringType",'+
            '"StringValue": "'+adjuster+'"'+
            '}'+
            ']'+
            '}';
    }
    
    public static List<Decimal> getAmount(Case caseObj, Decimal invAmount) {
        List<Decimal> listOfAmounts = new List<Decimal>();
        String estimateAmount = caseObj.Estimate_Amount__c.replaceAll('[^.\\d]','');
        
        if(QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.firstType) {
            listOfAmounts.add(invAmount);
            listOfAmounts.add(-(decimal.valueOf(estimateAmount)*caseObj.PRN_Program_Fee__c)/100);
            return listOfAmounts;
        } else if(QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.secondType && caseObj.Peer_Comp_Amount__c!=null) {
            listOfAmounts.add(caseObj.Peer_Comp_Amount__c);
            listOfAmounts.add(-(caseObj.Peer_Comp_Amount__c * caseObj.PRN_Program_Fee__c)/100);
            return listOfAmounts;
        } else if(QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.secondSubType && caseObj.Peer_Comp_Amount__c!=null) {
            listOfAmounts.add(invAmount); //-peer_comp
            listOfAmounts.add(-((decimal.valueOf(estimateAmount) - caseObj.Peer_Comp_Amount__c) * caseObj.PRN_Program_Fee__c)/100);
            return listOfAmounts;
        } /* else if(QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.modifyType && caseObj.Old_Revised_Amount__c!=null) {
            listOfAmounts.add(caseObj.Old_Revised_Amount__c);
            listOfAmounts.add(-(caseObj.Old_Revised_Amount__c * caseObj.PRN_Program_Fee__c)/100);
            return listOfAmounts;
        }*/
        else if (QboExtentionHelper.getInvoiceType(caseObj)==QboExtentionHelper.fifthType) {
            decimal lineAmt = caseObj.Supplement_Amount__c;
            listOfAmounts.add(lineAmt);
            listOfAmounts.add(-(lineAmt * caseObj.PRN_Program_Fee__c)/100);
            return listOfAmounts;
        } else {
            return listOfAmounts;
        }
    }
    
    public static id createBillObject(String billId, String billNumber, Case caseObj, String invId, String invType, List<Decimal> listOfAmounts) {

        if(billId !=null){
            qbo_bill__c billObj = new qbo_bill__c(
                qb_bill_id__c = billId,
                Name = 'Bill '+ billNumber,
                Bill_Status__c = 'UnPaid',
                invoice__c = invId,
                Case__c = caseObj.Id,
                Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c,
                Total_Amount__c = listOfAmounts[0],
                Bill_Total__c = listOfAmounts[0] + listOfAmounts[1],
                Fee__c = listOfAmounts[1],
                Type__c = invType
            );
            if( caseObj.Engineering_Id__c != null && caseObj.Engineering_Id__c != '' ) {
            billObj.Engineering__c = caseObj.Engineering_Id__c;
        }
            
            insert billObj;
            return billObj.id;
        }
        return null;       
    }
    
    public static void updateBillObject(Qbo_bill__c billObj, List<Decimal> listOfAmounts) {
        billObj.Total_Amount__c = listOfAmounts[0];
        billObj.Bill_Total__c = listOfAmounts[0] + listOfAmounts[1];
        billObj.Fee__c = listOfAmounts[1];
        update billObj;
    }

    public static void turnOffPeerCompinCase(Case caseObj){
        caseObj.Peer_Comp__c = false;
        update caseObj;
    }
    
    public static String getSyncToken(String resp){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(resp);
        response_Map = (Map<String, Object>)response_Map.get('Bill');
        return (String)response_Map.get('SyncToken');
    }
    
    public static String getBillId(String respBody){
        Map<String,Object> response_Map = (Map<String,Object>)System.JSON.deserializeUntyped(respBody);
        response_Map = (Map<String, Object>)response_Map.get('Bill');
        return (String)response_Map.get('Id');        
    }
    
    
    public static void processBillInQBONonFuture(Id caseId, String invId, String invoiceName, String invType, Decimal invAmount) {
        //Pre Req: 21, 22 Create 2 new lines in QBO
		Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'QboBillHelper processBillInQBONonFuture';
        history.API_Request__c = invId;
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try {
        Case caseObj = [select id,CaseNumber,Assignment_Type__c,Insured__c, Claim__c,Claim_number__c, Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Depreciation__c, Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,Engineering_Id__c,
                         Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, Vendor_Pay_To__r.qb_vendor_id__c,ALE_Dates_Memo__c, 
						invoice_amount__c, QB_Invoice_Amount__c,  Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c, Create_New_Supplement_Invoice__c, 
						Bill_Expense_Category__c, Supplement_Amount__c,State__c from case where id=:caseId];
        
        //List<Quickbooks_Connect__c> connectSettingInfos = [Select Id, Name, access_token__c, refresh_token__c From Quickbooks_Connect__c where id=:connectSettingId];
        
        String endPoint = '/bill';

        if((QboExtentionHelper.getInvoiceType(caseObj)!=QboExtentionHelper.secondType || QboExtentionHelper.getInvoiceType(caseObj)!=QboExtentionHelper.thirdType)  
                   && validateBill(caseObj)) {
                       List<Decimal> listOfAmounts = getAmount(caseObj, invAmount);
                       if(listOfAmounts.size()>1) {
                           Map<string, string> invoiceInfo = new Map<string, string>();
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
                                           String stateId = String.valueOf( mapOfDepartment.get( 'Id') );
                                           state = String.valueOf( mapOfDepartment.get( 'Name'));
                                           invoiceInfo.put('stateId',stateId);
                                           invoiceInfo.put('stateName',state);
                                       }
                                   }
                               }
                           }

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
                               invoiceInfo.put('CustomerID',caseObj.Service_Provider_Billing__r.qb_customer_id__c );
                           }
                           String billNumber = invoiceName.replaceAll('[^0-9]', '') + '-' + caseObj.Claim__c;
                           if(billNumber.length()>21)
                           {
                               billNumber = billNumber.substring(0, 20);
                           }
                           String memoDescription = getBillMemoDescription(caseObj);
                           String adjuster = caseObj.CaseNumber +' / '+ String.valueOf( caseObj.Assignment_Type__c );
                           
                           String[] accountData = getAccount(caseObj.Bill_Expense_Category__c).split(';;');
                           string bodyLine = prepareVendorBody(caseObj.Vendor_Pay_To__r.qb_vendor_id__c, billNumber, memoDescription, listOfAmounts, accountData,caseObj.Insured__c, caseObj.Claim__c ,adjuster, invoiceInfo  );
						   history.API_Request__c = bodyLine;
                           System.debug('bodyLine=>'+bodyLine);
                           String qboBillId = getBillId(QboExtension.getQboInfo(endPoint, 'bill', 'POST', bodyLine));
                           Id billId = createBillObject(qboBillId, billNumber, caseObj, invId, QboExtentionHelper.getInvoiceType(caseObj), listOfAmounts);
                           qboExtension.updateInvoiceWithBillId(invId, billId);
                           //if(caseObj.Peer_Comp_Reopened__c){turnOffPeerCompinCase(caseObj);}
                       }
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
    }
}