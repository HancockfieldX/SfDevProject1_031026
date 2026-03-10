/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 09-25-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class relatedServiceProviderListController {
    @AuraEnabled
    public static List<Service_Provider_Zip_Code_Junction__c> getServiceProvider(String recordId)
    {
        // Get service provider junction
        List<Service_Provider_Zip_Code_Junction__c> serviceProviderList =
            [SELECT Id,Service_Provider__r.Name,
        Service_Provider__r.Status__c,
        Service_Provider__r.Non_Qualified__c,
        Service_Provider__r.CSPR_ClientComplianceStatus__c,
        Service_Provider__r.Contractor_Water_Mitigation__c, 
        Service_Provider__r.Expert_Services_Cleaning_Structural_Fire__c, 
        Service_Provider__r.Contractor_Contractor_Referral__c,
        Service_Provider__r.Tarping__c,
        Service_Provider__r.Board_up__c,
        Service_Provider__r.Enable_ION__c,
        Service_Provider__r.Tree_Removal__c  
        FROM Service_Provider_Zip_Code_Junction__c WHERE Zip_Code__c=:recordId ORDER BY Service_Provider__r.Enable_ION__c DESC NULLS LAST];
        
        return serviceProviderList;
    }
    
    @AuraEnabled
    public static Service_Provider_Questionnaire__c getFieldData(String recordId)
    {
        Id decodedId = (Id) MyEncodingUtil.decodeString(recordId);
        Id providerId;
        
        if (decodedId.getSObjectType() == Account.sObjectType) {
            providerId = [SELECT Service_Provider__c FROM Account WHERE Id=:decodedId LIMIT 1].Service_Provider__c;
        } else {
            providerId = decodedId;
        }
        
        try {
            
            Service_Provider_Questionnaire__c spq =
                [SELECT Name,Website__c,Company_Name__c,First_Name__c,Last_Name__c,
                   Email__c,Phone_Number__c,Fax_Number__c,Address__c,Address_Line_2__c,City__c,State_Province_Region__c,Postal_Zip_Code__c,
                   Country__c,Symbility_ID__c,Xactnet_Address__c,Provider_Type__c,Master_Service_Category__c,Profile_Status__c,Legal_Company_Name__c,
                   Services_Performed__c,DBA__c,Secondary_Service_Category__c,Profile__r.Name,Status__c,Federal_Tax_ID_Number__c,Assignment_E_mail__c
                FROM Service_Provider_Questionnaire__c WHERE Id=:providerId LIMIT 1];
            return spq;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void saveFieldData(String recordId, String encryptedContactId, Map<String, Object> updatedFields) {
        try
        {
            Id decodedId = (Id) MyEncodingUtil.decodeString(recordId);
            if (decodedId == null || updatedFields == null || updatedFields.isEmpty()) {
                throw new AuraHandledException('Invalid input: recordId and updatedFields are required.');
            }
            
            Id spqId;
            String section;
            if (decodedId.getSObjectType() == Account.SObjectType) {
                // Lookup SPQ related to Account
                spqId = [
                SELECT Service_Provider__c 
                FROM Account 
                WHERE Id = :decodedId 
                LIMIT 1
            ].Service_Provider__c;
                section = 'Engineering';
            } else {
                // Already an SPQ Id
                spqId = decodedId;
                section = 'Managed Repairs';
            }
            
            Service_Provider_Questionnaire__c sp = [Select Id, Name, Services_Performed__c From Service_Provider_Questionnaire__c Where Id =: spqId];
            String vendorName = sp.Name ?? 'N/A';
            Map<String, Object> oldFields = New Map<String, Object>();
            
            if (updatedFields.containsKey('Name') && encryptedContactId != null) {
                
                oldFields.put('Name', sp.Name);
            }
            if(updatedFields.containsKey('Services_Performed__c')){
                oldFields.put('Services_Performed__c', sp.Services_Performed__c);
            }
            
            Service_Provider_Questionnaire__c spq = new Service_Provider_Questionnaire__c(Id = spqId);
            for (String field : updatedFields.keySet()) {
                spq.put(field, updatedFields.get(field));
            }
            update spq;
            
            String contactId = MyEncodingUtil.decodeString(encryptedContactId);
            
            
            if (updatedFields.containsKey('Name') || updatedFields.containsKey('Services_Performed__c')) {
                
                sendEmailOnFieldChange(contactId, section, updatedFields, oldFields, vendorName);
            }
            
        }
        catch(Exception e)
        {
            System.debug('Error in saveFieldData: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    public static String sendEmailOnFieldChange(String contactId, String section, Map<String, Object> updatedFields, Map<String, Object> oldFields, String vendorName) {
        try {
                List<OrgWideEmailAddress> orgWideEmailAddresses = [
                    SELECT Id, Address
                    FROM OrgWideEmailAddress
                    WHERE Address = 'vendorupdates@hancockclaims.com'
                ];
                
                Map<String, Global_Constant__mdt> mapGlobalConstants = Global_Constant__mdt.getAll();
                List<String> vendorUpdatesEmail = mapGlobalConstants.get('VendorUpdates_Email').Value__c.split(',');

                List<Contact> con = [Select Id, Email, Name From Contact Where Id =: contactId LIMIT 1];
                String updatedByEmail= con[0].Email ?? 'N/A';
                String updatedByName = con[0].Name ?? 'N/A';
                List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
                if(updatedFields.containsKey('Name'))
                {
                    String htmlBody = '<html>'
                    + '<style type="text/css">'
                    + 'body { font-family: system-ui, sans-serif; line-height: 1.5; }'
                    + '</style>'
                    + '<body>'
                    + '<p>Hello Team,</p>'
                    + '<p>A vendor admin user has updated company information in the Vendor Portal. Please review the changes below:</p>'
                    + '<p>Updated Section: '+section+'</p>'
                    + '<p>Field(s) Edited: Company Name</p>'
                    + '<p>Previous Value: '+oldFields.get('Name')+'</p>'
                    + '<p>New Value: '+updatedFields.get('Name')+'</p>'
                    + '<p>Updated By: '+updatedByEmail+'</p>'
                    + '<p>Date & Time: '+System.now()+'</p>'
                    + '<p>This is an automated notification.</p>'
                    + '<p>Thank you,<br/>Vendor Portal System</p>'
                    + '<a href="https://hancockclaims.com/" target="_blank">'
                    + '<img src="' + System.Label.Hancock_Logo_Horizantal + '" alt="Hancock Claims Consultants" width="200"/>'
                    + '</a>'
                    + '</body></html>';
                
               
 
                Messaging.SingleEmailMessage emailmsg = new Messaging.SingleEmailMessage();
                emailmsg.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                emailmsg.setToAddresses(vendorUpdatesEmail);
                emailmsg.setSubject('HRN Vendor Portal Alert: Company/Firm Information Edited');
                emailmsg.setHtmlBody(htmlBody);
                emails.add(emailmsg);
                }
                if (updatedFields.containsKey('Services_Performed__c')) 
                {
                        
                        String companyName = (String) updatedFields.get('Name') ?? vendorName;   
                        String subject = 'Services Performed Information Updated in Vendor Portal for '+companyName;
                        String template =
                        'Hello Team,<br/><br/>' +
                        'A vendor admin user has updated company\'s services performed information in the Vendor Portal.<br/><br/>' +
                        'Please review the changes below:<br/><br/>' +
                        
                        '<b>Vendor Information:</b>{0}<br/><br/>'+
                        
                        '<b>Updated Section:</b> {1}<br/><br/>' +

                        '<b>Field(s) Edited:</b> {2}<br/><br/>' +

                        '<b>Previous Value:</b> {3}<br/><br/>' +

                        '<b>New Value:</b> {4}<br/><br/>' +

                        '<b>Updated By:</b><br/><br/>' +
                        '&nbsp;&nbsp;&nbsp;Name: {5}<br/><br/>'+
                        '&nbsp;&nbsp;&nbsp;Email: {6}<br/><br/>'+

                        '<b>Date & Time:</b> {7}<br/><br/>' +

                        'This is an automated notification.<br/><br/>' +
                        'Thank you,<br/>' +
                        '<b>Vendor Portal System</b>';

                        String body = String.format(template, new List<String>{
                        companyName,
                        section,
                        'Services Performed',
                        String.valueOf(oldFields.get('Services_Performed__c')),
                        String.valueOf(updatedFields.get('Services_Performed__c')),
                        updatedByName,
                        updatedByEmail,
                        String.valueOf(System.now())
                        });

                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        if(!orgWideEmailAddresses.isEmpty()) email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                        if(!vendorUpdatesEmail.isEmpty()) email.setToAddresses(vendorUpdatesEmail);
                        email.setSubject(subject);
                        email.setHtmlBody(body);
                        emails.add(email);
                }
                
                
                if (!emails.isEmpty()) {
                    Messaging.sendEmail(emails);
                }
            return 'Success';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}