@isTest
public class EmailControllerTest {
    @testSetup 
    static void testPopulateParentCase() {
        Engineering__c engg = new Engineering__c();
        engg.Claim_Number__c = 'Test Claim Number';
        engg.Date_and_Time_of_Inspection__c = System.today();	
        insert engg;
    }
    
	@isTest
    public static void testGetEmailBody() {
        EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'name';
        validEmailTemplate.DeveloperName = 'unique_name_Testing';
        validEmailTemplate.TemplateType = 'text';
        validEmailTemplate.Subject = 'Test Subject';
        validEmailTemplate.body = 'Hello,  There is an issue with this task.Related To: Date and Time of Inspection: {{{Case.Date_and_Time_of_Inspection__c}}}';
        validEmailTemplate.FolderId = UserInfo.getUserId();
        insert validEmailTemplate;
        
        List<Engineering__c> enggs = [Select id from Engineering__c];
        
        EmailController.getEmailBody(validEmailTemplate.Id,enggs[0].Id);
    }

		@isTest
    public static void testGetEmailBodyWithHtmlvalue() {
        EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'name';
        validEmailTemplate.DeveloperName = 'unique_name_Testing';
        validEmailTemplate.TemplateType = 'text';
        validEmailTemplate.Subject = 'Test Subject';
        validEmailTemplate.HtmlValue = '<table border="0" cellpadding="5" width="600" cellspacing="5" height="400" ><tr valign="top" height="50" ><td tEditID="c1r1" style=" background-color:#FFFFFF; bEditID:r3st1; color:#000000; bLabel:main; font-size:12pt; font-family:arial;" aEditID="c1r1" locked="0" ><![CDATA[Hello,<span style="white-space:pre">	</span>]]></td></tr><tr valign="top" height="300" ><td tEditID="c1r2" style=" background-color:#FFFFFF; bEditID:r3st1; color:#000000; bLabel:main; font-size:12pt; font-family:arial;" aEditID="c1r2" locked="0" ><![CDATA[There is an issue with this task.<div>Related To:&nbsp;{!Task.What}</div><div>Task ID:&nbsp;{!Task.Id}</div>]]></td></tr><tr valign="top" height="50" ><td tEditID="c1r3" style=" background-color:#FFFFFF; bEditID:r3st1; color:#000000; bLabel:main; font-size:12pt; font-family:arial;" aEditID="c1r3" locked="0" ><![CDATA[]]></td></tr></table>';
        validEmailTemplate.FolderId = UserInfo.getUserId();
        insert validEmailTemplate;
        
        List<Engineering__c> enggs = [Select id from Engineering__c];
        
        EmailController.getEmailTemplate();
        EmailController.getEmailBody(validEmailTemplate.Id,enggs[0].Id);        
    }    
}