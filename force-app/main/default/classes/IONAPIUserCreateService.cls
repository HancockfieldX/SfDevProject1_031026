public class IONAPIUserCreateService {
    
    @InvocableMethod(label='Create a user in ION' description='Accepts a string from Flow, processes it, and returns an output.')
    public static List<ResponseParams> processString(List<RequestParams> requestList) {
        System.debug('Received input: ' + JSON.serialize(requestList));
        List<ResponseParams> sendBackCollection = new List<ResponseParams>();
        ResponseParams response = new ResponseParams(); 
        List<Contact> UpdateContacts = new List<Contact>();
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        
        response.body = NULL;
        if (requestList.isEmpty() || String.isBlank(requestList[0].inputString)) {
            throw new IllegalArgumentException('Input string cannot be empty.');
        }
        Set<String> ContactIdsSet = new Set<String>();
        for (String eachId : requestList[0].inputString.split(';')) {
            ContactIdsSet.add(eachId.trim()); 
        }
        String GroupId = requestList[0].inputGroupId;
        try {
            System.debug('CT IDSS'+ ContactIdsSet);
            List<Contact>  contactRecords = [SELECT Id, firstName, lastName, Email, Phone, ION_UserId__c, Is_Deleted__c  FROM Contact WHERE Id IN :ContactIdsSet];
            OrgWideEmailAddress orgWideEmails = [SELECT Id FROM OrgWideEmailAddress WHERE Address = 'customercare@hancockclaims.com' LIMIT 1];
            List<responseWrapper> responseCollection = new List<responseWrapper>();
            String password;
            
            for(Contact ct : contactRecords){
                responseWrapper rp = new responseWrapper();
                
                Map<String, Object> requestBody = new Map<String, Object>();
                requestBody.put('username', ct.Email);
                requestBody.put('role', 'ProntoMobileOnly');
                requestBody.put('email', ct.email);
                requestBody.put('firstName', ct.firstName);
                requestBody.put('lastName', ct.lastName);
                requestBody.put('companyName', 'Hancock Claims Consultants');
                requestBody.put('phoneNumber', '');
                requestBody.put('sendWelcomeEmail', false);
                List<String> groupIds = new List<String>{GroupId};
                    requestBody.put('groupIds', groupIds);
                password = passwordGenerator(12);
                ct.ION_Temp_Password__c = password;
                requestBody.put('password',password);
                System.debug('PASSS:: '+password);
                //requestBody.put('password','&*(^87s6d7698&^SDa13A');
                String jsonBody = JSON.serialize(requestBody);
                System.debug('JSNNS'+ jsonBody);
                
                HttpRequest req = new HttpRequest();
                req.setEndpoint('callout:ION_API/api/1.1/users'); 
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                req.setBody(jsonBody);
                
                Http http = new Http();
                HttpResponse res = http.send(req);
                rp.ContactName = ct.FirstName+''+ct.LastName;
                if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                    ct.Is_Deleted__c = false;
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    if (responseMap.containsKey('identifier')) {
                        ct.ION_UserId__c = (String) responseMap.get('identifier');
                        UpdateContacts.add(ct);
                    }
                    rp.Status = 'Success';
                    rp.response = 'User Created in ION with UserId : '+ct.ION_UserId__c;
                    System.debug('SUCCESS: ' + res.getStatusCode() +' ::: '+ res.getBody()+' ::: '+ct.ION_UserId__c);
                    
                    // Send Welcome Email from Salesforce:::::::
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    mail.setTargetObjectId(ct.Id); 
                    //mail.setWhatId(ct.Id);
                    mail.setTemplateId([SELECT Id FROM EmailTemplate WHERE DeveloperName = 'ION_Welcome_Email' LIMIT 1].Id);
                    mail.setOrgWideEmailAddressId(orgWideEmails.Id);
                    mail.setToAddresses(new String[]{ct.Email}); 
                    mail.setSaveAsActivity(true);
                    emailsToSend.add(mail);
                    //Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                    
                } else {
                    rp.Status = 'Failed';
                    rp.response = res.getBody();
                    System.debug('ERROR: ' + res.getStatusCode() +' ::: '+ res.getBody());
                }
                responseCollection.add(rp);
            }
            
            String tableResponse = '<table border="1" style="border-collapse: collapse; width: 100%;">';
            tableResponse += '<tr style="background-color: #f2f2f2; font-weight: bold;">' +
                '<th style="padding: 8px; text-align: left;">Contact Name</th>' +
                '<th style="padding: 8px; text-align: left;">Status</th>' +
                '<th style="padding: 8px; text-align: left;">Response</th>' +
                '</tr>';
            
            for (responseWrapper rp : responseCollection) {
                tableResponse += '<tr>' +
                    '<td style="padding: 8px; text-align: left;">' + rp.ContactName + '</td>' +
                    '<td style="padding: 8px; text-align: left; color: ' + 
                    (rp.Status == 'Success' ? 'green' : 'red') + ';">' + rp.Status + '</td>' +
                    '<td style="padding: 8px; text-align: left;">' + rp.response + '</td>' +
                    '</tr>';
            }
            
            tableResponse += '</table>';
            
            response.body = tableResponse;
            
            UPDATE UpdateContacts;
            if (!emailsToSend.isEmpty()) {
                Messaging.SendEmailResult[] results = Messaging.sendEmail(emailsToSend);
            }
            
        } catch (Exception e) {
            response.body = 'Error Occured : '+e.getMessage();
            System.debug('Exception: ' + e.getMessage());
        }
        //System.enqueueJob(new IONAPIUserServiceQueueable(ContactIdsSet));
        sendBackCollection.add(response);
        return sendBackCollection;
    }
    
    public static String passwordGenerator(Integer len) {
        String upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        String lower = 'abcdefghijklmnopqrstuvwxyz';
        String digits = '0123456789';
        String special = '@#$%&';
        String all = upper + lower + digits + special;
        List<String> chars = new List<String>();
        Integer i;
        i = rand(upper.length());
        chars.add(upper.substring(i, i + 1));
        i = rand(lower.length());
        chars.add(lower.substring(i, i + 1));
        i = rand(digits.length());
        chars.add(digits.substring(i, i + 1));
        i = rand(special.length());
        chars.add(special.substring(i, i + 1));
        while (chars.size() < len) {
            i = rand(all.length());
            chars.add(all.substring(i, i + 1));
        }
        for (Integer x = chars.size() - 1; x > 0; x--) {
            Integer j = rand(x + 1);
            String temp = chars[x];
            chars[x] = chars[j];
            chars[j] = temp;
        }
        return String.join(chars, '');
    }
    private static Integer rand(Integer max) {
        return Math.mod(Math.abs(Crypto.getRandomInteger()), max);
    }
 
    public class RequestParams {
        @InvocableVariable(label='Contact Ids' required=true)
        public String inputString;
        @InvocableVariable(label='Group Id' required=true)
        public String inputGroupId;
    }
    
    public class responseWrapper {
        public String ContactName;
        public String Status;
        public String response;  
    }
    
    public class ResponseParams {
        @InvocableVariable(label='Response')
        public String body;
        @InvocableVariable(label='Response Code')
        public String responseCode;
    }   
}