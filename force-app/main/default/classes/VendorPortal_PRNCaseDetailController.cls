public without sharing class VendorPortal_PRNCaseDetailController {


    @AuraEnabled
    public static Boolean checkUserActivity(String encryptedContactId) {
        String contactId = MyEncodingUtil.decodeString(encryptedContactId);
        Contact ct = [SELECT Id, IsPortalActiveSession__c FROM Contact WHERE Id = :contactId LIMIT 1];
        return ct.IsPortalActiveSession__c;
    }
    @AuraEnabled
    public static String updateUserSessionStatus(String encryptedContactId, Boolean sessionStatus) {
        try{
            String contactId = MyEncodingUtil.decodeString(encryptedContactId);
            Contact ct = new Contact();
            ct.Id = contactId;
            ct.IsPortalActiveSession__c = sessionStatus;
            update ct;
            return 'Success';
        } catch (Exception e) {
            return e.getMessage();
        }
    }
    
    @AuraEnabled
    public static String decodeCaseId(String encodedId){
        if(encodedId == null || encodedId == ''){
            return null;
        }
        return MyEncodingUtil.decodeString(encodedId);
    }
    
    public static Boolean checkforServiceProvider(String providerName,String ServiceProviderName)
    {
        Boolean flag = false;
        if(ServiceProviderName != null && providerName != null)
        {
            list<String> names = ServiceProviderName.split(' ');
            list<String> names1 = providerName.split(' ');
            if(names1.size()== 1)
            {
                if(providerName.equalsIgnoreCase(ServiceProviderName))
                {
                    flag = true;
                }
            }
            else if(names.size()== 1)
            {
                if(ServiceProviderName.equalsIgnoreCase(names1[0]) || ServiceProviderName.equalsIgnoreCase(names1[1]) )
                {
                    flag = true;
                }
            }
            else
            {
                String serviceName = names[0]+' '+names[1] ;
                
                if( serviceName.equalsIgnoreCase( names1[0]+' '+names1[1]) )
                {
                    flag = true;
                }
            }
        }
        return flag;
    }
    
    @AuraEnabled
    public static String getCases(String claimNumber,String lastName,String ServiceProviderName)
    {
        String response = '';
        claimNumber = claimNumber.trim();
        lastName = lastName.trim();
        ServiceProviderName = ServiceProviderName.trim();
        list<Case>  casehavingServiceProvider = new list<Case>();
        list<Case>  casehavinglastName = new list<Case>();
        list<Case> cases = [SELECT Id, CaseNumber, Origin, Claim__c, Service_Provider__r.Name, Date_and_Time_Vendor_Accepted__c, Symbility_Claim_Job_type__c, 
                            Claim_Job_type__c,Policyholder_Owner_Name__c,Job_Not_Sold_Date__c,Job_Not_Sold_Reason__c
                            FROM Case WHERE Claim__c =:claimNumber ];
        if( cases.size() == 0 )
        {
            response = 'Claim Number not found'; 
            return response;
        }
        for(Case cs:cases)
        {
            
            String providerName = cs.Service_Provider__r.Name;
            boolean flag = checkforServiceProvider(providerName,ServiceProviderName);
            if(flag)
            {
                casehavingServiceProvider.add(cs);   
            }
            
            
        }
        if( casehavingServiceProvider.size() == 0 )
        {
            response = 'Service Provider not found';
            return response;
        }
        for(Case cs:casehavingServiceProvider)
        {
            String CaselastName = cs.Policyholder_Owner_Name__c;
            if(CaselastName!=null)
            {
                list<String> lastNames = CaselastName.split(' ');
                System.debug('lastNames'+lastNames);
                if(lastNames[lastNames.size()-1] == lastName )
                {
                    casehavinglastName.add(cs);
                }
                
            }
        }
        if( casehavinglastName.size()>0 )
        {
            response = JSON.serialize( casehavinglastName );
        }
        else
        {
            response = 'Last Name not found';
        }
        
        
        return response;
    }
    
    @AuraEnabled
    public static Boolean checkCaseId(String recordId)
    {
        Boolean isValid = false;
        list<Case> cases = [SELECT id FROM Case WHERE id=:recordId];
        if(cases.size()>0)
        {
            return true;
        }
        else
        {
            return false;
        }
    }
    
    @AuraEnabled
    public static void refreshNotes(String recordId, String note, String header, String creator, String priority)
    {     
        if(note !=null && note != '')
        {
            note = note.escapeHtml4();
            note = note.replaceAll('&ndash;', '–');
            note = note.replaceAll('&rsquo;', '’');
            ContentVersion objCntNote = new ContentVersion();
            objCntNote.Title = header;
            objCntNote.PathOnClient = objCntNote.Title + '.snote';
            objCntNote.VersionData = Blob.valueOf(note);
            objCntNote.Priority__c = priority;
            objCntNote.Note_Creator__c = creator;
            objCntNote.FirstPublishLocationId = recordId; 
            objCntNote.IsSecured__c = false;
            insert objCntNote;
            Case cs = new Case();
            cs.Id = recordId;
            cs.Last_Note_By_Vendor__c = note;
            update cs;
        }
        
    }
    
    @AuraEnabled
    public static String cancelCaseAssignment(String recordId, String reason)
    {
        Case caseRecord = [SELECT Id, Claim__c, PRN_Claim_Status__c FROM Case WHERE Id = :recordId];
        if(caseRecord.PRN_Claim_Status__c == 'Estimate in QA' || caseRecord.PRN_Claim_Status__c == 'Pending Client Approval'){
            return 'Case Cannot be Cancelled';
        }
        String selects = '';
        String objectName = 'Case';
        
        
        // Get a map of field name and field token
        Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
        Set<string> selectFields = new Set<string>();
        selectFields.add('Service_Provider__r.Name');
        //selectFields.add('MFN__c');
        
        if (fMap != null){
            for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                if (fd.isCreateable()){ // field is creatable
                    selectFields.add(fd.getName());
                }
            }
        }
        selectFields.remove('Managed_Repair_Network__c');
        if(!selectFields.contains('MFN__c')){
            selectFields.add('MFN__c');
        }
        if(!selectFields.contains('Claim__c')){
            selectFields.add('Claim__c');
        }
        
        if (!selectFields.isEmpty()){
            for (string s:selectFields){
                selects += s + ',';
            }
            if (selects.endsWith(',')){selects = selects.substring(0,selects.lastIndexOf(','));}
            
        }
        String query = 'SELECT ' + selects + ',Managed_Repair_Network__c FROM ' + objectName + ' WHERE id = \''+recordId+'\'';   
        
        if(query.containsIgnoreCase('Managed_Repair_Network__c') )
        {
            System.debug('query111'+query);
        }
        list<Case> cases = Database.query(query);
        Case cs = cases[0];
        Id oldId = cs.Id;
        Id oldMrnId = cs.Managed_Repair_Network__c;
        String mfn = cs.MFN__c;
        Case newCase = cs;
        cs.PRN_Claim_Status__c = 'Job Not Sold';
        cs.R__c = true;
        cs.Date_and_Time_Cancelled__c = DateTime.now();        
        cs.Vendor_Access_Encrypted_Id__c = null;
        cs.Cancelled_Reason_Note__c = reason; 
        if(  cs.MFN__c != null &&  cs.MFN__c != '' )
        {
            cs.MFN__c = mfn + '-' +cs.Service_Provider__r.Name; 
        }
        
        if(cs.Service_Provider__c == null)
        {
            cs.MFN__c = null;
        }
        System.debug('MFN__c'+ cs.MFN__c);
        System.debug('mfn'+ mfn);
        update cs;
        newCase.Id = null;
        newCase.status = 'New';
        newCase.Service_Provider__c = null;
        newCase.Previous_Service_Provider_That_Cancelled__c = cs.Service_Provider__r.Name;
        newCase.Previous_Reassigned_Case__c = oldId;
        newCase.Previous_Reassigned_MRN__c = oldMrnId;
        newCase.prn_claim_status__c = 'New';
        newCase.Managed_Repair_Network__c = null;
        newCase.Date_and_Time_Vendor_Accepted__c = null;
        newCase.Initial_Contact_Date__c = null;
        newCase.Date_and_Time_Inspection_Changed_Reason__c = null;
        newCase.Date_and_Time_Cancelled__c = null;
        newCase.Job_Started_Date__c = null;
        newCase.Job_Sold_Date__c = null;
        newCase.Job_Completed_Date__c = null;
        newCase.Scheduled_Inspection_Date__c = null;
        newCase.Date_and_Time_of_Inspection__c =null;
        if(  cs.MFN__c != null &&  cs.MFN__c != '' )
        {
            newCase.MFN__c = mfn;
        }
        newCase.Job_Not_Sold_Date__c = null;
        newCase.Job_Not_Sold_Reason__c = null;
        newCase.Date_and_Time_Rejected__c = null;
        newCase.Case_Accepted_By_Contactor__c = false;
        newCase.Assignment_Entered_Queue__c = null;
        newCase.JobStartedUserDate__c = null;
        newCase.Estimate_Uploaded__c = null;
        newCase.JobStartedUserDate__c = null;
        newCase.QA_Approval_Date__c = null;
        newCase.Rejected_Reason_Note__c = null;
        newCase.JobCompletedUserDate__c = null;
        newCase.Date_Inspected__c = null;
        newCase.InspectionPerformedUserDate__c = null;
        newCase.QA_Review_Completion__c = null;
        newCase.Reassignment__c = null;
        newCase.MitigationWorkStartedDate__c = null;
        newCase.InspectionScheduledUserDate__c = null;
        newCase.MitigationWorkStartedUserDate__c = null;
        newCase.MitigationWorkCompletedDate__c = null;
        newCase.JobScheduledUserDate__c = null;
        newCase.MitigationWorkCompletedUserDate__c = null;
        newCase.JobScheduledJobStartDate__c = null;
        newCase.AssignmentCompletedDate__c = null;
        newCase.JobScheduledJobCompleteDate__c = null;
        newCase.Date_Assignment_Email_Sent_to_Vendor__c = null;
        newCase.AssignmentReopenedDate__c = null;
        newCase.Last_Note_By_Vendor__c = null;
        newCase.MRN_Cancelled_And_Not_Reassigned_Time_Tr__c = DateTime.now().addHours(4);
        newCase.Case_Origins__c	 = 'Rejected Case';
        newCase.Contractor__c = null;
        newCase.Claim__c = cs.Claim__c+' - ClonedCase';
        insert newCase;
        
        System.debug('id='+newCase.id);
        return 'Case Cancelled Successfully';
    }
    
    @AuraEnabled
    public static void acceptCase(String recordId)
    {
        try{
            Case cs = new Case();
            cs.Id = recordId;
            cs.Date_and_Time_Vendor_Accepted__c = DateTime.now();
            cs.Case_Accepted_By_Contactor__c = true;
            cs.PRN_Claim_Status__c = 'Contractor Accepted';
            update cs;
        }
        catch(Exception e){
            System.debug('error while accepting case'+e);
        }
    }
    
    @AuraEnabled
    public static void setEscalation(String recordId, String reason, String createdBy)
    {
        Case cs = new Case(); 
        cs.Id = recordId;
        cs.Last_Escalation_Note__c = reason;
        cs.Authority_Status__c = 'Authority Requested';
        cs.Date_Authority_Requested__c = DateTime.now();
        cs.Authority__c = true;
        update cs;
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Authority Requested';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf(reason);
        objCntNote.Priority__c = 'High';
        objCntNote.Note_Creator__c = createdBy;
        objCntNote.FirstPublishLocationId = cs.Id; 
        objCntNote.IsSecured__c = false;
        insert objCntNote;
    }
    
    @AuraEnabled
    public static void rejectTheCase(String recordId, String reason)
    {
        String selects = '';
        String objectName = 'Case';
        
        
        // Get a map of field name and field token
        Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
        Set<string> selectFields = new Set<string>();
        selectFields.add('Service_Provider__r.Name');
        //selectFields.add('MFN__c'); 
        
        if (fMap != null){
            for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                if (fd.isCreateable()){ // field is creatable
                    selectFields.add(fd.getName());
                }
            }
        }
        selectFields.remove('Managed_Repair_Network__c');
        if(!selectFields.contains('MFN__c')){
            selectFields.add('MFN__c');
        }
        if(!selectFields.contains('Claim__c')){
            selectFields.add('Claim__c');
        }
        if (!selectFields.isEmpty()){
            for (string s:selectFields){
                selects += s + ',';
            }
            if (selects.endsWith(',')){selects = selects.substring(0,selects.lastIndexOf(','));}
            
        }
        String query = 'SELECT ' + selects + ',Managed_Repair_Network__c FROM ' + objectName + ' WHERE id = \''+recordId+'\'';   
        list<Case> cases = Database.query(query);
        Case cs = cases[0];
        Case newCase = cs;
        String mfn = cs.MFN__c;
        Id oldId = cs.Id;
        Id oldMrnId = cs.Managed_Repair_Network__c;
        cs.PRN_Claim_Status__c = 'Closed';
        cs.R__c = true;
        cs.Date_and_Time_Rejected__c = DateTime.now();        
        cs.Vendor_Access_Encrypted_Id__c = null;
        cs.Rejected_Reason_Note__c = reason; 
        if(  cs.MFN__c != null &&  cs.MFN__c != '' )
        {
            cs.MFN__c = mfn + '-' +cs.Service_Provider__r.Name; 
        }
        if(cs.Service_Provider__c == null)
        {
            cs.MFN__c = null;
        }
        update cs;
        newCase.Id = null;
        newCase.status = 'New';
        newCase.Service_Provider__c = null;
        newCase.Previous_Service_Provider_That_Cancelled__c = cs.Service_Provider__r.Name;
        newCase.Previous_Reassigned_Case__c = oldId;
        newCase.Previous_Reassigned_MRN__c = oldMrnId;
        newCase.prn_claim_status__c = 'New';
        newCase.Managed_Repair_Network__c = null;
        newCase.Date_and_Time_Vendor_Accepted__c = null;
        newCase.Initial_Contact_Date__c = null;
        newCase.Date_and_Time_Inspection_Changed_Reason__c = null;
        newCase.Date_and_Time_Cancelled__c = null;
        newCase.Job_Started_Date__c = null;
        newCase.Job_Sold_Date__c = null;
        newCase.Job_Completed_Date__c = null;
        newCase.Scheduled_Inspection_Date__c = null;
        newCase.Date_and_Time_of_Inspection__c =null;
        if(  cs.MFN__c != null &&  cs.MFN__c != '' )
        {
            newCase.MFN__c = mfn;
        }
        newCase.Job_Not_Sold_Date__c = null;
        newCase.Job_Not_Sold_Reason__c = null;
        newCase.Date_and_Time_Rejected__c = null;
        newCase.Case_Accepted_By_Contactor__c = false;
        newCase.Assignment_Entered_Queue__c = null;
        newCase.JobStartedUserDate__c = null;
        newCase.Estimate_Uploaded__c = null;
        newCase.JobStartedUserDate__c = null;
        newCase.QA_Approval_Date__c = null;
        newCase.Rejected_Reason_Note__c = null;
        newCase.JobCompletedUserDate__c = null;
        newCase.Date_Inspected__c = null;
        newCase.InspectionPerformedUserDate__c = null;
        newCase.QA_Review_Completion__c = null;
        newCase.Reassignment__c = null;
        newCase.MitigationWorkStartedDate__c = null;
        newCase.InspectionScheduledUserDate__c = null;
        newCase.MitigationWorkStartedUserDate__c = null;
        newCase.MitigationWorkCompletedDate__c = null;
        newCase.JobScheduledUserDate__c = null;
        newCase.MitigationWorkCompletedUserDate__c = null;
        newCase.JobScheduledJobStartDate__c = null;
        newCase.AssignmentCompletedDate__c = null;
        newCase.JobScheduledJobCompleteDate__c = null;
        newCase.Date_Assignment_Email_Sent_to_Vendor__c = null;
        newCase.AssignmentReopenedDate__c = null;
        newCase.Last_Note_By_Vendor__c = null;
        newCase.MRN_Cancelled_And_Not_Reassigned_Time_Tr__c = DateTime.now().addHours(4);
        newCase.Case_Origins__c	 = 'Rejected Case';
        newCase.Contractor__c = null;
        newCase.Claim__c = cs.Claim__c+' - ClonedCase';
        insert newCase;
        
        System.debug('id='+newCase.id);
    }
    
    /*@AuraEnabled
    public static Case updateCaseRecord(String recordId,String request)
    {
        System.debug('recordId'+recordId);
        Map<String,Object> mapOfObj = (Map<String,Object>)JSON.deserializeUntyped(request);
        list<Case> oldcases = [SELECT id,File_ready_for_PRN_QA_review__c FROM Case WHERE id=:recordId];
        Case cs = oldcases[0];
        cs.id = recordId;
        //cs.Edited_by_Guest_User__c = true;
        cs.Date_and_Time_Inspection_Changed_Reason__c = String.valueOf(mapOfObj.get('Date_and_Time_Inspection_Changed_Reason'));
        cs.Job_Not_Sold_Reason__c = String.valueOf(mapOfObj.get('Job_Not_Sold_Reason'));
        
        
        if(mapOfObj.get('JobNotSoldDate') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('JobNotSoldDate'));
            Date d1 = Date.valueOf(dt);
            DateTime currentTime = DateTime.now();
            cs.Job_Not_Sold_Date__c =  DateTime.newInstance(d1.year(), d1.month(), d1.day(), currentTime.hour(), currentTime.minute(), currentTime.second());
        	cs.PRN_Claim_Status__c = 'Job Not Sold';
        }
        if(mapOfObj.get('Job_Sold_Date') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Job_Sold_Date'));
            Date d1 = Date.valueOf(dt);
            DateTime currentTime = DateTime.now();
            cs.Job_Sold_Date__c =  DateTime.newInstance(d1.year(), d1.month(), d1.day(), currentTime.hour(), currentTime.minute(), currentTime.second());
            
        }
        if(mapOfObj.get('Date_and_Time_Vendor_Accepted') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Date_and_Time_Vendor_Accepted'));
            cs.Date_and_Time_Vendor_Accepted__c = DateTime.valueOf(dt.replace('T', ' '));
        }
        if(mapOfObj.get('Initial_Contact_Date') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Initial_Contact_Date'));
            cs.Initial_Contact_Date__c = DateTime.valueOf(dt.replace('T', ' '));
        }
        if(mapOfObj.get('Scheduled_Inspection_Date') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Scheduled_Inspection_Date'));
            cs.Scheduled_Inspection_Date__c = DateTime.valueOf(dt.replace('T', ' '));
        }
        if(mapOfObj.get('Date_and_Time_of_Inspection') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Date_and_Time_of_Inspection'));
            cs.Date_and_Time_of_Inspection__c = DateTime.valueOf(dt.replace('T', ' '));
        }
        if(mapOfObj.get('Date_and_Time_Cancelled') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Date_and_Time_Cancelled'));
            cs.Date_and_Time_Cancelled__c = DateTime.valueOf(dt.replace('T', ' '));
        }
        if(mapOfObj.get('Job_Started_Date') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Job_Started_Date'));
            Date d1 = Date.valueOf(dt);
            DateTime currentTime = DateTime.now();
            cs.Job_Started_Date__c =  DateTime.newInstance(d1.year(), d1.month(), d1.day(), currentTime.hour(), currentTime.minute(), currentTime.second());
        }
        if(mapOfObj.get('Job_Completed_Date') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Job_Completed_Date'));
            Date d1 = Date.valueOf(dt);
            DateTime currentTime = DateTime.now();
            cs.Job_Completed_Date__c =   DateTime.newInstance(d1.year(), d1.month(), d1.day(), currentTime.hour(), currentTime.minute(), currentTime.second());
        }
        if(mapOfObj.get('NameOfNoteContractor') != null)
        {
            cs.Name_of_Note_Creator__c  = String.valueOf(mapOfObj.get('NameOfNoteContractor'));
        }
        if(mapOfObj.get('ProjectManagerName') != null)
        {
            cs.Project_Manager__c  = String.valueOf(mapOfObj.get('ProjectManagerName'));
        }
        if(mapOfObj.get('ProjectManagerPhone') != null)
        {
            cs.Project_Manager_Phone__c  = String.valueOf(mapOfObj.get('ProjectManagerPhone'));
        }
        if(mapOfObj.get('ProjectManagerEmail') != null)
        {
            cs.Project_Manager_Email__c  = String.valueOf(mapOfObj.get('ProjectManagerEmail'));
        }
        if(mapOfObj.get('EstimateAmount') != null)
        {
            cs.Estimate_Amount__c  = String.valueOf(mapOfObj.get('EstimateAmount'));
        }
        if(mapOfObj.get('TripChargeandPhotosOnly') != null)
        {
            cs.Trip_Charge_and_Photos_Only__c  = Boolean.valueOf(mapOfObj.get('TripChargeandPhotosOnly'));
        }
        if(mapOfObj.get('Expected_Job_Completion_Date') != null)
        {
            String dt  = String.valueOf(mapOfObj.get('Expected_Job_Completion_Date'));
            Date d1 = Date.valueOf(dt);
            DateTime currentTime = DateTime.now();
            cs.PRN_Expected_Job_Completion_Date__c =   DateTime.newInstance(d1.year(), d1.month(), d1.day(), currentTime.hour(), currentTime.minute(), currentTime.second());
        }
        if(mapOfObj.get('FilereadyforPRNQAreview') != null)
        {
            Boolean FilereadyforPRNQAreview  = Boolean.valueOf(mapOfObj.get('FilereadyforPRNQAreview'));
            if( FilereadyforPRNQAreview == true && cs.File_ready_for_PRN_QA_review__c == false )
            {
                cs.PRN_Claim_Status__c = 'Estimate in QA'; 
                cs.Estimate_Uploaded__c = DateTime.now();
            }
            cs.File_ready_for_PRN_QA_review__c = FilereadyforPRNQAreview;
        }
        
        
        update cs;
        list<Case> cases = [SELECT id,Service_Provider__r.Name,Date_and_Time_Vendor_Accepted__c,Initial_Contact_Date__c,Job_Not_Sold_Date__c,Job_Not_Sold_Reason__c
                            ,Date_and_Time_Inspection_Changed_Reason__c,Date_and_Time_of_Inspection__c,Date_and_Time_Cancelled__c,Estimate_Amount__c,File_ready_for_PRN_QA_review__c,
                            Job_Started_Date__c,Job_Sold_Date__c,Job_Completed_Date__c,Case_Accepted_By_Contactor__c,Name_of_Note_Creator__c,Trip_Charge_and_Photos_Only__c,
                            Scheduled_Inspection_Date__c,PRN_Expected_Job_Completion_Date__c,Edited_by_Guest_User__c FROM Case WHERE id=:recordId];
        
        return cases[0];
    }*/

    @AuraEnabled
    public static Case updateCaseRecord(String recordId, String request) {
        if (String.isBlank(recordId) || String.isBlank(request))
            throw new AuraHandledException('Missing input');

        Map<String,Object> m = (Map<String,Object>)JSON.deserializeUntyped(request);

        Case c = [
            SELECT Id,
                   Job_Sold_Date__c, Job_Started_Date__c, Job_Completed_Date__c, Job_Not_Sold_Date__c,
                   Initial_Contact_Date__c, Date_and_Time_of_Inspection__c, PRN_Expected_Job_Completion_Date__c,
                   Scheduled_Inspection_Date__c, Trip_Charge_and_Photos_Only__c, File_ready_for_PRN_QA_review__c,
                   Project_Manager__c, Project_Manager_Email__c, Project_Manager_Phone__c,
                   Estimate_Amount__c, Job_Not_Sold_Reason__c, Date_and_Time_Inspection_Changed_Reason__c
            FROM Case WHERE Id = :recordId LIMIT 1
        ];

        if (m.containsKey('Job_Sold_Date'))
            c.Job_Sold_Date__c = Date.valueOf((String)m.get('Job_Sold_Date'));
        if (m.containsKey('Job_Started_Date'))
            c.Job_Started_Date__c = Date.valueOf((String)m.get('Job_Started_Date'));
        if (m.containsKey('Job_Completed_Date'))
            c.Job_Completed_Date__c = Date.valueOf((String)m.get('Job_Completed_Date'));
        if (m.containsKey('JobNotSoldDate'))
            c.Job_Not_Sold_Date__c = Date.valueOf((String)m.get('JobNotSoldDate'));

        if (m.containsKey('Initial_Contact_Date'))
            c.Initial_Contact_Date__c = Datetime.valueOf(String.valueOf(m.get('Initial_Contact_Date')).replaceAll('T', ' ').replaceAll('\\.000\\+0000', '').replaceAll('\\.000Z', ''));
        if (m.containsKey('Date_and_Time_of_Inspection'))
            c.Date_and_Time_of_Inspection__c = Datetime.valueOf(String.valueOf(m.get('Date_and_Time_of_Inspection')).replaceAll('T', ' ').replaceAll('\\.000\\+0000', '').replaceAll('\\.000Z', ''));
        if (m.containsKey('Expected_Job_Completion_Date'))
            c.PRN_Expected_Job_Completion_Date__c = Datetime.valueOf(String.valueOf(m.get('Expected_Job_Completion_Date')).replaceAll('T', ' ').replaceAll('\\.000\\+0000', '').replaceAll('\\.000Z', ''));
        if (m.containsKey('Scheduled_Inspection_Date'))
            c.Scheduled_Inspection_Date__c = Datetime.valueOf(String.valueOf(m.get('Scheduled_Inspection_Date')).replaceAll('T', ' ').replaceAll('\\.000\\+0000', '').replaceAll('\\.000Z', ''));

        
        if (m.containsKey('ProjectManagerName'))  c.Project_Manager__c        = (String)m.get('ProjectManagerName');
        if (m.containsKey('ProjectManagerPhone')) c.Project_Manager_Phone__c  = (String)m.get('ProjectManagerPhone');
        if (m.containsKey('ProjectManagerEmail')) c.Project_Manager_Email__c  = (String)m.get('ProjectManagerEmail');
        if (m.containsKey('EstimateAmount'))      c.Estimate_Amount__c        = (String)m.get('EstimateAmount');
        if (m.containsKey('Job_Not_Sold_Reason')) c.Job_Not_Sold_Reason__c    = (String)m.get('Job_Not_Sold_Reason');
        if (m.containsKey('Date_and_Time_Inspection_Changed_Reason'))
            c.Date_and_Time_Inspection_Changed_Reason__c = (String)m.get('Date_and_Time_Inspection_Changed_Reason');

        if (m.containsKey('TripChargeandPhotosOnly'))
            c.Trip_Charge_and_Photos_Only__c = (Boolean)m.get('TripChargeandPhotosOnly');
        if (m.containsKey('FilereadyforPRNQAreview'))
            c.File_ready_for_PRN_QA_review__c = (Boolean)m.get('FilereadyforPRNQAreview');

        update c;

        return [
            SELECT Id,
                   Job_Sold_Date__c, Job_Started_Date__c, Job_Completed_Date__c, Job_Not_Sold_Date__c,
                   Initial_Contact_Date__c, Date_and_Time_of_Inspection__c, PRN_Expected_Job_Completion_Date__c,
                   Scheduled_Inspection_Date__c, Trip_Charge_and_Photos_Only__c, File_ready_for_PRN_QA_review__c,
                   Project_Manager__c, Project_Manager_Email__c, Project_Manager_Phone__c,
                   Estimate_Amount__c, Job_Not_Sold_Reason__c, Date_and_Time_Inspection_Changed_Reason__c
            FROM Case WHERE Id = :c.Id
        ];
    }

    @AuraEnabled
    public static String getServiceProvider(String recordId)
    {
        System.debug('recordId'+recordId);
        System.debug('recordId'+recordId);
        list<Case> cases = [SELECT id,Date_Inspected__c,Service_Provider__r.Name,Date_and_Time_Vendor_Accepted__c,Initial_Contact_Date__c,CaseNumber,PRN_Claim_Status__c,File_ready_for_PRN_QA_review__c
                            ,Date_and_Time_Inspection_Changed_Reason__c,Date_and_Time_of_Inspection__c,Date_and_Time_Cancelled__c,Assignment_Entered_Queue__c,PRN_Expected_Job_Completion_Date__c,
                            Job_Started_Date__c,Job_Sold_Date__c,Job_Completed_Date__c,Case_Accepted_By_Contactor__c,Claim_Job_type__c,Account_Name__c,Job_Not_Sold_Date__c,Job_Not_Sold_Reason__c,
                            Scheduled_Inspection_Date__c,Edited_by_Guest_User__c,Project_Manager__c,Project_Manager_Email__c,Project_Manager_Phone__c,Estimate_Amount__c,
                            Name_of_Note_Creator__c,Program_Manager__c,Program_Manager_Email_Text__c,Trip_Charge_and_Photos_Only__c,Rejected_Reason_Note__c FROM Case WHERE id=:recordId];
        Wrapper wrap = new Wrapper();
        
        if(cases.size()>0)
        {
            wrap.cs = cases[0];
        }
        wrap.recordId = recordId;
        wrap.timezone = String.valueOf(UserInfo.getTimeZone()) ;
        String response = JSON.serialize(wrap);
        return response;
    }
    
    @AuraEnabled
    public static String getNotesHistory(String recordId)
    {
        String response = '';
        list<Case> cases = [SELECT Id FROM Case WHERE id=:recordId];
        if(cases.size()>0)
        {
            Set<Id> caseIds= new Set<Id>(); 
            caseIds.add(cases[0].Id); //include all the contact ids for which you need to retrieve content note
            Set<Id> contentDocumentIds = new Set<Id>();
            //get all contentdocumentids so that you can query on contentnote
            for(ContentDocumentLink conDoc : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :caseIds]){
                contentDocumentIds.add(conDoc.ContentDocumentId);
            }
            //get all the content notes using contentDocumentIds
            List<ContentVersion> contentNotes = [SELECT Id,Title,VersionData,Description,TextPreview,CreatedDate,Note_Creator__c,Priority__c,CreatedBy.Name FROM ContentVersion 
                                                 WHERE ContentDocumentId in :contentDocumentIds AND IsLatest = true  AND filetype='SNOTE'  ORDER BY CreatedDate DESC];
            for(ContentVersion version:contentNotes)
            {
                Blob b = version.VersionData;
                version.Description = EncodingUtil.base64Encode(b);
            }

            System.debug('version='+contentNotes);
            response = JSON.serialize(contentNotes);
            return response;
        }
        
        return '';
    }
    
    
    @AuraEnabled
    public static String getCaseId(String recordId)
    {
        System.debug('recordId'+recordId);
        String response = MyEncodingUtil.decodeString(recordId);
        list<Case> cases = [SELECT id FROM Case WHERE id=:response];
        if(cases.size()>0)
        {
            return response;
        }
        else
        {
            return null;
        } 
    }


