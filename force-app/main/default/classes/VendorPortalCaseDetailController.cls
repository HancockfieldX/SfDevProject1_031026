public class VendorPortalCaseDetailController {
    
    private static final String CASE_CLOSED = 'Closed';
    private static final String ENGINEERING_CLOSED = 'EngineeringClosed';
    private static final String CASE_ENGINEERING_RECORDTYPE = 'Engineering';
    private static final String CASE_MRN_RECORDTYPE = 'ManagedRepairNetwork';
    
    private without sharing class SystemCall{
        public void DMLOperation(List<SObject> recordList, String DMLOperation){
            if(DMLOperation == 'UPDATE'){
                UPDATE recordList;
            }else if(DMLOperation == 'INSERT'){
                INSERT recordList;
            }
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static String decodeString(String encodedString) {
        return MyEncodingUtil.decodeString(encodedString);
    }
    
    @AuraEnabled(cacheable=true)
    public static List<FieldSetMemberWrapper> getFieldSetMembers( String objectName, String recordId) {
        
        Case c = [SELECT Id, Status,RecordTypeId, Recordtype.developerName FROM Case WHERE Id = :recordId];
        String fieldSetName = c.Recordtype.developerName == CASE_ENGINEERING_RECORDTYPE ? CASE_ENGINEERING_RECORDTYPE : CASE_MRN_RECORDTYPE;
        if (c.Recordtype.developerName == CASE_ENGINEERING_RECORDTYPE && c.status == CASE_CLOSED){
            fieldSetName = ENGINEERING_CLOSED;
        }
        List<FieldSetMemberWrapper> wrapperList = new List<FieldSetMemberWrapper>();
        Set<String> fieldList = new Set<String>();
        Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectName);
        Map<String,Schema.SObjectfield> fieldMap = sObjectType.getDescribe().fields.getMap();            
        if (sObjectType != null) {
            Schema.FieldSet fieldSet = sObjectType.getDescribe().fieldsets.getMap().get(fieldSetName);
            if (fieldSet != null) {
                for (Schema.FieldSetMember fsm : fieldSet.getFields()) {
                    fieldList.add(fsm.getFieldPath());
                    wrapperList.add(new FieldSetMemberWrapper(fsm));
                }
            }
        }
        FieldSetMemberWrapper recordTypeDef = new FieldSetMemberWrapper();
        recordTypeDef.fieldPath = 'RecordTypeId';
        recordTypeDef.isHidden = true;
        wrapperList.add(recordTypeDef);
        for(FieldSetMemberWrapper fieldDef: wrapperList){
            Schema.DescribeFieldResult fieldDescResult = fieldMap.get(fieldDef.fieldPath).getDescribe();
            if (Auth.CommunitiesUtil.isGuestUser()){
                fieldDef.isReadOnly = fieldDescResult.isCalculated();
            }else{
                fieldDef.isReadOnly = !fieldDescResult.isUpdateable();
            }               	
            List<picklistWrapper> pickValue = new List<picklistWrapper>();
            for(Schema.PicklistEntry pickEntry : fieldDescResult.getPicklistValues()){
                pickValue.add(new picklistWrapper(pickEntry.getLabel(),pickEntry.getValue()));
            }
            fieldDef.options = pickValue;
            if(fieldDef.type == 'REFERENCE'){
                If (fieldDef.fieldPath.endsWith('__c')){
                    fieldList.add(fieldDef.fieldPath.Substring(0,fieldDef.fieldPath.length()-1)+ 'r.Name');
                }else{
                    fieldList.add(fieldDef.fieldPath.Substring(0,fieldDef.fieldPath.length()-2)+'.Name');
                }
                fieldDef.objectName = String.valueOf(fieldDescResult?.getReferenceTo()?.get(0));                
            }
        }
        if(recordId != null){
            List<SObject> record = Database.query('SELECT RecordTypeId,'+String.join(fieldList,',') + ' FROM '+objectName + ' WHERE Id=:recordId');
            for(FieldSetMemberWrapper fieldDef: wrapperList){
                fieldDef.value = record[0].get(fieldDef.fieldPath);
                System.debug(fieldMap);
                if(fieldDef.fieldPath == 'Record_Type_Name__c' || fieldDef.fieldPath == 'CaseNumber'){
                    fieldDef.isHidden = true;
                }
                if(fieldDef.type == 'REFERENCE'){
                    If (fieldDef.fieldPath.endsWith('__c')){
                        fieldDef.referenceValue = (String)record[0].getSObject(fieldDef.fieldPath.Substring(0,fieldDef.fieldPath.length()-1)+ 'r')?.get('Name');
                    }else{
                        fieldDef.referenceValue = (String)record[0].getSObject(fieldDef.fieldPath.Substring(0,fieldDef.fieldPath.length()-2))?.get('Name');
                    }
                }
            }
        }
        return wrapperList;
    }
    
    @AuraEnabled
    public static void updateCase(Case record){
        try{
            new SystemCall().DMLOperation(new List<SObject>{record}, 'UPDATE');
        }catch(DMLException dmlEx){
            throw new AuraHandledException(dmlEx.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Case getCase(Id recordId){
        return [SELECT fields(Standard) FROM Case WHERE id=:recordId];
    }
    
    public class picklistWrapper{
        @AuraEnabled public String label;
        @AuraEnabled public String value;
        public pickListWrapper(String label,String value){
            this.label = label;
            this.value= value;
        }
    }
    
    public class FieldSetMemberWrapper {
        @AuraEnabled public String label;
        @AuraEnabled public String fieldPath;
        @AuraEnabled public String objectName;
        @AuraEnabled public String type;
        @AuraEnabled public List<picklistWrapper> options;
        @AuraEnabled public Integer length;
        @AuraEnabled public Boolean required;
        @AuraEnabled public Boolean isReadOnly;
        @AuraEnabled public Object value;
        @AuraEnabled public String referenceValue;
        @AuraEnabled public Boolean isLookup;
        @AuraEnabled public Boolean isMultipicklist;
        @AuraEnabled public Boolean isTextArea;
        @AuraEnabled public Boolean isDate;
        @AuraEnabled public Boolean isHidden=false;
        @AuraEnabled public Boolean isCheckbox;
        
        
        public FieldSetMemberWrapper(){}
        
        public FieldSetMemberWrapper(Schema.FieldSetMember fsm) {
            this.label = fsm.getLabel();
            this.fieldPath = fsm.getFieldPath();
            this.type = String.valueOf(fsm.getType());
            this.length = fsm.getSObjectfield().getDescribe().getLength();
            this.required = fsm.getRequired();
            getType(String.valueOf(fsm.getType()));
        }
        
        private void getType(String fieldType){
            //String componentType = '';
            SWITCH ON fieldType{
                WHEN 'MULTIPICKLIST'{
                    this.isMultipicklist = true;
                }
                WHEN 'REFERENCE'{
                    this.isLookup = true;
                }
                WHEN 'TEXTAREA'{
                    this.isTextArea = true;
                }
                WHEN 'DATETIME'{
                    this.isDate = true;
                }
                WHEN 'BOOLEAN'{
                    this.isCheckbox = true;
                }
            }
        }
    }
    
    @AuraEnabled
    public static void confirmAuthority(String recordId, String reason, String createdBy)
    {
        Case cs = new Case(); 
        cs.Id = recordId;
        cs.Last_Escalation_Note__c = reason;
        cs.Authority_Status__c = 'Authority Requested';
        cs.Date_Authority_Requested__c = DateTime.now();
        cs.Authority__c = true;
        try{
            new SystemCall().DMLOperation(new List<SObject>{cs}, 'UPDATE');
        }catch(DMLException dmlEx){
            throw new AuraHandledException(dmlEx.getMessage());
        }
        
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Authority Requested';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf(reason);
        objCntNote.Priority__c = 'High';
        objCntNote.Note_Creator__c = createdBy;
        objCntNote.FirstPublishLocationId = cs.Id; 
        objCntNote.IsSecured__c = false;
        try{
            new SystemCall().DMLOperation(new List<SObject>{objCntNote}, 'INSERT');
        }catch(DMLException dmlEx){
            throw new AuraHandledException(dmlEx.getMessage());
        }
    }
    
    @AuraEnabled
    public static void confirmRejectOrCancelAssignment(String recordId, String reason, String operation)
    {
        Case caseRecord = [SELECT Id, Claim__c,RecordType.DeveloperName, PRN_Claim_Status__c FROM Case WHERE Id = :recordId];
        if(operation == 'Cancel'){
            if(caseRecord.PRN_Claim_Status__c == 'Estimate in QA' || caseRecord.PRN_Claim_Status__c == 'Pending Client Approval'){
                throw new AuraHandledException('Case Cannot be Cancelled');
            }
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
            selects = String.join(selectFields, ',');
        }
        String query = 'SELECT ' + selects + ',Managed_Repair_Network__c FROM ' + objectName + ' WHERE id = \''+recordId+'\'';   
        
        if(query.containsIgnoreCase('Managed_Repair_Network__c') )
        {
            System.debug('query111'+query);
        }
        list<Case> cases = Database.query(query);
        Case cs = cases[0];
        //Id oldId = cs.Id;
        //Id oldMrnId = cs.Managed_Repair_Network__c;
        String mfn = cs.MFN__c;
        Case newCase = cs.clone();
        
        if(caseRecord.RecordType.DeveloperName == 'Managed_Repair_Network'){
        cs.PRN_Claim_Status__c = (operation == 'Cancel') ? 'Job Not Sold' : 'Closed';
        } else if(caseRecord.RecordType.DeveloperName == 'Engineering'){
            cs.Status = 'Assignment Rejected';
        } else {
            return;
        }
        cs.R__c = true;
        if(operation == 'Cancel'){
            cs.Cancelled_Reason_Note__c = reason; 
            cs.Date_and_Time_Cancelled__c = DateTime.now();        
        }else if(operation == 'Reject'){
            cs.Rejected_Reason_Note__c = reason; 
            cs.Date_and_Time_Rejected__c = DateTime.now();        
        }
        cs.Vendor_Access_Encrypted_Id__c = null;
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
        UPDATE cs;
        //new SystemCall().DMLOperation(new List<SObject>{cs}, 'UPDATE');
        if(caseRecord.RecordType.DeveloperName == 'Managed_Repair_Network'){
            newCase.Id = null;
            newCase.Service_Provider__c = null;
            newCase.Previous_Service_Provider_That_Cancelled__c = cs.Service_Provider__r.Name;
            newCase.Previous_Reassigned_Case__c = cs.Id;
            newCase.Previous_Reassigned_MRN__c = cs.Managed_Repair_Network__c;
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
            newCase.Claim__c = cs.Claim__c;
            new SystemCall().DMLOperation(new List<SObject>{newCase}, 'INSERT');
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Case getCaseInfo(String recordId)
    {
        if(recordId == null){
            return null;
        }
        list<Case> cases = [SELECT id,Status,Engineering_Firm_Name__c,RecordTypeId,Date_Inspected__c,Service_Provider__r.Name,Date_and_Time_Vendor_Accepted__c,Initial_Contact_Date__c,CaseNumber,PRN_Claim_Status__c,File_ready_for_PRN_QA_review__c
                            ,Date_and_Time_Inspection_Changed_Reason__c,Date_and_Time_of_Inspection__c,Date_and_Time_Cancelled__c,Assignment_Entered_Queue__c,PRN_Expected_Job_Completion_Date__c,
                            Job_Started_Date__c,Job_Sold_Date__c,Job_Completed_Date__c,Case_Accepted_By_Contactor__c,Claim_Job_type__c,Account_Name__c,Job_Not_Sold_Date__c,Job_Not_Sold_Reason__c,
                            Scheduled_Inspection_Date__c,Edited_by_Guest_User__c,Project_Manager__c,Project_Manager_Email__c,Project_Manager_Phone__c,Estimate_Amount__c,
                            Name_of_Note_Creator__c,Program_Manager__c,Program_Manager_Email_Text__c,Trip_Charge_and_Photos_Only__c,Rejected_Reason_Note__c FROM Case WHERE id=:recordId];
        return cases[0];
    }
    
    @AuraEnabled
    public static void acceptMRNCase(String recordId)
    {
        List<SObject> record = Database.query('SELECT RecordType.Name FROM Case WHERE Id=:recordId');
        if(!record.isEmpty()){
            Case cs = (Case)record[0];
            cs.Id = recordId;
            cs.Date_and_Time_Vendor_Accepted__c = DateTime.now();
            cs.Case_Accepted_By_Contactor__c = true;
            if(cs.RecordType.Name != CASE_ENGINEERING_RECORDTYPE){
                cs.PRN_Claim_Status__c = 'Contractor Accepted';
            }else{
                cs.Status = 'Accepted';
            }
            try{
                new SystemCall().DMLOperation(new List<SObject>{cs}, 'UPDATE');
            }catch(DMLException dmlEx){
                throw new AuraHandledException(dmlEx.getMessage());
            }
        }
    }
    
}