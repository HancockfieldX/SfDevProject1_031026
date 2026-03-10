public class EngineeringQBController {
    public static string firstLineId = label.QB_Engg_FirstlineId; //'7';//34-Prod
    public static string secondLineId =  label.QB_Engg_SecondlineId; //'9';//50-Prod
    
    // +++++ NEW METHOD - ADDED +++++ 
    @AuraEnabled
    public static Boolean checkUserPermission() {
        // Check if user has the Dispatcher_Persona permission set group
        String permissionSetGroupName = 'Dispatcher_Persona';
        
        Id userId = UserInfo.getUserId();
        
        // Query for Permission Set Group assignments
        List<PermissionSetAssignment> psGroupAssignments = [
            SELECT Id 
            FROM PermissionSetAssignment 
            WHERE AssigneeId = :userId 
            AND PermissionSetGroup.DeveloperName = :permissionSetGroupName
            LIMIT 1
        ];
        
        // Returns true if user HAS the restricted permission (read-only access)
        // Returns false if user DOES NOT have it (can edit normally)
        return !psGroupAssignments.isEmpty();
    }
    // +++++ END NEW METHOD +++++
    
    @AuraEnabled
    public static String getInvoiceDetails(String recordId) {
        Id myId = recordId;
        String objectAPIName = myId.getSObjectType().getDescribe().getName();
        list<Case> cases = new list<Case>();
        if( objectAPIName.containsIgnoreCase('Case') ) {
            cases = [SELECT Id, CaseNumber, Engineering_Quickbook_Product_Details__c, Engineering_Quickbook_last_Sent_Data__c,Sent_to_QBO__c,
                     Vendor_Invoice_Number__c,Apply_Invoice_Fee__c,Selected_Engineering_Firm__c
                     FROM Case
                     WHERE id = :myId]; 
            
            
        }
        else if( objectAPIName.containsIgnoreCase('Engineering__c') ) {
            cases = [SELECT Id, CaseNumber, Engineering_Quickbook_Product_Details__c, Engineering_Quickbook_last_Sent_Data__c,Sent_to_QBO__c,
                     Vendor_Invoice_Number__c,Apply_Invoice_Fee__c,Selected_Engineering_Firm__c
                     FROM Case
                     WHERE Engineering_Id__c = :myId];
            
        }
        if( cases.size() > 0 )
        {
            Case cs = cases[0];
            String response = JSON.serialize(cs);
            return response;
        }
        else
        {
            return null;
        } 
        
        
    } 
    
    @AuraEnabled
    public static String getPicklistValues()
    {
        List<list<String>> lstPickvals=new List<list<String>>();
        Map<String,String> picklistMap = new Map<String,String>();
        Schema.SObjectType targetType = Schema.getGlobalDescribe().get('Case');//From the Object Api name retrieving the SObject
        Sobject Object_name = targetType.newSObject();
        Schema.sObjectType sobject_type = Object_name.getSObjectType(); //grab the sobject that was passed
        Schema.DescribeSObjectResult sobject_describe = sobject_type.getDescribe(); //describe the sobject
        Map<String, Schema.SObjectField> field_map = sobject_describe.fields.getMap(); //get a map of fields for the passed sobject
        List<Schema.PicklistEntry> pick_list_values = field_map.get('Engineering_Products_and_Services__c').getDescribe().getPickListValues(); //grab the list of picklist values for the passed field on the sobject
        for (Schema.PicklistEntry a : pick_list_values) { //for all values in the picklist list
            List<String> lstPickval =new List<String>();
            lstPickval.add(a.getLabel());
            lstPickval.add(a.getValue());
            lstPickvals.add(lstPickval);
        }
        String response = JSON.serialize(lstPickvals);
        return response;
    }
    
    @AuraEnabled
    public static void saveCase(String recordId,String productJSON, Boolean senttoQBO)  {
        Id myId = recordId;
        String objectAPIName = myId.getSObjectType().getDescribe().getName();
        if( objectAPIName.containsIgnoreCase('Case') ) {
            Case cs = new Case();
            cs.Engineering_Quickbook_Product_Details__c  = productJSON;
            cs.Sent_to_QBO__c = senttoQBO;
            cs.Id = recordId;
            update cs;
        }
        else if( objectAPIName.containsIgnoreCase('Engineering__c') ) {
            Engineering__c engg = new Engineering__c();
            engg.Engineering_Quickbook_Product_Details__c  = productJSON;
            engg.Sent_to_QBO__c = senttoQBO;
            engg.Id = recordId;
            update engg;
        }
        
    }
    
    @AuraEnabled
    public static String validateCase(String recordId,String productJSON, Boolean senttoQBO) 
    {
        Id myId = recordId;
        Case cs = new Case();
        String objectAPIName = myId.getSObjectType().getDescribe().getName();
        if( objectAPIName.containsIgnoreCase('Case') ) {
            cs = [SELECT Id, CaseNumber, Engineering_Quickbook_Product_Details__c, Engineering_Quickbook_last_Sent_Data__c,Sent_to_QBO__c,
                  Vendor_Invoice_Number__c,Apply_Invoice_Fee__c,Selected_Engineering_Firm__c,Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c,
                  Service_Provider_Billing__r.qb_customer_id__c, Vendor_Pay_To__r.qb_vendor_id__c
                  FROM Case
                  WHERE id = :myId];
        }
        else if( objectAPIName.containsIgnoreCase('Engineering__c') )  {
            cs = [SELECT Id, CaseNumber, Engineering_Quickbook_Product_Details__c, Engineering_Quickbook_last_Sent_Data__c,Sent_to_QBO__c,
                  Vendor_Invoice_Number__c,Apply_Invoice_Fee__c,Selected_Engineering_Firm__c,Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c,
                  Service_Provider_Billing__r.qb_customer_id__c,  Vendor_Pay_To__r.qb_vendor_id__c,Service_Provider_Billing__c,Vendor_Pay_To__c
                  FROM Case
                  WHERE Engineering_Id__c = :myId];
        }
        String error = '';
        
        
        if( cs.Selected_Engineering_Firm__c == null ){
            error = 'Selected Engineering Firm has to be filled before sending to Quickbooks';
        }
        else if( cs.Apply_Invoice_Fee__c == false && cs.Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c == null  ) {
             error = 'Engineering Speciality fee has to be filled before sending to Quickbooks';
        }
        else if( senttoQBO == false && cs.Sent_to_QBO__c == false ) {
            error = 'Sent to QBO must be checked before Sending to Quickbooks';
        }
        else if( cs.Vendor_Invoice_Number__c == null || cs.Vendor_Invoice_Number__c == '' ) {
            error = 'Vendor Invoice Number must be filled before Sending to Quickbooks';
        }
        else if( cs.Service_Provider_Billing__c == null  ) {
            error = 'Invoice To field must be filled before Sending to Quickbooks';
        }
        else if( cs.Service_Provider_Billing__r.qb_customer_id__c == null || cs.Service_Provider_Billing__r.qb_customer_id__c == '' ) {
            error = 'Invoice to Account must have a valid QB Customer Id must be filled before Sending to Quickbooks';
        }
        else if(  cs.Apply_Invoice_Fee__c == false &&  cs.Vendor_Pay_To__c == null  ) {
            error = 'Bill to field must be filled before Sending to Quickbooks';
        }
        else if(  cs.Apply_Invoice_Fee__c == false &&  cs.Vendor_Pay_To__r.qb_vendor_id__c == null || cs.Vendor_Pay_To__r.qb_vendor_id__c == '' ) {
            error = 'Bill to Account must have a valid QB Vendor Id must be filled before Sending to Quickbooks';
        }
        
        
        if(error != null && error != '' ) {
            return error;
        }
        else {
           sendInvoicetoQB(recordId, productJSON,  senttoQBO); 
            return 'success';
        }
    }
    
    
    @AuraEnabled
    public static void sendInvoicetoQB(String recordId,String productJSON, Boolean senttoQBO)  {
        Id myId = recordId;
        Case caseObj = new Case();
        String objectAPIName = myId.getSObjectType().getDescribe().getName();
        if( objectAPIName.containsIgnoreCase('Case') ) {
            caseObj = [select id,Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,Engineering_Id__c,
                         Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, service_date__c, Vendor_Pay_To__r.qb_vendor_id__c, invoice_amount__c, 
                        QB_Invoice_Amount__c,  Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c,
                        Claim__c, Insured__c, Adjuster_Name__c, sent_to_qbo__c, Create_New_Supplement_Invoice__c, Supplement_Amount__c, surcharge__c,Claim_number__c,
                        Policyholder_Owner_Name__c,CaseNumber,Depreciation__c,Assignment_Type__c,State__c,ALE_Dates_Memo__c,Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c
                        from case where id=:myId];
        }
        else if( objectAPIName.containsIgnoreCase('Engineering__c') ) {
            caseObj = [select id,Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c, PRN_Program_Fee__c,Engineering_Id__c,
                         Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, service_date__c, Vendor_Pay_To__r.qb_vendor_id__c, invoice_amount__c, 
                        QB_Invoice_Amount__c,  Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c,
                        Claim__c, Insured__c, Adjuster_Name__c, sent_to_qbo__c, Create_New_Supplement_Invoice__c, Supplement_Amount__c, surcharge__c,Claim_number__c,
                        Policyholder_Owner_Name__c,CaseNumber,Depreciation__c,Assignment_Type__c,State__c,ALE_Dates_Memo__c,Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c
                        from case where Engineering_Id__c=:myId];
        }
        
        Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'Engineering sendInvoicetoQB';
        history.API_Request__c = recordId;
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try{
        
        String endPoint = 'invoice'+ '?minorversion=55';
        String Engineering_Fee_Product_Id = Label.Engineering_Fee_Product_Id;
        String Engineering_Fee_Product_Name = Label.Engineering_Fee_Product_Name;
        String serviceDate = String.valueOf( Date.today() ) ;
        Double totalAmount = 0;
        Double fee = 0;
        
        list<Object> mapOfLineItems = (list<Object>)JSON.deserializeUntyped(productJSON);
        
        List<Quickbooks_Connect__c> connectSettingInfos = [SELECT Id,Name, Access_Token__c, Expires_In_Time__c, RT_Expire_Time__c, Refresh_Token__c, AT_Expire_Time__c 
                                                           FROM QuickBooks_Connect__c WHERE Name='QuickBooks Setting Info'];
        
        Map<String,Map<String,String>> mapOfProducts = new Map<String,Map<String,String>>();
        if( caseObj.Apply_Invoice_Fee__c == true )
        {
            for(Object obj : mapOfLineItems)
            {
                Map<String,Object> mapOfInvoices = (Map<String,Object>)obj;
                totalAmount = totalAmount + Double.valueOf(mapOfInvoices.get('amount')) ;
            }
            fee = (totalAmount * caseObj.Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c)/100;
            Map<String,String> mapOfInvoice = new Map<String,String>();
            mapOfInvoice.put('prodId', Engineering_Fee_Product_Id);
            mapOfInvoice.put('productName', Engineering_Fee_Product_Name);
            mapOfInvoice.put('productDescription', '');
            mapOfInvoice.put('Qty', String.valueOf(1) );
            mapOfInvoice.put('UnitPrice',String.valueOf(fee) );
            mapOfInvoice.put('ServiceDate', serviceDate);
            mapOfInvoice.put('Amount', String.valueOf(fee));
            mapOfProducts.put('0', mapOfInvoice);
        }
        else
        {
            for(Object obj : mapOfLineItems)
            {
                Map<String,Object> mapOfInvoices = (Map<String,Object>)obj;
                String service = String.valueOf(mapOfInvoices.get('service')) ;
                String description = String.valueOf(mapOfInvoices.get('description')) ;
                String Qty = String.valueOf(mapOfInvoices.get('Quantity')) ;
                String rate = String.valueOf(mapOfInvoices.get('Rate')) ;
                String amount = String.valueOf(mapOfInvoices.get('amount')) ;
                String objId = String.valueOf(mapOfInvoices.get('Id')) ;
                totalAmount = totalAmount + Double.valueOf(mapOfInvoices.get('amount')) ;
                String[] productData = qboExtension.getProduct(service).split(';;');
                String prodId = productData[0];
                String productDescription = '';
                if(description != null && description != '') {
                    productDescription = description;                    
                }
                else{
                    productDescription =  productData[1];
                    mapOfInvoices.put('description',productDescription);
                }
                
                Map<String,String> mapOfInvoice = new Map<String,String>();
                mapOfInvoice.put('prodId', prodId);
                mapOfInvoice.put('productName', service);
                mapOfInvoice.put('productDescription', productDescription);
                mapOfInvoice.put('Qty', Qty);
                mapOfInvoice.put('UnitPrice', rate);
                mapOfInvoice.put('ServiceDate', serviceDate);
                mapOfInvoice.put('Amount', amount);
                mapOfProducts.put(objId, mapOfInvoice);
                obj = (Object) mapOfInvoices;
        System.debug('mapOfInvoice'+mapOfInvoice);
            }
        }
        System.debug('mapOfProducts'+mapOfProducts);
        Map<string, string> invoiceInfo = new Map<string, string>();
        String insuredName = caseObj.Policyholder_Owner_Name__c;
        if(insuredName!= null && insuredName.length() > 31)  {    insuredName = insuredName.substring(0, 30);
        }
        String ClaimNumber = caseObj.Claim_number__c;
        if(ClaimNumber!= null && ClaimNumber.length() > 31)  {  ClaimNumber = ClaimNumber.substring(0, 30);
        }
        String adjusterName = caseObj.CaseNumber + ' / ' + 'ENG';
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
                        invoiceInfo.put('stateId',stateId); invoiceInfo.put('stateName',state);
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
        //invoiceInfo.put('productId', prodId);
        // invoiceInfo.put('productDescription', productDescription);
        //invoiceInfo.put('productName', caseObj.Service_Provided__c);
        invoiceInfo.put('CustomerID', caseObj.Service_Provider_Billing__r.qb_customer_id__c);
        invoiceInfo.put('ClaimNumber', ClaimNumber);
        invoiceInfo.put('InsuredName',insuredName );
        invoiceInfo.put('AdjusterName', adjusterName);
        invoiceInfo.put('PRNCaseNumber', caseObj.CaseNumber);
        invoiceInfo.put('ALEDatesMemo', caseObj.ALE_Dates_Memo__c);
        invoiceInfo.put('ServiceDate', serviceDate);
        System.debug('invoiceInfo'+invoiceInfo);
        
        String invoiceBody = '';
        invoiceBody =  getInvoiceBody(invoiceInfo,mapOfProducts);
        
        history.API_Request__c = invoiceBody;
        System.debug('invoiceBody'+invoiceBody);
        
        String invResponse = qboExtension.getQboInfo(endPoint, 'invoice', 'POST', invoiceBody);
        String qbInvoiceId = qboExtension.getInvoiceId(invResponse);
        String qbInvoiceDocNumber = qboExtension.getInvoiceDocNumber(invResponse);
        String qbEmailTime = qboExtension.sendInvoiceToCustomer(caseObj, qbInvoiceId); 
        QboExtentionHelper.updateInvAmtCase(caseObj, Decimal.valueOf(totalAmount));
        if( caseObj.Apply_Invoice_Fee__c == false )
        { 
            Invoices__c invObj = createInvoice(caseObj, qbInvoiceId, qbInvoiceDocNumber, qbEmailTime, Decimal.valueOf(totalAmount));
            processBillInQBO(caseObj.id, invObj.Id, invObj.Name, QboExtentionHelper.getInvoiceType(caseObj), Decimal.valueOf(totalAmount));  
        }
        else
        {
            Invoices__c invObj = createInvoice(caseObj, qbInvoiceId, qbInvoiceDocNumber, qbEmailTime, Decimal.valueOf(fee));
        }
        qboExtension.updateCustomerEmail(caseObj.Service_Provider_Billing__r.qb_customer_id__c, caseObj.Service_Provider_Billing__c);
        qboExtension.updateSentToQboStatus(caseObj);
        productJSON = JSON.serialize(mapOfLineItems);
        caseObj.Engineering_Quickbook_Product_Details__c  = productJSON;
        caseObj.Engineering_Quickbook_last_Sent_Data__c  = productJSON;
        caseObj.Sent_to_QBO__c = false;
        caseObj.Apply_Invoice_Fee__c = false;
        update caseObj;
            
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
    
    
    public static string getInvoiceBody(Map<string, string> invoiceInfo,Map<String,Map<String,String>> mapOfProducts){
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
        String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
        String AdjusterName_field_Id = label.AdjusterName_field_Id;
        DateTime today = DateTime.now().addDays(30);
        String formattedDate = today.format('yyyy-MM-dd');
        System.debug('formattedDate=>'+formattedDate);
        
        String body = '{'+
            '"DueDate": "' + formattedDate + '",'+
            '"Line": [';
        
        for(String str : mapOfProducts.keySet() )
        {
            Map<String,String> mapOfInvoice = mapOfProducts.get(str);
            body = body + '{'+
                '"Description": "'+mapOfInvoice.get('productDescription')+'",'+
                '"SalesItemLineDetail": {'+
                '"Qty": "'+mapOfInvoice.get('Qty')+'",'+
                '"UnitPrice": "'+mapOfInvoice.get('UnitPrice')+'",'+
                '"ServiceDate": "'+mapOfInvoice.get('ServiceDate')+'",'+
                '"ItemRef": {'+                   
                '"name": "'+mapOfInvoice.get('productName')+'",'+
                '"value": "'+mapOfInvoice.get('prodId')+'"'+
                '}';
            if(invoiceInfo.get('classId') != null)
            {
                body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+
                    '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
            }
            body = body + '},'+
                '"DetailType": "SalesItemLineDetail",'+
                '"Amount": "'+mapOfInvoice.get('Amount')+'"'+                
                '},';
            
        }
        body = body.removeEnd(',');
        body = body + '],'+
            '"CustomerRef": {'+
            '"value": "'+invoiceInfo.get('CustomerID')+'"'+  
            '},'; 
        String ALEDatesMemo = invoiceInfo.get('ALEDatesMemo');
        if( ALEDatesMemo != null && ALEDatesMemo != '' )
        {
            body = body + '"CustomerMemo": {'+   '"value": "'+ALEDatesMemo+'"'+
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
            body = body +   ',"DepartmentRef": {'+'"value": "'+invoiceInfo.get('stateId')+'",'+  '"name": "'+invoiceInfo.get('state')+'"'+ '}'; 
        }
        
        
        
        body = body +  '}';
        return body;
        
    }
    
    
    public static Invoices__c createInvoice(Case caseObj, String qbInvoiceId, String qbInvoiceDocNumber, String qbEmailTime,Decimal totalAmount)  {
        Invoices__c invObj = new Invoices__c();
        invObj.name = 'Invoice ' + qbInvoiceDocNumber;
        invObj.Temp_Invoice_Name__c = qbInvoiceDocNumber;
        invObj.QB_Email_Time__c = qbEmailTime;
        invObj.QB_Invoice_Id__c = qbInvoiceId;
        invObj.Invoice_Status__c = 'UnPaid';
        invObj.case__c = caseObj.id;
        invObj.account__c = caseObj.Service_Provider_Billing__c;
        if( caseObj.Engineering_Id__c != null && caseObj.Engineering_Id__c != '' ) {
            invObj.Engineering__c = caseObj.Engineering_Id__c;
        }
        // Check if Surcharge and Peer Comp are active and add surcharge amount
        if(caseObj.Peer_Comp__c && caseObj.surcharge__c){      invObj.Amount__c = totalAmount + 125.00;
        }else{
            invObj.Amount__c = totalAmount;
        }
        invObj.type__c = QboExtentionHelper.getInvoiceType(caseObj);
        invObj.Managed_Repair_Network__c = caseObj.Managed_Repair_Network__c;
        invObj.Invoice_Date__c = system.today();
        insert invObj;
        return invObj;
    }
    
    
    @future (callout=true)
    public static void processBillInQBO(Id caseId, String invId, String invoiceName, String invType, Decimal invAmount) {
        Quickbooks_API_History__c history = new Quickbooks_API_History__c();
        history.Request_Name__c = 'Engineering processBillInQBO';
        history.API_Request__c = caseId;
        String reqId = '';
        String  historyResponse = 'Success';
        String ReqStatus = 'Success';
        try{
        Case caseObj = [select id,CaseNumber,Assignment_Type__c,Insured__c, Claim__c, Estimate_Amount__c, Apply_Deductible__c, Service_Provided__c, Deductible_Amount__c, Supplement__c, Peer_Comp_Reopened__c,
                        Depreciation__c, Insurance_Carrier_Already_Paid__c, Peer_Comp__c, Peer_Comp_Amount__c,  PRN_Program_Fee__c,Claim_number__c,Engineering_Id__c,
                        Service_Provider_Billing__c, Service_Provider_Billing__r.qb_customer_id__c, Vendor_Pay_To__r.qb_vendor_id__c,Policyholder_Owner_Name__c, 
                        invoice_amount__c, QB_Invoice_Amount__c, Vendor_Pay_To__c, Apply_Invoice_Fee__c, Managed_Repair_Network__c, Create_New_Supplement_Invoice__c, 
                        Bill_Expense_Category__c, Supplement_Amount__c,State__c,Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c,Vendor_Invoice_Number__c from case where id=:caseId];
        
        
        String endPoint = 'bill';
        
        if((QboExtentionHelper.getInvoiceType(caseObj)!=QboExtentionHelper.secondType || QboExtentionHelper.getInvoiceType(caseObj)!=QboExtentionHelper.thirdType)  
           && QboBillHelper.validateBill(caseObj))
        {
            List<Decimal> listOfAmounts = new List<Decimal>();
            listOfAmounts.add(invAmount);
            listOfAmounts.add(-(invAmount*caseObj.Selected_Engineering_Firm__r.Engineering_Specialty_Fee__c)/100);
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
            String billNumber = invoiceName.replaceAll('[^0-9]', '') + '-' + caseObj.Claim_number__c;
            if(billNumber.length()>21)     {      billNumber = billNumber.substring(0, 20);
            }
            String memoDescription = 'INV # '+ caseObj.Vendor_Invoice_Number__c;
            String adjuster = caseObj.CaseNumber +' / '+ 'ENG';
            
            String[] accountData = new String[]{};
            if(caseObj.Bill_Expense_Category__c != null)
            {
                accountData = QboBillHelper.getAccount(caseObj.Bill_Expense_Category__c).split(';;');
            }
            else
            {
                accountData.add(firstLineId);
                accountData.add('');
            }
            string bodyLine = prepareVendorBody(caseObj.Vendor_Pay_To__r.qb_vendor_id__c, billNumber, memoDescription, listOfAmounts, accountData,caseObj.Policyholder_Owner_Name__c, caseObj.Claim_number__c ,adjuster, invoiceInfo  );
            history.API_Request__c = bodyLine;
            System.debug('bodyLine=>'+bodyLine);
            String qboBillId = QboBillHelper.getBillId(QboExtension.getQboInfo(endPoint, 'bill', 'POST', bodyLine));
            Id billId = QboBillHelper.createBillObject(qboBillId, billNumber, caseObj, invId, QboExtentionHelper.getInvoiceType(caseObj), listOfAmounts);
            qboExtension.updateInvoiceWithBillId(invId, billId);
            if(caseObj.Peer_Comp_Reopened__c){QboBillHelper.turnOffPeerCompinCase(caseObj);}
            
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
    
     public static string prepareVendorBody(String vendorId, String billNumber, String memoDescription,  List<decimal> amt, String[] accountData,String InsuredName,String ClaimNumber , String adjuster,Map<string, string> invoiceInfo) {
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
         String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
         String AdjusterName_field_Id = label.AdjusterName_field_Id;
         DateTime today = DateTime.now().addDays(30);
         String formattedDate = today.format('yyyy-MM-dd');
         System.debug('formattedDate=>'+formattedDate);
         
         String body =  '{'+
             '"PrivateNote": "' + memoDescription + '",'+
             '"DocNumber": "' + billNumber + '",'+
             '"DueDate": "' + formattedDate + '",'+
             '"Line": [{'+
            '"AccountBasedExpenseLineDetail": {'+
            '"AccountRef": {'+
            '"value": "'+firstLineId+'"'+
            '}';
        if(invoiceInfo.get('classId') != null)
        {
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+  '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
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
            body = body +  ',"ClassRef": {'+'"value": "'+invoiceInfo.get('classId')+'",'+    '"name": "'+invoiceInfo.get('className')+'"'+ '}';  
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
            body = body +   ',"DepartmentRef": {'+'"value": "'+invoiceInfo.get('stateId')+'",'+ '"name": "'+invoiceInfo.get('state')+'"'+ '}'; 
        }
        body = body + '}';
        return body;
    }
    
}