public class FileRow {
            @AuraEnabled public Id       VersionId;
            @AuraEnabled public Id       ContentDocumentId;
            @AuraEnabled public String   Title;
            @AuraEnabled public String   FileType;
            @AuraEnabled public String  ContentSize;
            @AuraEnabled public Datetime CreatedDate;
            @AuraEnabled public String   DownloadUrl;
        }
    @AuraEnabled
    public static List<FileRow> getFiles(String recordId)
    {
        List<FileRow> fileRows = new List<FileRow>();
        Set<Id> docIds = new Set<Id>();
        for (ContentDocumentLink link : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId]) {
            docIds.add(link.ContentDocumentId);
        }
        List<ContentVersion> versions = [SELECT Id, Title, Description, Note_Creator__c, Priority__c, Origin, OwnerId, FileType, PublishStatus, VersionData,
                                     ContentSize,ContentDocumentId,PathOnClient, CreatedDate FROM ContentVersion WHERE ContentDocumentId IN :docIds
                                     AND filetype != 'SNOTE' AND Guest_Record_fileupload__c = 'true' ORDER BY CreatedDate DESC];
        if(versions.isEmpty())
        {
            return new List<FileRow>();
        }
        Set<Id> verIds = new Map<Id,ContentVersion>(versions).keySet();
        Map<Id, ContentDistribution> distByVer = new Map<Id, ContentDistribution>();
        for (ContentDistribution d : [
            SELECT Id, ContentVersionId, ContentDownloadUrl
            FROM ContentDistribution
            WHERE ContentVersionId IN :verIds
            ORDER BY CreatedDate DESC
        ]) distByVer.put(d.ContentVersionId, d);

        for (ContentVersion ver : versions) {
            FileRow row = new FileRow();
            row.VersionId = ver.Id;
            row.ContentDocumentId = ver.ContentDocumentId;
            row.Title = ver.Title;
            row.FileType = ver.FileType;
            row.ContentSize = ver.ContentSize != null ? bytesToKb(ver.ContentSize) : '0 Kb';
            row.CreatedDate = ver.CreatedDate;
            row.DownloadUrl = distByVer.get(ver.Id)?.ContentDownloadUrl;
            fileRows.add(row);
        }
        return fileRows;
    }
    private static String bytesToKb(Integer bytes) {
        if(bytes/1024 < 1024) {
            return (bytes / 1024).toString() + ' Kb';
        }
        else {
            return (bytes / 1024 / 1024).toString() + ' Mb';
        }
    }
    
    
    @AuraEnabled
    public static void linkFiletoCase(String recordId, String fileId, String filetypes)
    {
        final Integer MAX_FILE_SIZE = 25 * 1024 * 1024;
        ContentVersion conVersion = [SELECT Id, Title, Description, Note_Creator__c, Priority__c, Origin, OwnerId, FileType, PublishStatus, VersionData,
                                     ContentSize,ContentDocumentId,PathOnClient, CreatedDate FROM ContentVersion WHERE Id =:fileId];

        if(conVersion.ContentSize > MAX_FILE_SIZE)
        {
            delete new ContentDocument(Id = conVersion.ContentDocumentId);
            throw new AuraHandledException('File size exceeds the maximum allowed size of 25 MB');
        }
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:ION_Self_Callout/services/apexrest/vendorportal/createContentDistribution');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        Map<String, Object> payload = new Map<String, Object>{
                        'contentVersionId' => fileId,
                        'recordId' => recordId
                        };
        request.setBody(JSON.serialize(payload));
        HttpResponse response = http.send(request);
        System.debug('response='+response);
        
        User us =[  //SOQL Query contained dynamic claus
                    SELECT id 
                    FROM User
                    Where Id =: System.Label.ProcessOwner AND IsActive = true
                 ];
        ContentVersion contVersion = new ContentVersion(); 
        contVersion.Id = fileId;
        contVersion.IsSecured__c = false;

        //contVersion.Title = conVersion.Title; 
        //contVersion.Note_Creator__c = conVersion.Note_Creator__c; 
        //contVersion.Priority__c = conVersion.Priority__c;
        //contVersion.VersionData = conVersion.VersionData;
        //contVersion.CreatedById = us.Id;
        //contVersion.PathOnClient = conVersion.PathOnClient;
        //contVersion.Priority__c = conVersion.Priority__c;
        //contVersion.VersionData = conVersion.VersionData;

        contVersion.Guest_Record_fileupload__c = 'true';
        update contVersion;
        
        Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:contVersion.Id].ContentDocumentId;
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId =  conDocId;
        cdl.LinkedEntityId = recordId;
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        //insert cdl;

        //Database.delete(conVersion.ContentDocumentId);
        list<Case> cases = [SELECT Id, Case_Files_Uploaded__c, Photos_Sheet_Automation_Document_ID__c,Photos_Sheet_Automation_Master_list__c,
                            Send_Photo_Sheet_Scheduler__c,Managed_Repair_Network__c
                            FROM Case
                            WHERE id =:recordId];
        if(cases.size()>0)
        {
            Case cs = cases[0];
            if(cs.Case_Files_Uploaded__c==null )
            {
                cs.Case_Files_Uploaded__c = filetypes;
            }else if( ! cs.Case_Files_Uploaded__c.containsIgnoreCase(filetypes))
            {
                cs.Case_Files_Uploaded__c = cs.Case_Files_Uploaded__c + ';' +filetypes;
            }
            if( filetypes.equalsIgnoreCase('Photos Sheet') )
            {
                if(cs.Photos_Sheet_Automation_Master_list__c == null)
                {
                    cs.Photos_Sheet_Automation_Master_list__c = conDocId;
                }
                else
                {
                    cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c  + ',' +conDocId;
                }
                cs.Send_Photo_Sheet_Scheduler__c = true;
                Managed_Repair_Network__c mrn = new Managed_Repair_Network__c();
                mrn.Id = cs.Managed_Repair_Network__c;
                mrn.Send_Photo_Sheet_Scheduler__c = true;
                update mrn;
            }
            else if(  filetypes.equalsIgnoreCase('Corrected Estimate') )
            {
               cs.PRN_Claim_Status__c = 'Estimate in QA'; 
            }
            update cs;
            
        }
        
        //return cdl.Id;
    }
    
    
    public class Wrapper{
        public Case cs;
        public String recordId;
        public String timezone;
        
    }
}