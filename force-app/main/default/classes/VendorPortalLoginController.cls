public without sharing class VendorPortalLoginController {

    @AuraEnabled
    public static LoginResult loginPortal(String username, String password) {
        LoginResult result = new LoginResult();

        try {
            List<Contact> contacts = [SELECT Id, Email, Service_Provider__c, AccountId, portal_password__c 
                                    FROM Contact 
                                    WHERE Email = :username 
                                    AND Portal_Enable__c = true AND Active__c = true
                                    LIMIT 1];
            if (contacts.isEmpty()) {
                result.errorMessage = 'usernotfound';
                return result;
            }
            Contact user = contacts[0];
            if (user.portal_password__c != password) {
                result.errorMessage = 'invalidpassword';
                return result;
            }
            if(user.accountId == NULL && user.Service_Provider__c == NULL) {
                result.errorMessage = 'nocases';
                return result;
            }
            result.contactId = MyEncodingUtil.encodeString(user.Id);
            result.sessionId = generateRandomToken(64);
            System.debug('result.sessionId: ' + result.sessionId);
            Contact ct = new Contact(Id = user.Id, Portal_SessionId__c = result.sessionId);
            UPDATE ct;
            System.debug('ct.Id: ' + ct.Id);
            System.debug('ct.Portal_SessionId__c: ' + ct.Portal_SessionId__c);
            if (user.Service_Provider__c != null) {
                Integer caseCount = [SELECT COUNT() FROM Managed_Repair_Network__c WHERE Service_Provider__c = :user.Service_Provider__c];
                if (caseCount > 0) {
                    result.providerId = MyEncodingUtil.encodeString(user.Service_Provider__c);
                }
            }
            System.debug('user.AccountId: ' + user.AccountId);
            if (user.AccountId != null) {
                System.debug('user.AccountId: ' + user.AccountId);
                Integer engCaseCount = [SELECT COUNT() FROM Engineering__c WHERE Selected_Engineering_Firm__r.Engineer_Account__c = :user.AccountId];
                System.debug('engCaseCount: ' + engCaseCount);
                if (engCaseCount > 0) {
                    result.accountId = MyEncodingUtil.encodeString(user.AccountId);
                }
            }
        } catch (Exception e) {
            result.errorMessage = 'Exception: ' + e.getMessage();
        }
        return result;
    }
    private static String generateRandomToken(Integer length) {
        String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()';
        String token = '';
        for (Integer i = 0; i < length; i++) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length()); 
            token += chars.substring(idx, idx+1);
        }
        return token;
    }

    @AuraEnabled
    public static Boolean checkSessionStatus(String encryptedContactId, String sessionId) {
        if(String.isBlank(encryptedContactId) || String.isBlank(sessionId)) {
            return false;
        }
        String contactId = MyEncodingUtil.decodeString(encryptedContactId);
        Contact ct = [SELECT Id, Portal_SessionId__c FROM Contact WHERE Id = :contactId LIMIT 1];
        if (ct.Portal_SessionId__c == sessionId) {
            return true;
        }
        return false;
    }

    @AuraEnabled
    public static String resetloginPassword(String email) {
        try {
            List<Contact> contacts = [
                SELECT Id, FirstName, LastName, Email, portal_password__c 
                FROM Contact 
                WHERE Email = :email 
                LIMIT 1
            ];

            if (contacts.isEmpty()) {
                return 'User not found';
            }

            Contact ct = contacts[0];
            String newPassword = passwordGenerator(8);
            ct.Portal_Password__c = newPassword;
            UPDATE ct;
            System.debug('ct.Id: ' + ct.Id);
            
                OrgWideEmailAddress[] orgEmails = [
                    SELECT Id 
                    FROM OrgWideEmailAddress 
                    WHERE Address = 'vendorupdates@hancockclaims.com' 
                    LIMIT 1
                ];
                
                Id orgWideEmailId = orgEmails.isEmpty() ? null : orgEmails[0].Id;
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTargetObjectId(ct.Id);
                mail.setSaveAsActivity(true);
                mail.setTemplateId(null);
                mail.setOrgWideEmailAddressId(orgWideEmailId);
                mail.setToAddresses(new List<String>{ct.Email});
                mail.setSubject('Vendor Portal Password Reset - Hancock Claims Consultants');
                
                String body = '<html><body>';
                body += '<p>Dear ' + (String.isNotBlank(ct.LastName) ? ct.LastName : 'User') + ',</p>';
                body += '<p>Your portal password has been reset. Please use the temporary password below to log in:</p>';
                body += '<p><b>Temporary Password: ' + newPassword + '</b></p>';
                body += '<p>We recommend changing your password after logging in.</p>';
                body += '<br/><p>Regards,<br/>Hancock Claims Consultants</p>';
                body += '</body></html>';
                
                mail.setHtmlBody(body);
                
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                System.debug('mail: ' + mail);
        } catch (Exception e) {
            return 'Failed' + e.getMessage();
        }
        return 'Success';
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

    // Wrapper Class
    public class LoginResult {
        @AuraEnabled public String contactId;
        @AuraEnabled public String accountId;
        @AuraEnabled public String providerId;
        @AuraEnabled public String sessionId;
        @AuraEnabled public String errorMessage;
    }
    
}