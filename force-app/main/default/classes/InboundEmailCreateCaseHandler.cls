global class InboundEmailCreateCaseHandler implements Messaging.InboundEmailHandler {
	  global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
		  Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
          
    // Add the email plain text into the local variable 
    String emailBody = email.plainTextBody; 
    String emailSubject = email.subject;          
    //Removing all break points
    emailBody = emailBody.replaceAll('\n','');     
    //Parse the email to String variables 
     
    String claimNumber = emailBody.substringBetween('Claim Number: ', 'Requestor Name:');
    String requestorName = emailBody.substringBetween('Requestor Name: ', 'Manager Name:');      
    String managerName = emailBody.substringBetween('Manager Name: ', 'Manager Authorization:');
    String managerAuthorized = emailBody.substringBetween('Manager Authorization: ', 'Vendor');
    
    String vendorType = '';
    String vendorServicesRequested = '';      
    if(emailBody.contains('Vendor Services Requested')){
        vendorType = emailBody.substringBetween('Vendor Type: ', 'Vendor Services Requested:');
        vendorServicesRequested = emailBody.substringBetween('Vendor Services Requested: ', 'Questions Needed Answered:');
    }else{
        vendorType = emailBody.substringBetween('Vendor Type: ', 'Services Requested:');
        vendorServicesRequested = emailBody.substringBetween('Services Requested: ', 'Questions Needed Answered:');
    }      

    String questionsToAnswer = email.plainTextBody.substringBetween('Questions Needed Answered:', 'Output Desired:');
    String outputDesired = emailBody.substringBetween('Output Desired: ', 'Expedited');
    String isExpedited = emailBody.substringBetween('Needed: ', 'Pre-Approved Budget:');
    String preApprovedBudget = emailBody.substringBetween('Pre-Approved Budget: ', 'Request Rationale:'); 
    String requestRationale = emailBody.substringBetween('Request Rationale:', 'Representative Information (PA/Roofer/Etc):');
    String representativeInformation = emailBody.substringBetween('Representative Information (PA/Roofer/Etc): ', 'Claimant Name:');      
    String claimantName = emailBody.substringBetween('Claimant Name: ', 'Loss Date:');
    String lossDate = emailBody.substringBetween('Loss Date: ', 'Claim Reported Date:');
    String claimReportedDate = emailBody.substringBetween('Claim Reported Date: ','Cause of Loss:');
    
    String causeOfLoss = '';      
    String claimantPhoneNumber = '';      
    if(emailBody.contains('Claimant Contact Number')){
    	causeOfLoss = emailBody.substringBetween('Cause of Loss: ','Claimant Contact Number:');      
    	claimantPhoneNumber = emailBody.substringBetween('Claimant Contact Number: ', 'Claimant');
    }else{
    	causeOfLoss = emailBody.substringBetween('Cause of Loss: ','Claimant Number:');      
    	claimantPhoneNumber = emailBody.substringBetween('Claimant Number: ', 'Claimant');
    }
    
    String claimantEmail = '';      
    if(emailBody.contains('Claimant Contact Email')){
    	claimantEmail = emailBody.substringBetween('Claimant Contact Email: ', 'Risk City' );
    }else{
    	claimantEmail = emailBody.substringBetween('Claimant Email: ', 'Risk City' );
    }
          
    String riskCity = '';
    if(emailBody.contains('Risk Street Address')){
    	riskCity = emailBody.substringBetween('Risk City: ','Risk');             
    }else{
        riskCity = emailBody.substringBetween('Risk City: ', 'Street');
    }
          
    String riskStreetAddress = emailBody.substringBetween('Address: ', 'Risk Zip:');  
    String riskZip = emailBody.substringBetween('Risk Zip: ', 'County:' );          
    String county = emailBody.substringBetween('County: ', 'Trenching Related:');
    String trenchingRelated = emailBody.substringBetween('Trenching Related: ', 'Additional Comments:');
    String additionalComments = emailBody.substringBetween('Additional Comments: ', 'Risk in Territory?:');      
    String riskInTerritory = emailBody.substringBetween('Risk in Territory?: ', 'Separate Out PA/Attorney/AOB:');
    String separateOut = emailBody.substringBetween('Separate Out PA/Attorney/AOB: ', 'Age of Home:');
    String ageOfHome = emailBody.substringBetween('Age of Home: ', 'Roof Age:');
    String roofAge = emailBody.substringBetween('Roof Age: ', 'Roof Type:');
    String roofType = emailBody.substringBetween('Roof Type: ', 'Plumbing Last Updated:');
    String plumbingLastUpdated = emailBody.substringBetween('Plumbing Last Updated: ', 'Reported after 90 Days:');
    String isReportedAfter90Days = emailBody.substringBetween('Reported after 90 Days: ', 'Applicable Endorsements:');
    String applicableEndorsements = emailBody.substringAfter('Applicable Endorsements:');      
                     
    //Check for alternative form and change the order, manager authorized after Representative Information
    String altFormCheck = emailBody.substringBefore('Cause of Loss:');     
    if(altFormCheck.contains('Manager Authorization')){
       representativeInformation = emailBody.substringBetween('Representative Information (PA/Roofer/Etc): ', 'Manager Authorization:');
       //managerAuthorized = emailBody.substringBetween('Manager Authorization: ', 'Cause of Loss:');
	   claimReportedDate = emailBody.substringBetween('Claim Reported Date: ', 'Additional Comments:');	        
    }      
          
    //Additonal checks for the alternative form
    claimantPhoneNumber = String.isBlank(claimantPhoneNumber) ? emailBody.substringBetween('Claimant Contact Number: ', 'Claimant Email:') : claimantPhoneNumber;       
    claimantEmail = String.isBlank(claimantEmail) ? emailBody.substringBetween('Claimant Email: ', 'Vendor Type:') : claimantEmail;            
    claimantEmail = parseOutMailToString(claimantEmail);
	questionsToAnswer = parseOutMailToString(questionsToAnswer);
    requestRationale = parseOutMailToString(requestRationale);
    additionalComments = parseOutMailToString(additionalComments);
    representativeInformation = parseOutMailToString(representativeInformation);      
                 
	String adjusterName = requestorName.contains('i:0#') ? requestorName.substring(12) : requestorName;
    if(!String.isBlank(claimantEmail) || claimantEmail != null) {
        if(!validateEmail(claimantEmail)){
        	claimantEmail = '';
        }
	}    
    
	if(additionalComments != null && !String.isBlank(additionalComments)){
        questionsToAnswer = questionsToAnswer + additionalComments;
    }
    
    DateTime emailDateTime = null;
    if(email.headers != null){
     	for (Messaging.InboundEmail.Header header : email.headers) {
      		if (header.name == 'Date') {
      			System.debug('Email Headers : ' + header.value);
        		emailDateTime = convertDateHeader(header.value);
                System.debug(emailDateTime);
     		}
    	}       
    }      
      
    System.debug('Email: ' + claimantEmail);      
          
    //Check if the case exists by claim number
    String claimNumberToSearch = '';
    if(claimNumber.contains('-000')){
    	claimNumberToSearch = claimNumber.substring(0, 3) + claimNumber.substringAfter('000');
    }else{
        claimNumberToSearch = claimNumber;
    }      
    claimNumberToSearch = claimNumberToSearch.replaceAll('\n','');
    Date dateOfLoss = setStringToDateFormat(lossDate);      

	Case existingCase;      
    try{
      //Only one case will exist since claim number is a unique field
      existingCase = [Select Id,
                      parentId,
                      Manager_Name__c,
                      Adjuster_Name__c,
                      Claim_Number__c, 
                      Policyholder_Owner_Name__c, 
                      Policyholder_Point_of_Contact_Email__c,
                      Policyholder_Point_of_Contact_Phone_Numb__c,
                      Date_of_Loss__c,
                      City__c,
                      Street_Address__c,
                      Zip_code__c,
                      Please_outline_questions_you_would_like__c, 
                      Output_desired__c,
                      Description_of_Loss_Area_s_Impacted__c,
                      Manager_Authorization__c,
                      Does_this_request_require_expedited_serv__c,
                      If_more_than_one_service_required_pleas__c,
                      Date_Received_From_Carrier__c
                      from Case where Claim_number__c = :claimNumberToSearch];      
    } catch(Exception e) {
    	System.debug('An exception occurred: ' + e.getMessage());
	}
   	          
    Case c;
    Boolean isExisting = False;      
    if(existingCase != null){
       //Set existing Case to Case object 
       c = existingCase;
       isExisting = True;
        
       Case_Field_History__c ch = new Case_Field_History__c(); 
       ch.Case__c = c.Id;        
       if (c.Manager_Name__c!=null && !c.Manager_Name__c.equals(managerName)) { ch.Manager_Name__c = c.Manager_Name__c; }
       if (c.Policyholder_Owner_Name__c!=null && !c.Policyholder_Owner_Name__c.equals(claimantName)) { ch.Policyholder_Owner_Name__c = c.Policyholder_Owner_Name__c; } 
       if (c.Policyholder_Point_of_Contact_Email__c!=null && !(c.Policyholder_Point_of_Contact_Email__c.trim()).equals(claimantEmail.trim())) { ch.Policyholder_Point_of_Contact_Email__c = c.Policyholder_Point_of_Contact_Email__c; }
       if (c.Policyholder_Point_of_Contact_Phone_Numb__c!=null && !(c.Policyholder_Point_of_Contact_Phone_Numb__c.trim()).equals(claimantPhoneNumber)) { ch.Policyholder_Point_of_Contact_Phone_Numb__c = c.Policyholder_Point_of_Contact_Phone_Numb__c; }
       if (c.Date_of_Loss__c !=null && dateOfLoss != null && c.Date_of_Loss__c != dateOfLoss) { ch.Date_of_Loss__c = c.Date_of_Loss__c; }
       if (c.City__c!=null && !c.City__c.equals(riskCity)) { ch.City__c = c.City__c; }
       if (c.Street_Address__c!=null && !c.Street_Address__c.equals(riskStreetAddress)) { ch.Street_Address__c = c.Street_Address__c; } 
       if (c.Zip_code__c != null && !c.Zip_code__c.equals(riskZip)) { ch.Zip_code__c = c.Zip_code__c; }
       if (c.Please_outline_questions_you_would_like__c!=null && !(c.Please_outline_questions_you_would_like__c.trim()).equals(questionsToAnswer.trim())) { ch.Please_outline_questions_you_would_like__c = c.Please_outline_questions_you_would_like__c; }
       if (c.Output_desired__c!=null && !c.Output_desired__c.equals(outputDesired)) { ch.Output_desired__c = c.Output_desired__c; }      
       if (c.Description_of_Loss_Area_s_Impacted__c!=null && !c.Description_of_Loss_Area_s_Impacted__c.equals(requestRationale)) { ch.Description_of_Loss_Area_s_Impacted__c = c.Description_of_Loss_Area_s_Impacted__c; }
       if (c.Manager_Authorization__c!=null && !c.Manager_Authorization__c.equals(managerAuthorized)) { ch.Manager_Authorization__c = c.Manager_Authorization__c; }
       if (c.Adjuster_Name__c != null && !c.Adjuster_Name__c.equals(adjusterName)) { ch.Adjuster_Name__c = c.Adjuster_Name__c;} 
       if (c.Does_this_request_require_expedited_serv__c!=null) {
          Boolean temp = isExpedited == 'Yes'? True:False;
           if(c.Does_this_request_require_expedited_serv__c != temp) {
               ch.Does_this_request_require_expedited_serv__c = temp;
           } 
       }
       System.debug(ch);
       insert ch;
    }else{
       System.debug('New Case'); 
       //Create new Case
       c = new case();
        //Metadata      
    	c.Status = 'New';
		c.Origin = 'Email';     
    	//Parsed Data      
		c.claim_number__c = claimNumberToSearch;
        c.Date_Received_From_Carrier__c = emailDateTime;
    }
    Account acc;   
    try{
        acc =  [select id, name from Account where name = 'American Integrity Insurance Co'];
    } catch(Exception e) {
    	System.debug('An exception occurred: ' + e.getMessage());
	}
    if (acc != null) { c.AccountId = acc.id; } 
          
    Schema.DescribeFieldResult F = Case.Output_desired__c.getDescribe();
    List<Schema.PicklistEntry> P = F.getPicklistValues();

    String outputDesiredFiltered = '';
    for (Schema.PicklistEntry i : P)
    {
        if (outputDesired != null && outputDesired.equals(i.getValue()))
        {
            outputDesiredFiltered = outputDesired;
        }
    }
          
    String requestRationaleFiltered = requestRationale 
        + '\n\n' + 'Separate Out PA/Attorney/AOB: ' + separateOut 
        + '\n\n' + 'Age of Home: ' + ageOfHome
        + '\n\n' + 'Roof Type: ' + roofType
        + '\n\n' + 'Plumbing Last Updated: ' + plumbingLastUpdated
        + '\n\n' + 'Reported After 90 Days: ' + isReportedAfter90Days;
    requestRationaleFiltered = requestRationaleFiltered.replaceAll('null','');         
                    
	//All Fields will be updated
    c.Subject = parseOutMailToString(emailSubject);
    c.Adjuster_Name__c = adjusterName;
    c.Policyholder_Owner_Name__c = claimantName;
    c.Policyholder_Point_of_Contact_Email__c = claimantEmail;
    c.Policyholder_Point_of_Contact_Phone_Numb__c = claimantPhoneNumber;
    c.Manager_Name__c = managerName;
    c.Date_of_Loss__c = setStringToDateFormat(lossDate);
    c.Street_Address__c = riskStreetAddress;
    c.City__c = riskCity;
    c.Zip_code__c = riskZip;
    c.Please_outline_questions_you_would_like__c = questionsToAnswer;      
    c.Output_desired__c = outputDesiredFiltered;      
    c.Does_this_request_require_expedited_serv__c = isExpedited == 'Yes'? True:False;      
    c.Is_there_a_pre_approved_budget_for_this__c = preApprovedBudget == null ? null : getDecimalValue(preApprovedBudget);
    c.Description_of_Loss_Area_s_Impacted__c = requestRationaleFiltered;
    c.Endorsement__c = applicableEndorsements;      
    c.Manager_Authorization__c = managerAuthorized;
    c.If_more_than_one_service_required_pleas__c = vendorServicesRequested;      
      
    if (isExisting )
    {
        System.debug('Case Updated Successfully with Id: ' + c.Id);  
        update c;
    }else{
        System.debug('Case Created Successfully with Id: ' + c.Id);  
        insert c;
    }
          
    System.debug(c.Id + ' ' + c.ParentId);
	CaseComment cc = new CaseComment();
    cc.ParentId = c.Id;
    if(email.plainTextBody.length() >= 4000){ //Comment section can not be greater than 4000 (Salesforce limit)
	  cc.CommentBody = email.plainTextBody.substring(0,3999);        
    }else{
      cc.CommentBody = email.plainTextBody; 
    }
    cc.IsPublished = True;
    insert cc;     
          
          
    return result;
   }
    
  private Date setStringToDateFormat(String myDate) {
   if(myDate == null || String.isBlank(myDate)) { return null;}    
   if(myDate != null && !String.isBlank(myDate)){myDate.replaceAll('\n','');}  
   String[] myDateOnly = myDate.split(' ');
   String[] strDate = myDateOnly[0].split('/');
   Integer myIntDate = integer.valueOf(strDate[1]);
   Integer myIntMonth = integer.valueOf(strDate[0]);
   Integer myIntYear = integer.valueOf(strDate[2].replaceAll('\n',''));
   System.debug(myIntYear);
   Date d = Date.newInstance(myIntYear, myIntMonth, myIntDate);
   return d;
  }
    
  public Decimal getDecimalValue(String str){
    Decimal ans = null;
    try{
        ans = Decimal.valueOf(str);
    }catch(TypeException ex){
        //Swallow exception, or perhaps log it.
    }
    return ans;
  }
    
    public String parseOutMailToString(String str){
        if (str != null && !String.isBlank(str)){
            if(str.contains('<mailto:') || str.contains('<http')){
                String parsed = str.substringBefore('<');
                str = parsed;
            }
            if(str.contains('&lt;')){
              String gmailParse = str.substringBefore(' &lt;');
              str = gmailParse;  
            }
        }
        return str; 
   }
    
    public DateTime convertDateHeader(String dateStr){
        Map<String, Integer> shortMonthNames = new Map<String, Integer>();
        for(Integer i=1; i <=12; i++){
            shortMonthNames.put(DateTime.newInstanceGmt(1970, i+1, 1).format('MMM'), i);
        }
        if (dateStr == null && String.isBlank(dateStr)){return null;} 
        List<String> splitParts = dateStr.split(', | ');
        List<String> timeParts = splitParts[4].split(':');
        DateTime after = DateTime.newInstanceGmt(
            Integer.valueOf(splitParts[3]),
            shortMonthNames.get(splitParts[2]),
            Integer.valueOf(splitParts[1]),
            Integer.valueOf(timeParts[0]),
            Integer.valueOf(timeParts[1]),
            Integer.valueOf(timeParts[2])
            );
        return after;
    }
    
    public Boolean validateEmail(String email) {
		Boolean res = true;
		
		String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
		Pattern MyPattern = Pattern.compile(emailRegex);
		Matcher MyMatcher = MyPattern.matcher(email);

		if (!MyMatcher.matches()) 
	    	res = false;
		return res;	
	}
}