public class IONAPIResubmitCorrectionService {
    
    @InvocableMethod(label='Resubmit Same Form' description='Resubmit same form for correction')
    public static List<ResponseParams> processString(List<RequestParams> requestList) {
        List<ResponseParams> responseList = new List<ResponseParams>();
        ResponseParams response = new ResponseParams();
        
        if(requestList[0].IONUserId == NULL || requestList[0].FormUniqueId == NULL){
            throw new IllegalArgumentException('InputParameters cannot be empty.');
        }
        
        String body = '{"userId":' +'"'+requestList[0].IONUserId+'"';
        if (String.isNotBlank(requestList[0].Instructions)) {
            body += ',"metadata": { "notes":' +'"'+requestList[0].Instructions+'"'+ '}}';
        } else {
            body += '}';
        }
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:ION_API/api/1.1/data/'+requestList[0].FormUniqueId+'/edit'); 
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            response.outputResponse = 
                '<p style="font-size: 14px; text-align: center; color: #388E3C; font-weight: bold;">' +
                '✅ Form resubmission successful.<br/>' +
                'The form with the filled-in data has been successfully transferred to the new user.' +
                '</p><br/>';
            ION_Form__c formRec = getIONFormToUpdate(requestList[0].FormUniqueId); 
            System.debug('FORMDS '+formRec);
            if(formRec != NULL){
                formRec.Status__c = 'Dispatched';
                UPDATE formRec;
            }
            sendEmail(requestList[0].MRNId, requestList[0].Instructions, requestList[0].IONUserId);
        }else{
            response.outputResponse = 
                '<p style="font-size: 14px; text-align: center; color: #D32F2F; font-weight: bold;">' +
                '⚠ Form resubmission process failed.<br/>' +
                'ErrorCode: ' + res.getStatusCode() + '<br/>' +
                'ErrorMessage: ' + res.getBody() + 
                '</p><br/>'; 
        }
        responseList.add(response);
        return responseList;  
    }
    
    public static ION_Form__c getIONFormToUpdate(String formResponseId){
        try{
            return [SELECT Id, Status__c FROM ION_Form__c WHERE Form_Reference_Id__c =: formResponseId];
        }catch(Exception e){
            System.debug('ERROR OCC: '+e.getMessage());
            return NULL;
        }
    }
    
    public static void sendEmail(String MRNId, String instructions, String IONUserId){
        Messaging.SingleEmailMessage emailMsg = new Messaging.SingleEmailMessage();
        
        List<Contact> IONContact = [SELECT Id, FirstName, Lastname, Email, ION_UserId__c FROM Contact WHERE ION_UserId__c =: IONUserId];
        List<Managed_Repair_Network__c> MRNrecord = [SELECT Id, Claim__c, Service_Provider__r.Assignment_E_mail__c FROM Managed_Repair_Network__c WHERE Id =: MRNId LIMIT 1];
        OrgWideEmailAddress[] orgWideEmails = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address = 'customercare@hancockclaims.com' LIMIT 1];
        String logoURL = label.Hancock_Claims_Logo_Link;
        if (IONContact.isEmpty() || MRNrecord.isEmpty() || String.isBlank(IONContact[0].Email) || String.isBlank(MRNrecord[0].Service_Provider__r.Assignment_E_mail__c)) {
            System.debug('Email sending skipped due to missing email addresses.');
            return;
        }
        
        List<String> ToAddressEmails = new List<String>{IONContact[0].Email, MRNrecord[0].Service_Provider__r.Assignment_E_mail__c};
        String htmlBody = ''
            + '<p>Hello Team,</p>'
            + '<p>The following Tree Removal claim, which was previously submitted, has been resent for additional information:</p>'
           // + '<br>'
            + '<p><b>Claim Number :</b> ' + MRNrecord[0].Claim__c + '</p>'
            + '<p><b>Additional information needed :</b> ' + instructions + '</p>'
            + '<br>'
            + '<p>The form has been directly assigned to <b>' + IONContact[0].FirstName + ' ' + IONContact[0].Lastname +' (' + IONContact[0].Email + ')</b>.</p>'
            + '<p>The user will be able to see this claim directly in their inbox.</p>'
            + '<p>If you have any questions, feel free to contact us at <a href="mailto:customercare@hancockclaims.com">customercare@hancockclaims.com</a>.</p>'
            + '<p>We look forward to assisting you!<br/><br/>The Hancock Claims Consultants Team</p>'
        	+ '<img src="'+logoURL+'" alt="Hancock Logo" width="150" height="150" style="margin-top:10px;"/>';
        
            emailMsg.setSubject('Additional Information Needed for Claim - '+MRNrecord[0].Claim__c);
        emailMsg.setToAddresses(ToAddressEmails);
        emailMsg.setHtmlBody(htmlBody);       
        if(!orgWideEmails.isEmpty()) {
            emailMsg.setOrgWideEmailAddressId(orgWideEmails[0].Id);
        }
        emailMsg.setWhatId(MRNId); 
        
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ emailMsg });
    }
    
    public class RequestParams {
        @InvocableVariable(label='IONUserId' required=true)
        public String IONUserId;
        @InvocableVariable(label='FormUniqueId' required=true)
        public String FormUniqueId;
        @InvocableVariable(label='Instructions' required=true)
        public String Instructions;
        @InvocableVariable(label='MRNId' required=true)
        public String MRNId;
    }
    
    public class ResponseParams {
        @InvocableVariable(label='Response')
        public String outputResponse;
    }
    
}