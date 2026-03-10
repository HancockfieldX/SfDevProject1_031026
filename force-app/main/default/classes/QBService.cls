public class QBService {
    
    @InvocableMethod(label='QuickBook Service' description='Call QuickBook Service' category='QuickBook')
  	public static List<ReturnVariables> callQuickBook(List<RequestVariables> requests) {
        List<ReturnVariables> response = new List<ReturnVariables>();
        ReturnVariables result = new ReturnVariables();
        result.responses = new List<QBCustomerResponseJSON>();
        for(RequestVariables rVariable:requests){
            if(rVariable.service == 'Customer'){
            	for(Id id: rVariable.ids){
            		result.responses.add(createCustomer(id));
            	}
            }else if (rVariable.service == 'Invoice'){
                for(Id id: rVariable.ids){
                    createInvoice(Id);
                }
            }
        }
        response.add(result);
        return response;
  	}
    
    public class RequestVariables{
        @InvocableVariable(label='List Of Id')
        public List<Id> ids;
        @invocableVariable(label='Service Name')
        public String service;
    }
    
    public class ReturnVariables{
        @InvocableVariable
        public List<QBCustomerResponseJSON> responses;
    }

    public static QBCustomerResponseJSON createCustomer(Id recordId){
        Service_Provider_Questionnaire__c serviceProvider = [SELECT QuickBook_Id__c,Email__c,Legal_Company_Name__c,City__c,Address__c,State_Province_Region__c,
                                                             Postal_Zip_Code__c,Country__c,Phone_Number__c,First_Name__c,Last_Name__c
                                                             FROM Service_Provider_Questionnaire__c WHERE Id=:recordId limit 1];
        return QBCallout.createCustomer(mapCustomerData(serviceProvider));
    }
    
    public static String createInvoice(Id recordId){
        Service_Provider_Questionnaire__c serviceProvider = [SELECT QuickBook_Id__c,Program_Setup_Fee_Amount__c
                                                            FROM Service_Provider_Questionnaire__c
                                                             WHERE Id=:recordId
                                                            ];
        QBInvoice.invoice qbInv = new QBInvoice.invoice();
        QBInvoice.ItemRef ItemRef = new QBInvoice.ItemRef('1','Service');
        List<QBInvoice.line> invLines = new List<QBInvoice.line>();
        QBInvoice.SalesItemLineDetail salesItemLineDetail = new QBInvoice.SalesItemLineDetail(ItemRef,null,null);
        QBInvoice.line invLine = new QBInvoice.line(Integer.valueOf(serviceProvider.Program_Setup_Fee_Amount__c),null,salesItemLineDetail);
        invLines.add(invLine);
        qbInv.Line = invLines;
        qbInv.CustomerRef = new QBInvoice.CustomerRef(null,String.valueOf(serviceProvider.QuickBook_Id__c));
        return QBCallout.createInvoice(JSON.serialize(qbInv));
    }
    
    
    public static String mapCustomerData(Service_Provider_Questionnaire__c acc) {
    QBCustomerJSON.Customer customer = new QBCustomerJSON.Customer();
	customer.GivenName = acc.First_Name__c;
	customer.FamilyName = acc.Last_Name__c;
	customer.DisplayName = acc.First_Name__c;
    //Map given account fields
    customer.CompanyName = acc.Legal_Company_Name__c;
    //customer.Taxable ;
    //customer.SyncToken = acc.QB_SyncToken__c;
    customer.sparse = true;

    //Create Shipping address
    QBCustomerJSON.BillAddr shipAddy = new QBCustomerJSON.BillAddr();
    shipAddy.City = acc.City__c;
    shipAddy.Line1 = acc.Address__c;
    shipAddy.CountrySubDivisionCode = acc.State_Province_Region__c;
    shipAddy.PostalCode = acc.Postal_Zip_Code__c;
    shipAddy.Country = acc.Country__c;
    customer.ShipAddr = shipAddy;

    customer.PrintOnCheckName = acc.First_Name__c;
    //Create Primary Phone
    QBCustomerJSON.PrimaryPhone phone = new QBCustomerJSON.PrimaryPhone();
    phone.FreeFormNumber = acc.Phone_Number__c;
    customer.PrimaryPhone = phone;
    QBCustomerJSON.PrimaryEmailAddr primaryEmail = new QBCustomerJSON.PrimaryEmailAddr();
    primaryEmail.Address = acc.Email__c;
    customer.PrimaryEmailAddr = primaryEmail; //does not have correct mapping
    customer.Job = false;
    customer.IsProject = false;
    customer.Id = acc.QuickBook_Id__c;

    //Create Billing Address
    QBCustomerJSON.BillAddr billAddy = new QBCustomerJSON.BillAddr();
    billAddy.City = acc.City__c;
    billAddy.Line1 = acc.Address__c;
    billAddy.CountrySubDivisionCode = acc.State_Province_Region__c;
    billAddy.PostalCode = acc.Postal_Zip_Code__c;
    //billAddy.Lat = String.valueOf(acc.BillingLatitude);
    //billAddy.Long_x = String.valueOf(acc.BillingLongitude);
    billAddy.Country = acc.Country__c;
    customer.BillAddr = billAddy;

    customer.Active = true;

    return JSON.serialize(customer, true).replace('"Long_x":', '"Long":');
  }
    
    public static QBInvoice.Invoice mapInvoice(Map<string, string> invoiceInfo){
        DateTime today = DateTime.now().addDays(30);
        String formattedDate = today.format('yyyy-MM-dd');
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
        String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
        String AdjusterName_field_Id = label.AdjusterName_field_Id;
        
        QBInvoice.Invoice invoice = new QBInvoice.Invoice();
        invoice.DueDate = formattedDate;
        List<QBInvoice.Line> invoicelines = new List<QBInvoice.Line>();
        QBInvoice.Itemref Itemref = new QBInvoice.Itemref(invoiceInfo.get('productName'),invoiceInfo.get('productId'));
        QBInvoice.SalesItemLineDetail salesItemLineDetail= new QBInvoice.SalesItemLineDetail(itemref,Integer.valueOf(invoiceInfo.get('Qty')),Integer.valueOf(invoiceInfo.get('UnitPrice')));
        QBInvoice.Line line = new QBInvoice.Line(Integer.valueOf(invoiceInfo.get('Amount')),'SalesItemLineDetail',salesItemLineDetail);
        line.Description = invoiceInfo.get('productDescription');
        invoiceLines.add(line);
        if(invoiceInfo.containsKey('Surcharge')){
            Itemref = new QBInvoice.Itemref('MRP Program:Comparative Estimate Surcharge - AIIC','120');
        	salesItemLineDetail= new QBInvoice.SalesItemLineDetail(itemref,Integer.valueOf(invoiceInfo.get('Qty')),Integer.valueOf(invoiceInfo.get('Surcharge')));
            line = new QBInvoice.Line(Integer.valueOf(invoiceInfo.get('Amount')),'SalesItemLineDetail',salesItemLineDetail);
        	line.Description = 'Comparative Estimate Surcharge - Approved by AIIC Management';
        	invoiceLines.add(line);        
        }
        invoice.Line = invoiceLines;
        if(!String.isBlank(invoiceInfo.get('ALEDatesMemo')))
        {
            QBInvoice.CustomerMemo custMemo= new QBInvoice.CustomerMemo(invoiceInfo.get('ALEDatesMemo'));
            invoice.CustomerMemo = custMemo;
        }
        invoice.CustomerRef = new QBInvoice.CustomerRef(null,invoiceInfo.get('CustomerID'));
        invoice.BillEmail = new QBInvoice.BillEmail('automation@hancockclaims.com');
        invoice.AllowOnlineACHPayment=true;
        invoice.DepartmentRef = new QBInvoice.DepartmentRef(invoiceInfo.get('state'),invoiceInfo.get('stateId'));
        List<QBInvoice.CustomField> customField = new List<QBinvoice.CustomField>();
        customField.add(new QBInvoice.CustomField(Insured_Name_Custom_Field_Id,'StringType','Insured Name',invoiceInfo.get('InsuredName')));
        customField.add(new QBInvoice.CustomField(Claim_Number_Field_Id,'StringType','Claim Name',invoiceInfo.get('ClaimNumber')));
        customField.add(new QBInvoice.CustomField(AdjusterName_field_Id,'StringType','Adjuster Name',invoiceInfo.get('AdjusterName')));
        invoice.CustomField = customField;
        return invoice;
    }
    
    public static QBBill.Bill mapBill(Map<String,Object> invoiceInfo){
        string firstLineId = label.QB_Engg_FirstlineId; //'7';//34-Prod
    	string secondLineId =  label.QB_Engg_SecondlineId; //'9';//50-Prod
    
        DateTime today = DateTime.now().addDays(30);
        String formattedDate = today.format('yyyy-MM-dd');
        String Insured_Name_Custom_Field_Id = label.Insured_Name_Custom_Field_Id;
        String Claim_Number_Field_Id = label.Claim_Number_Field_Id;
        String AdjusterName_field_Id = label.AdjusterName_field_Id;
         
        QBBill.Bill qBBill = new QBBill.Bill();
        QBBill.VendorRef vendor = new QBBill.VendorRef('value',(String)invoiceInfo.get('vendorId'));
        QBBill.CustomerRef customerRef = new QBBill.CustomerRef('value',(String)invoiceInfo.get('CustomerID'));
		QBBill.AccountRef accountRef = new QBBill.AccountRef('value',firstLineId);
         QBBill.AccountBasedExpenseLineDetail abeld = new QBBill.AccountBasedExpenseLineDetail(accountRef,customerRef,null);
         List<QBBill.Line> lines = new List<QBBill.Line>();
         lines.add(new QBBill.line('AccountBasedExpenseLineDetail',(Decimal)invoiceInfo.get('amt0'),(String)invoiceInfo.get('lineId'),(String)invoiceInfo.get('lineDesc'),abeld));
         accountRef = new QBBill.AccountRef('value',secondLineId);
         abeld = new QBBill.AccountBasedExpenseLineDetail(accountRef,customerRef,null);
         lines.add(new QBBill.line('AccountBasedExpenseLineDetail',(Decimal)invoiceInfo.get('amt1'),'2',null,abeld));
        qBBill.VendorRef = vendor;
        qBBill.Line = lines;        
        return qbBill;
    }
}