global class Frontlinelistener  implements Messaging.InboundEmailHandler {
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
        
        String emailBody = email.plainTextBody; 
        String emailSubject = email.subject;
        String tempemailBody = email.plainTextBody;
        try {
            
            
            list<String> strList = emailBody.split('\n');
            
            emailBody = emailBody.replaceAll('\n', '');
            
            String ClaimNumber  = '';
            Date ClaimReportedDate;
            Date DateofLoss;
            String TypeofLoss  = '';
            String ServicesRequested  = '';
            String PleaseOutlineQuestions = '';
            String DescriptionofLossAreasImpacted  = '';
            String SupportingService   = '';
            String AdjusterFullName = '';
            String InsuranceCarrier  = '';
            String AdjusterEmail   = '';
            String AdjusterPhoneNumber = '';
            String RequestorDetail  = '';
            String IstherePreApprovedBudget   = '';
            String OutputDesired = '';
            Boolean Urgent  = false;
            String PolicyholderName   = '';
            String PointofContactName   = '';
            String PolicyholderPOCPhoneNumber = '';
            String PolicyholderPOCEmail  = '';
            String PolicyholderPOCSecondaryPhoneNumber   = '';
            String Address = '';
            String City = '';
            String  State = '';
            String Zip = '';
            String IfRepresentedByWhichParty  = '';
            String RepresentativesName   = '';
            String RepresentativeEmail = '';
            String RepresentativePhoneNumber  = '';
            
            
            if( emailBody.containsIgnoreCase('Claim Number -') )
            {
                ClaimNumber =  emailBody.substringbetween('Claim Number - ', 'Claim Reported Date');
            }
            if( emailBody.containsIgnoreCase('Claim Reported Date') )
            {
                
                String claimDate = emailBody.substringbetween('Claim Reported Date - ', 'Date of Loss'); 
                if( claimDate != null && claimDate!='' ) {
                    list<String> lst = claimDate.split(' ');
                    Integer month = Frontlinelistener.getMonth(lst[1]);
                    Integer day = Integer.valueOf( lst[2]);
                    Integer year = Integer.valueOf( lst[5]);
                    ClaimReportedDate = Date.newInstance(year, month, day);
                }
            }
            if( emailBody.containsIgnoreCase('Date of Loss') )
            {
                
                String lossDate = emailBody.substringbetween('Date of Loss - ', 'Type of Loss');   
                if( lossDate != null && lossDate!='' ) {
                    list<String> lst = lossDate.split(' ');
                    Integer month = Frontlinelistener.getMonth(lst[1]);
                    Integer day = Integer.valueOf( lst[2]);
                    Integer year = Integer.valueOf( lst[5]);
                    DateofLoss = Date.newInstance(year, month, day); 
                }  
                
            }
            if( emailBody.containsIgnoreCase('Type of Loss') )
            {
                TypeofLoss = emailBody.substringbetween('Type of Loss - ', 'Services Requested');
            }
            if( emailBody.containsIgnoreCase('Services Requested') )
            {
                ServicesRequested =  emailBody.substringbetween('Services Requested - ', 'Please outline questions you would like answered during the inspection -');
            }
            if( emailBody.containsIgnoreCase('Please outline questions you would like answered during the inspection -') )
            {
                PleaseOutlineQuestions =  emailBody.substringbetween('Please outline questions you would like answered during the inspection - ', 'Description of Loss/Areas Impacted');
            }
            if( emailBody.containsIgnoreCase('Description of Loss/Areas Impacted') )
            {
                DescriptionofLossAreasImpacted = emailBody.substringbetween('Description of Loss/Areas Impacted - ', 'Supporting Service -');
            }
            if( emailBody.containsIgnoreCase('Supporting Service') )
            {
                SupportingService = emailBody.substringbetween('Supporting Service - ', 'Adjuster Full Name -');
            }
            if( emailBody.containsIgnoreCase('Adjuster Full Name') )
            { 
                AdjusterFullName = emailBody.substringbetween('Adjuster Full Name - ', 'Insurance Carrier');
            }
            if( emailBody.containsIgnoreCase('Insurance Carrier') )
            {
                InsuranceCarrier = emailBody.substringbetween('Insurance Carrier - ', 'Adjuster Email');
            }
            if( emailBody.containsIgnoreCase('Adjuster Email') )
            {
                AdjusterEmail = emailBody.substringbetween('Adjuster Email - ', 'Adjuster Phone Number ');
                if( AdjusterEmail != null && AdjusterEmail !='' && AdjusterEmail.contains('<') ) {
                    AdjusterEmail = AdjusterEmail.substringBefore('<');
                }
            }
            if( emailBody.containsIgnoreCase('Adjuster Phone Number') )
            {
                AdjusterPhoneNumber = emailBody.substringbetween('Adjuster Phone Number - ', 'Requestor Detail');
            }
            if( emailBody.containsIgnoreCase('Requestor Detail') )
            {
                RequestorDetail = emailBody.substringbetween('Requestor Detail - ', 'Is there Pre-Approved Budget');
            }
            if( emailBody.containsIgnoreCase('Is there Pre-Approved Budget') )
            {
                IstherePreApprovedBudget = emailBody.substringbetween('Is there Pre-Approved Budget? - ', 'Output Desired ');
            }
            if( emailBody.containsIgnoreCase('Output Desired') )
            {
                OutputDesired = emailBody.substringbetween('Output Desired - ', 'Urgent? ');
            }
            if( emailBody.containsIgnoreCase('Urgent') )
            {
                String UrgentStr = emailBody.substringbetween('Urgent? - ', 'Policyholder Name');
                if( UrgentStr != null && UrgentStr.equalsIgnoreCase('Yes') )
                {
                    Urgent = true;
                }  
            }
            if( emailBody.containsIgnoreCase('Policyholder Name') )
            {
                PolicyholderName = emailBody.substringbetween('Policyholder Name - ', 'Point of Contact\'s Name '); 
            }
            if( emailBody.containsIgnoreCase('Point of Contact\'s Name') )
            {
                PointofContactName = emailBody.substringbetween('Point of Contact\'s Name - ', 'Policyholder/POC Phone Number');
            }
            if( emailBody.containsIgnoreCase('Policyholder/POC Phone Number') )
            {
                PolicyholderPOCPhoneNumber = emailBody.substringbetween('Policyholder/POC Phone Number - ', 'Policyholder/POC EMail');
            }
            if( emailBody.containsIgnoreCase('Policyholder/POC EMail') )
            {
                PolicyholderPOCEmail = emailBody.substringbetween('Policyholder/POC EMail - ', 'Policyholder/POC Secondary Phone Number'); 
                if( PolicyholderPOCEmail != null && PolicyholderPOCEmail !='' && PolicyholderPOCEmail.contains('<') ) {
                    PolicyholderPOCEmail = PolicyholderPOCEmail.substringBefore('<');
                }
            }
            if( emailBody.containsIgnoreCase('Policyholder/POC Secondary Phone Number') )
            {
                PolicyholderPOCSecondaryPhoneNumber = emailBody.substringbetween('Policyholder/POC Secondary Phone Number - ', 'Address ');
            }
            if( emailBody.containsIgnoreCase('Address') )
            {
                Address = emailBody.substringbetween('Address - ', 'City ');
            }
            if( emailBody.containsIgnoreCase('City') )
            {
                City = emailBody.substringbetween('City - ', 'State '); 
            }
            if( emailBody.containsIgnoreCase('State') )
            {
                State = emailBody.substringbetween('State - ', 'Zip '); 
            }
            if( emailBody.containsIgnoreCase('Zip') )
            {
                Zip = emailBody.substringbetween('Zip - ', 'If Represented, By Which Party'); 
                if( Zip != null && Zip.length() > 10 )
                {
                    Zip = Zip.substring(0,9);
                }
            }
            if( emailBody.containsIgnoreCase('If Represented, By Which Party') )
            {
                IfRepresentedByWhichParty = emailBody.substringbetween('If Represented, By Which Party - ', 'Representatives Name');
                if( IfRepresentedByWhichParty.containsIgnoreCase('Please verify with Desk Adjuster') )
                {
                    IfRepresentedByWhichParty = ''; 
                }
            }
            if( emailBody.containsIgnoreCase('Representatives Name') )
            {
                RepresentativesName = emailBody.substringbetween('Representatives Name - ', 'Representative Email');
                if( RepresentativesName != null &&   RepresentativesName.containsIgnoreCase('Please verify with Desk Adjuster') )
                {
                    RepresentativesName = ''; 
                }
            }
            if( emailBody.containsIgnoreCase('Representative Email') )
            {
                RepresentativeEmail = emailBody.substringbetween('Representative Email - ', 'Representative Phone Number');
                if(RepresentativeEmail != null &&  RepresentativeEmail.containsIgnoreCase('Please verify with Desk Adjuster') )
                {
                    RepresentativeEmail = null; 
                }
                else if( RepresentativeEmail != null && RepresentativeEmail !='' && RepresentativeEmail.contains('<') ) {
                    RepresentativeEmail = RepresentativeEmail.substringBefore('<');
                }
            }
            if( emailBody.containsIgnoreCase('Representative Phone Number') )
            {
                RepresentativePhoneNumber = emailBody.substringbetween('Representative Phone Number - ', ' ');
                if(RepresentativePhoneNumber != null && RepresentativePhoneNumber.containsIgnoreCase('Please verify with Desk Adjuster') )
                {
                    RepresentativePhoneNumber = null; 
                }
            }
            
            
            
            Account acc = [SELECT Id, Name FROM Account where name='Frontline Insurance'];
            
            Case cs = new Case();
            cs.RecordTypeId = engRecordTypeId;
            cs.AccountId = acc.Id;
            cs.Claim_Number__c = ClaimNumber;
            cs.Claim_Reported_Date__c = ClaimReportedDate;
            cs.Date_of_Loss__c = DateofLoss;
            cs.Type_of_Loss__c = TypeofLoss;
            cs.Service_Requested__c = ServicesRequested;
            cs.Please_outline_questions_you_would_like__c = PleaseOutlineQuestions;
            cs.Description_of_Loss_Area_s_Impacted__c = DescriptionofLossAreasImpacted;
            cs.Supporting_Services__c = SupportingService;
            cs.Adjuster_Name__c = AdjusterFullName;
            cs.Insurance_Carrier__c = InsuranceCarrier;
            if(validateEmail(AdjusterEmail)){
                cs.Adjuster_Email__c = AdjusterEmail;
            }
            cs.Adjuster_Phone__c = AdjusterPhoneNumber;
            cs.Requestor_Detail__c = RequestorDetail;
            cs.Is_there_a_pre_approved_budget__c = IstherePreApprovedBudget;
            cs.Output_desired__c = OutputDesired;
            cs.Policyholder_Owner_Name__c = PolicyholderName;
            cs.Point_of_Contact_If_Different_From_Poli__c = PointofContactName;
            cs.Policyholder_Point_of_Contact_Phone_Numb__c = PolicyholderPOCPhoneNumber;
            if(validateEmail(PolicyholderPOCEmail)){
                cs.Policyholder_Point_of_Contact_Email__c = PolicyholderPOCEmail;
            }
            cs.Policyholder_Mobile_Phone__c = PolicyholderPOCSecondaryPhoneNumber;
            cs.Street_Address__c = Address;
            cs.City__c = City;
            cs.State__c = State;
            cs.Zip_code__c = Zip;
            cs.If_Represented_By_Which_Party__c = IfRepresentedByWhichParty;
            cs.Representative_Name__c = RepresentativesName;
            if(validateEmail(RepresentativeEmail)){
                cs.Representative_Email__c = RepresentativeEmail;
            }
            cs.Representative_Phone_Number__c = RepresentativePhoneNumber;
            cs.Emergency__c = Urgent;
            insert cs;
        } 
        catch(DmlException e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            emailBody = 'Line Number '+ e.getLineNumber() +  '\n' + '\n' + e.getMessage() + '\n' + '\n' +emailSubject+ '\n' + '\n' + tempemailBody; 
            sendExceptionEmail(emailBody);
        }
        
        
        return result;
    }
    
    
    public static Integer getMonth(String month) 
    {
        if( month.equalsIgnoreCase('Jan') ) {  return 1;
                                            }
        else if( month.equalsIgnoreCase('Feb') ) {  return 2;
                                                 }
        else if( month.equalsIgnoreCase('Mar') ) {  return 3;
                                                 }
        else if( month.equalsIgnoreCase('Apr') ) {  return 4;
                                                 }
        else if( month.equalsIgnoreCase('May') ) {  return 5;
                                                 }
        else if( month.equalsIgnoreCase('Jun') ) { return 6;
                                                 }
        else if( month.equalsIgnoreCase('Jul') ) { return 7;
                                                 }
        else if( month.equalsIgnoreCase('Aug') ) { return 8;
                                                 }
        else if( month.equalsIgnoreCase('Sep') ) {  return 9;
                                                 }
        else if( month.equalsIgnoreCase('Oct') )  { return 10;
                                                  }
        else if( month.equalsIgnoreCase('Nov') ) { return 11;
                                                 }
        else if( month.equalsIgnoreCase('Dec') )  { return 12;
                                                  }
        return null;
    }
    
    
    public static void sendExceptionEmail(String emailbody){
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        String FrontlineExceptionReceiver = label.FrontlineExceptionReceiver;
        
        if( FrontlineExceptionReceiver != null ) {
            list<String> toAddresses  = new list<String>();
            
            if( FrontlineExceptionReceiver.contains(',') ) {
                toAddresses = FrontlineExceptionReceiver.split(',');
            }
            else {
                toAddresses.add(FrontlineExceptionReceiver);
            }
            
            mail.setToAddresses(toAddresses);            
            mail.setSubject('Frontline Email listener Exception');            
            mail.setPlainTextBody(emailbody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
        
    }
    
    //validate email
    public static Boolean validateEmail(String email) {
        if(email != null && email != ''){
            Boolean res = true;
            String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$'; // source: http://www.regular-expressions.info/email.html
            Pattern MyPattern = Pattern.compile(emailRegex);
            Matcher MyMatcher = MyPattern.matcher(email);
        
            if (!MyMatcher.matches()) 
                res = false;
            return res; 
        }
        return false;
    }
    
}