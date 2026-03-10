public class CaseTriggerHandler {
    
    private static Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
    private static Id engRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();
    
    public static void onBeforeInsert(List<Case> newList) {
        
        if(StopTriggerRecursion.insertcaseRec == True && StopTriggerRecursion.insertcaseRecMRN == True){
            determineRecordTypeInsert(newList);
            system.debug('CaseInsertRecursionMRNandEngineering');
        }
        updateDuplicateCase(newList);//Case Only    
        updateProgramManager(newList);  
        updateProgramManagerOnCase(newList);
        updateBillingDetails(newList);
		system.debug('Case data');System.debug(newList);        
    }
    
    public static void onBeforeUpdate(List<Case> newList, Map<Id, Case> oldMap) {
        updatePRNStatus(newList, oldMap);
        if(StopTriggerRecursion.updateCaseRec == True && StopTriggerRecursion.updateCaseRecMRN == True){
            determineRecordTypeUpdate(newList, oldMap);
            system.debug('CaseUpdateRecursionMethodsMRNAndEngineering');
        }
        createNoteFromListView(newList, oldMap); //Case Only
        catCounter(newList); //Case only
        addInspectionText(newList, oldMap);//Case Only
        updateDuplicateCase(newList);//Case Only
        updateProgramManagerOnUpdate(newList, oldMap);
        system.debug('CaseUpdateRecursionOutsideMethods');
        FileTypeStatusUpdate(newList, oldMap);
    }
    
    public static void updateBillingDetails(List<Case> newList)
    {
        if(StopTriggerRecursion.updateduplicate)
        {
            for(Case  cs : newList)
            {
                if( cs.Adjuster_Billing_Contact__c == 'Yes'){
                    If(cs.Adjuster_Name__c != null){
                        cs.Billing_Point_of_Contact_Name__c = cs.Adjuster_Name__c;
                    }
                    if(cs.Adjuster_Email__c != null){
                        cs.Billing_Point_of_Contact_Email_Address__c = cs.Adjuster_Email__c;
                    } 
                    if(cs.Adjuster_Phone__c != null){
                        cs.Billing_Point_of_Contact_Phone_Number__c = cs.Adjuster_Phone__c;
                    }   
                }
            }
        }
    }
    
    //FileType Mapping
    public static void FileTypeStatusUpdate(List<Case> newList,Map<Id, Case> oldMap){
        for(Case c : newList) {
            if(c.Engineering_File_Type__c != null && c.Engineering_File_Type__c != oldMap.get(c.Id).Engineering_File_Type__c){
                if(c.Engineering_File_Type__c == 'Final Engineer Report' || c.Engineering_File_Type__c == 'Estimate/Repair Schematics' || c.Engineering_File_Type__c == 'Report Addendum'){
                    c.Status = 'Internal QA';
                }else if(c.Engineering_File_Type__c == 'Invoice'){ c.Status = 'Submitted';
                }   
            }
        }
    }
    
    public static void onBeforeDelete(List<Case> oldList){
        
    }
    
    public static void onAfterDelete(List<Case> oldList){
        deleteManagedRepairObjectLinkedToCase(oldList);
        if(StopTriggerRecursion.deleteCaseRec){
            SyncCaseToEngineering.deleteEngineeringRec(oldList);
        }
    }    
    public static void onAfterInsert(List<Case> newList) {
        if(StopTriggerRecursion.insertcaseRec == True && StopTriggerRecursion.insertcaseRecMRN == True){
            determineRecordTypeInsertAfter(newList);
            checkforDateFields(newList,null);
        }
        
        refreshMilestoneAutomation(newList, null); //Case Only   
        mrnMilestoneTaskDueDateUpdate(newList, null); //Case Only
        deleteXactandSwyfftClaims(newList); //Case Only
        //catCounter(newList); // Case only
        createRIM(newList);// Case only
        //createHancockClaim(newList);
        system.debug('CaseInsertAfterInsertionCaseOnly');
        for(Case cs:newList){
            if(cs.Account_Name__c != null && cs.Account_Name__c == 'Westfield'){
                if(cs.Adjuster_Email__c != null){sendConfirmationEmail(cs,cs.Adjuster_Email__c);
                }else if(cs.Representative_Email__c != null){sendConfirmationEmail(cs,cs.Representative_Email__c);
                }else if(cs.Insured_s_Appraiser_Email_Address__c != null){sendConfirmationEmail(cs,cs.Insured_s_Appraiser_Email_Address__c);
                }
            }
        }
    }
    
    public static void onAfterUpdate(List<Case> newList, Map<Id, Case> oldMap) {
        system.debug('StopTriggerRecursion.UpdateCaseRecMRNThisisOutside ' + StopTriggerRecursion.updateCaseRecMRN);
        if(StopTriggerRecursion.updateCaseRec == True && StopTriggerRecursion.updateCaseRecMRN == True){
            system.debug('StopTriggerRecursion.UpdateCaseRecMRN ' + StopTriggerRecursion.updateCaseRecMRN);
            determineRecordTypeUpdateAfter(newList, oldMap);
            checkforDateFields(newList,oldMap);
        }
        refreshMilestoneAutomation(newList, oldMap); //Case Only
        mrnMilestoneTaskDueDateUpdate(newList, oldMap); //Case Only
        sendUpdateRequestToXact(newList, oldMap);
        updateJobTypeToXact(newList, oldMap);
        updateReporting(newList, oldMap);
        checkforPRNJOBCompleted(newList, oldMap);
        updateHancockInspectionDatetime(newList, oldMap);
        cancelXactCase(newList, oldMap);
        sendInvoiceBilltoQuickbooks(newList,oldMap);
        system.debug('CaseUpdateAfterCaseOnly');
        
    }
    //So this company has two processes that act as two legs of the business. One business segment is managed repair object
    //the other is Engineering. These 2 objects were seperated and we decided we wanted to bring everything to case so we 
    //can have all our data in one object for better movement to our AWS server
    //Essentially what happens now is that any update or creation of one object makes the same change or create in the
    // sister object. For example if the recordtype in case is engineering it creates a record that mimics everything in 
    // the  engineering object record. Everything is the same and all the mappings are the same. 
    private static void determineRecordTypeInsert (List<Case> newList) {
        List<Case> mrnRecords = new List<Case>();
        List<Case> engRecords = new List<Case>();
        for(Case caseRec : newList) {
            if(caseRec.recordtypeid == mrnRecordTypeID){                         
                mrnRecords.add(caseRec);              
            }
            if(caseRec.recordtypeid == engRecordTypeID){                         
                engRecords.add(caseRec);              
            }
            
        }
        
        if(mrnRecords.size() > 0 && StopTriggerRecursion.insertMRNRec){
            populateDefaultFields(mrnRecords); // Done
            addAccount(mrnRecords); // Done     
            populateZipCode(mrnRecords, null); // Done
            system.debug('CaseInsertBeforeMRN');
        }
        if(engRecords.size() > 0 && StopTriggerRecursion.insertEngRec){
            system.debug('engRecordsSize accountissue ' + engRecords.size());
            populateZipCode(engRecords, null); //*****Engineering Requirement
            // associateHarborClaimToCarrier(engRecords); //*****Engineering Requirement
            addAccountEngineering(engRecords);//*****Engineering Requirement
            system.debug('CaseInsertBeforeEngineering');
        }
    }
    //Westfield Confirmation Email
    public static void sendConfirmationEmail(Case cRec, String toEmail){
        list<String> recipientList =  new list<String>(); recipientList.add(toEmail); EmailTemplate eTemplate = [SELECT Id, HTMLValue, Subject from EmailTemplate where DeveloperName = 'Westfield_Confirmation_Email' limit 1]; String strbody = eTemplate.HTMLValue;
        if(cRec.Vendor_Services_Requested__c != null){ strbody = strbody.replace('##VENDOR_SERVICE_REQUESTED##',cRec.Vendor_Services_Requested__c); }else{  strbody = strbody.replace('for ##VENDOR_SERVICE_REQUESTED##',' ');
        }
        strbody = strbody.replace('##CLIAM_NUMBER##',cRec.Claim__c); Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage(); mail.setSubject(eTemplate.Subject); mail.setHtmlBody(strbody); mail.setSaveAsActivity(false); mail.setToAddresses(recipientList); List<OrgWideEmailAddress> lstEmailAddress=[select Id from OrgWideEmailAddress WHERE Address='customercare@hancockclaims.com']; mail.setOrgWideEmailAddressId(lstEmailAddress[0].Id); Messaging.SendEmailResult[] resultMail = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    
    private static void determineRecordTypeInsertAfter (List<Case> newList) {
        List<Case> mrnRecords = new List<Case>();
        List<Case> engRecords = new List<Case>();
        for(Case caseRec : newList) {
            if(caseRec.recordtypeid == mrnRecordTypeID){                         
                mrnRecords.add(caseRec);              
            }
            if(caseRec.recordtypeid == engRecordTypeID){                         
                engRecords.add(caseRec);              
            }
            
        }
        
        if(mrnRecords.size() > 0 && StopTriggerRecursion.insertMRNRec){
            syncCaseToMRN.createMRNRec(newList);
        }
        if(engRecords.size() > 0 && StopTriggerRecursion.insertEngRec){
            SyncCaseToEngineering.createEngineeringRec(newList);
        }
    }    
    private static void determineRecordTypeUpdate (List<Case> newList, Map<Id, Case> oldMap) {
        List<Case> mrnRecords = new List<Case>();
        List<Case> engRecords = new List<Case>();
        for(Case caseRec : newList) {
            if(caseRec.recordtypeid == mrnRecordTypeID){                         
                mrnRecords.add(caseRec);              
            }
            if(caseRec.recordtypeid == engRecordTypeID){                         
                engRecords.add(caseRec);              
            }
            
        }
        
        if(mrnRecords.size() > 0  && stopTriggerRecursion.updateCaseRecMRN == True){
            closePRNJobCompletedCases(mrnRecords, oldMap); //Done
            workAuthStatusChange(mrnRecords, oldMap); //Done
            //populateStatusFieldsOnMRN(mrnRecords, oldMap); //Done
            populateAssignmentinQA(mrnRecords, oldMap); // Done
            insertWorkHistory(mrnRecords, oldMap); //Done
            populateZipCode(mrnRecords, oldMap);
            system.debug('CaseUpdateBeforeUpdateMRN');
        }
        if(engRecords.size() > 0 && stopTriggerRecursion.updateCaseRec == True){
            // associateHarborClaimToCarrier(engRecords);  //*****Engineering Requirement
            populateZipCode(engRecords, oldMap); //  *** Engineering Requirement
            insertInspectionHistory(engRecords, oldMap); //*****Engineering Requirement 
            associateAccountNameEngineeringFilter(engRecords, oldMap);  //*****Engineering Requirement
            insertWorkHistory(engRecords, oldMap); //Done
            system.debug('CaseUpdateBeforeUpdateEngineering');
        }
    }
    
    private static void determineRecordTypeUpdateAfter (List<Case> newList, Map<Id, Case> oldMap) {
        List<Case> mrnRecords = new List<Case>();
        List<Case> engRecords = new List<Case>();
        for(Case caseRec : newList) {
            if(caseRec.recordtypeid == mrnRecordTypeID){                         
                mrnRecords.add(caseRec);              
            }
            if(caseRec.recordtypeid == engRecordTypeID){                         
                engRecords.add(caseRec);              
            }
            
        }
        
        if(mrnRecords.size() > 0  && stopTriggerRecursion.updateCaseRecMRN == True){
            syncCaseToMRN.updateMRNRec(newList, oldMap);
        }
        if(engRecords.size() > 0 && stopTriggerRecursion.updateCaseRec == True){
            SyncCaseToEngineering.updateEngineeringRec(oldMap,newList);
        }
    }
    //For this class whenever we delete the case record object we delete it in the mrn record.
    private static void deleteManagedRepairObjectLinkedToCase(List<Case> oldList){
        if(triggercontextutility.isFirstRun()){
            List <ID> caseToDelete = new List<ID>();
            for(Case c : oldList){
                if(c.RecordTypeId == mrnRecordTypeID)
                    caseToDelete.add(c.managed_repair_network__c);     
            }
            List <Managed_Repair_Network__c> mrpToDelete = [Select ID  From Managed_Repair_Network__c Where ID IN:caseToDelete];
            if(mrpToDelete.size()>0)
            {
                delete mrpToDelete;
            }
            
        }
    }
    public static void createRIM(List<Case> newList){
        System.debug('insertCreateRIM');
        if(StopTriggerRecursion.insertCreateRIM)
        {
            StopTriggerRecursion.insertCreateRIM = false;
            list<Reporting_Inventory_Milestone__c> listOfRIM = new list<Reporting_Inventory_Milestone__c>();
            for(Case cs:newList)
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'New Case';
                listOfRIM.add(rim);
            }
            insert listOfRIM; 
        }
        
    }
    public static void updateDuplicateCase(List<Case> newList)
    {
        if(StopTriggerRecursion.updateduplicate)
        {
            Set<String> claims = new Set<String>();
            Map<String,Integer> mapOfClaims = new Map<String,Integer>();
            for(Case  cs : newList)
            {
                if( cs.claim__c != null && cs.RecordTypeId == mrnRecordTypeId )
                {
                    claims.add(cs.claim__c);
                }
            }
            System.debug('duplicate query' + claims.size());
            if(claims.size()>0)
            {
                StopTriggerRecursion.updateduplicate = false;
                list<Case> cases = [SELECT id,claim__c FROM Case WHERE RecordTypeId =:mrnRecordTypeId AND  claim__c in :claims];
                for(Case  cs : cases)
                {
                    if(mapOfClaims.keySet().contains(cs.claim__c)) 
                    {
                        Integer count = mapOfClaims.get(cs.claim__c) + 1;
                        mapOfClaims.put(cs.claim__c,count);               
                    }
                    else {    mapOfClaims.put(cs.claim__c, 1 );  
                    }
                }
                for(Case  cs : newList)
                {
                    if( cs.RecordTypeId == mrnRecordTypeId && mapOfClaims.keySet().contains(cs.claim__c))
                    {
                        Integer count = mapOfClaims.get(cs.claim__c);
                        if( Trigger.isinsert ) { cs.Duplicate_Cases_Count__c = count;
                        } else if( Trigger.isupdate ) {  cs.Duplicate_Cases_Count__c = count-1;
                        }
                        
                    }
                }
            }
            
        }
        
    }
    public static void updateReporting(List<Case> newList, Map<Id, Case> oldMap)
    {
        if(StopTriggerRecursion.updateReporting)
        {
            Map<Id, Case> oldMap1 = new Map<Id, Case>();
            List<Case> newList1 = new List<Case>();
            
            for(Case cs:newList)
            {
                Case oldCase = oldMap.get(cs.Id);
                if( ( cs.RecordTypeId == mrnRecordTypeId &&  ( cs.PRN_Claim_Status__c != oldCase.PRN_Claim_Status__c || cs.Program_Manager__c != oldcase.Program_Manager__c ) )
                   ||  ( cs.RecordTypeId == engRecordTypeId &&  ( cs.Status != oldCase.Status || cs.Program_Manager__c != oldcase.Program_Manager__c ) ) )
                {
                    oldMap1.put(cs.Id,oldCase);
                    newList1.add(cs);
                    StopTriggerRecursion.updateReporting = false;
                }
            }
            if(newList1.size()>5 && ( !System.isFuture() ) && ( !System.isBatch() )) 
            {
                Database.executeBatch( new ReportingBatchHelper(newList1, oldMap1) );
            }
            else if( newList1.size()> 0 && newList1.size() < 50 ) {
                ReportingHelper.createRIMs(newList1, oldMap1);
            }
            
            if( newList1.size()> 0 && Test.isRunningTest() && ( !System.isFuture() ) && ( !System.isBatch() )) {
                Database.executeBatch( new ReportingBatchHelper(newList1, oldMap1) );
            }
        }
        
    }
    public static void sendUpdateRequestToXact(List<Case> newList, Map<Id, Case> oldMap){
        if(StopTriggerRecursion.updateXactServiceProvider == true ){
            for(Case c : newList){
                if((c.case_origins__c == 'Xact API' || (c.link_to_claim_system__c !=null && c.link_to_claim_system__c.contains('xact'))) 
                   && c.Service_Provider__c != null 
                   && oldMap.get(c.Id) != null
                  ){
                      if(c.Service_Provider__c != oldMap.get(c.Id).Service_Provider__c){
                          Service_Provider_Questionnaire__c serviceProvider = 
                              [SELECT Id, Xactnet_Address__c FROM Service_Provider_Questionnaire__c where Id = :c.Service_Provider__c];
                          String csId = c.Id; 
                          StopTriggerRecursion.updateXactServiceProvider = false;
                          XactWebService.updateServiceProviderInXact(csId, c.MFN__c, serviceProvider.Xactnet_Address__c);
                      }
                  }
            }
        }
    } 
    public static void updateJobTypeToXact(List<Case> newList, Map<Id, Case> oldMap) {
        if(StopTriggerRecursion.updateJobTypeToXact == true ){
            for(Case c : newList){
                if((c.case_origins__c == 'Xact API' || (c.link_to_claim_system__c !=null && c.link_to_claim_system__c.contains('xact'))) 
                   && c.Claim_Job_type__c != null 
                   && oldMap.get(c.Id) != null
                  ){
                      if(c.Claim_Job_type__c != oldMap.get(c.Id).Claim_Job_type__c && System.isFuture() == false && System.isBatch() == false ){
                          
                          StopTriggerRecursion.updateJobTypeToXact = false;
                          XactWebService.updateJobTypeInXact(c.Id, c.MFN__c, c.Claim_Job_type__c);
                      }
                  }
            }
        }
    }
    private static void populateStatusFieldsOnMRN(List<Case> newList, Map<Id, Case> oldMap) {
        for(Case caseRec : newList) {
            if(caseRec.RecordTypeId == mrnRecordTypeID){
                if(caseRec.Reassigned_Date__c != null && caseRec.Reassigned_Date__c != oldMap.get(caseRec.Id).Reassigned_Date__c) {
                    caseRec.File_Status__c = 'Closed';
                    caseRec.PRN_Claim_Status__c = 'Closed';
                }
            }
        }
    }  
    private static void populateAssignmentinQA(List<Case> newList, Map<Id, Case> oldMap) {
        for(Case caseQA : newList) {           
            if(caseQA.prn_claim_status__c == 'Estimate in QA' && caseQA.prn_claim_status__c != oldMap.get(caseQA.Id).prn_claim_status__c && caseQA.Assignment_Entered_QA__c == null) {
                caseQA.Assignment_entered_qa__c = datetime.now();
            }
            
        }
    }
    
    private static void insertWorkHistory(List<Case> newList, Map<Id, Case> oldMap) {
        List<work_plan_history__c> validList = new List<work_plan_history__c>();
        for(Case caseRec : newList) {
            if(caseRec.work_plan__c != oldMap.get(caseRec.Id).work_plan__c) {
                work_plan_history__c work = new work_plan_history__c();
                work.case__c = caseRec.id;
                if( caseRec.RecordTypeId == mrnRecordTypeId ) {
                    work.Managed_Repair_Network__c = caseRec.managed_repair_network__c;  
                }
                else if( caseRec.RecordTypeId == engRecordTypeId  && caseRec.Engineering_Id__c != null  && caseRec.Engineering_Id__c != '' ) {
                    work.Engineering__c =   caseRec.Engineering_Id__c;
                }
                work.Date__c = datetime.now();
                work.Old_Value__c = oldMap.get(caseRec.Id).work_plan__c;
                work.New_Value__c = caseRec.work_plan__c;
                validList.add(work);
            }
            
        } insert validList;
    }
    private static void mrnMilestoneTaskDueDateUpdate(List<Case> newList, Map<Id, Case> oldMap){
        if(!system.isfuture() && !system.isBatch())  {
            Set<ID> mrnIds = new Set<ID>();
            for (case mrnCase : newList){
                if(oldmap == null && mrnCase.RecordTypeId == mrnRecordTypeId){
                    mrnIds.add(mrnCase.ID); 
                }
                
                if(oldMap != null && mrnCase.RecordTypeId == mrnRecordTypeId && 
                   (mrnCase.assignment_entered_queue__c != oldMap.get(mrnCase.Id).assignment_entered_queue__c ||
                    mrnCase.prn_claim_status__c != oldMap.get(mrnCase.Id).prn_claim_status__c ||
                    mrnCase.scheduled_inspection_date__c != oldMap.get(mrnCase.Id).scheduled_inspection_date__c ||
                    mrnCase.qa_approval_date__c != oldMap.get(mrnCase.Id).qa_approval_date__c)){
                        mrnIds.add(mrnCase.ID); 
                    } 
                
            }
            system.debug('Point of contact future method ' + System.isfuture());
            if (mrnIds.Size() > 0){
                mrnMilestoneTaskDueDateUpdateMethod(mrnIds);                     
            }
        }
    }
    //Changing the Task Due Date on Case to let the Program Managers know when a certain task is due. 
    //Task due dates are taken from the Managed Repair Entitlement Milestones
    @future
    private static void mrnMilestoneTaskDueDateUpdateMethod(Set <ID> mrnIds){  
        system.debug('Batata2: ' + triggercontextutility.isfirstrun());
        List<case> updatetaskcaselist = new List<case>();
        List<CaseMilestone> B = [SELECT Id, targetdate, MilestoneTypeID,CaseID
                                 FROM CaseMilestone WHERE  CaseID IN :mrnIds];   
        system.debug(B);
        Map<Id,datetime> CaseIdvsMileStoneMap = new Map<Id,datetime>();
        if(B!= null && B.size() > 0){
            for(CaseMilestone each : B){
                if(String.isNotEmpty(each.CaseID)){
                    CaseIdvsMileStoneMap.put(each.CaseID,each.TargetDate);
                }
            }
        }
        
        List<Case> casesForUpdates = [Select ID, Target_Date__c from case where ID in :CaseIdvsMileStoneMap.keyset()];    
        system.debug(casesforupdates);
        for (Case c : casesForUpdates){
            if (CaseIdvsMileStoneMap.containskey(c.Id)){ 
                c.Target_Date__c  = CaseIdvsMileStoneMap.get(c.id); 
                c.Task_Due_Date__c = CaseIdvsMileStoneMap.get(c.id).date();
                system.debug(c.target_date__c);
                updatetaskcaselist.add(c);
            }            
        }
        update casesforupdates;
        
    }
    
    
    //For this method we have a zipcode obect that has all 42000 zip codes in the US. What we are doing here is based
    //on the zip code entered we completely automate the city state county to the case record (and the associated sister
    //or brother record) so this is where we start with what we need help with. For managed repair we did a really 
    //fast way of connecting them which you see down there. Just a full update or create whenever anything is created
    //or changed. This breaks because when we update things with process builder the associated sister record doesn't get
    //properly updated(due to after trigger stop recursion) so we pushed this instead so it probably needs rewriting
    private static void populateZipCode(List<Case> newList, Map<Id, Case> oldMap) {
        List<case> populateDefaultList = new List<Case>();
        Map<Case, String> zipCodeMap = new Map<Case, String>();
        for(Case caseRec : newList) {
            if(oldMap == null && caseRec.Zip_code__c != null && caseRec.Zip_code__c.length() > 4){
                zipCodeMap.put(caseRec, caseRec.Zip_code__c.substring(0,5));               
                populateDefaultList.add(caseRec);
            }
            if(oldMap != null && caseRec.Zip_Code__c != null && caseRec.Zip_code__c.length() > 4 && caseRec.Zip_code__c != oldMap.get(caseRec.Id).Zip_code__c){
                zipCodeMap.put(caseRec, caseRec.Zip_code__c.substring(0,5));
                populateDefaultList.add(caseRec);
            }
            
        }
        if(zipCodeMap != null && zipCodeMap.size() > 0){
            map<String,Zip_code__c> zipTest = new Map<String,Zip_Code__c>();
            for(Zip_code__c zip : [Select ID, Name, City__c, State__c,county__c From Zip_code__c Where Name IN:zipCodeMap.values()]){
                zipTest.put(zip.name, zip);
            }
            
            for(Case C: populateDefaultList){               
                String zipt = c.Zip_code__c.substring(0,5);
                if(zipTest.get(zipt) != null){
                    c.Zip_Code_ID__c = zipTest.get(zipt).id;
                    c.county__c = zipTest.get(zipt).county__c;
                    c.City__c = zipTest.get(zipt).city__c;
                    c.State__c = zipTest.get(zipt).state__c;
                }
            }
            
        }
    }
    
    //This is to add text times for the text message automation
    private static void addInspectionText(List<Case> newList, Map<Id, Case> oldMap) {
        Time dtime = time.newInstance(0, 0, 0, 0);
        integer year = 0;
        integer month = 0;
        integer day = 0;
        integer hour = 0;
        for(Case C : newList) {
            //This is realistically another class that we just added in here because it was based on the same field
            //what it does is creates a time when the engineer is expected to come within 1 hour of the inspection date
            //we use one of the fields to send in an email template for example if time is 4pm we send an email saying
            //we will come between 3 and 5 pm 
            // second part to this is filling in two fields that let us know when to send this email. If the time on 
            // the field is 10AM or lower we send an email the day before using a workflow rule. if it is after 10 we
            // send at am henc the AM or PM field
            
            if(C.date_and_time_of_inspection__c != oldMap.get(C.Id).date_and_time_of_inspection__c && c.Date_and_Time_of_Inspection__c != null){
                Time time_1000 = Time.newInstance(  10,  0, 0, 0 );
                dtime = c.date_and_time_of_inspection__c.time();
                year = c.Date_and_Time_of_Inspection__c.year();
                month = c.Date_and_Time_of_Inspection__c.month();
                day = c.Date_and_Time_of_Inspection__c.day();
                hour = c.Date_and_Time_of_Inspection__c.hour();
                if(dtime < time_1000){            
                    c.Date_and_Time_of_Inspection_AM_Message__c = datetime.newInstanceGmt(year, month, day - 1, 21, 0, 0);
                    c.Date_and_Time_of_Inspection_PM_Message__c = null;
                }else{
                    c.Date_and_Time_of_Inspection_PM_Message__c = datetime.newInstanceGmt(year, month, day, 12, 0, 0);
                    c.Date_and_Time_of_Inspection_AM_Message__c = null;
                }
                
            }
        }
    }
    
    
    private static void insertInspectionHistory(List<Case> newList, Map<Id, Case> oldMap) {
        List<inspection_plan_history__c> validList = new List<inspection_plan_history__c>();
        Time dtime = time.newInstance(0, 0, 0, 0);
        integer year = 0;
        integer month = 0;
        integer day = 0;
        integer hour = 0;
        for(Case C : newList) {
            if(C.date_and_time_of_inspection__c != oldMap.get(C.Id).date_and_time_of_inspection__c && c.Date_and_Time_Inspection_Changed_Reason__c != null) {
                inspection_plan_history__c inspection = new inspection_plan_history__c();
                inspection.case__c = c.id;
                inspection.engineering__c = c.engineering_id__c;
                inspection.Date_changed__c = datetime.now();
                inspection.Old_Value__c = oldMap.get(c.Id).date_and_time_of_inspection__c;
                inspection.New_Value__c = c.date_and_time_of_inspection__c;
                inspection.reason_for_change__c = c.Date_and_Time_Inspection_Changed_Reason__c;
                validList.add(inspection);
            }
            //This is realistically another class that we just added in here because it was based on the same field
            //what it does is creates a time when the engineer is expected to come within 1 hour of the inspection date
            //we use one of the fields to send in an email template for example if time is 4pm we send an email saying
            //we will come between 3 and 5 pm 
            // second part to this is filling in two fields that let us know when to send this email. If the time on 
            // the field is 10AM or lower we send an email the day before using a workflow rule. if it is after 10 we
            // send at am henc the AM or PM field
            
        }
        
        insert validList;
    }
    
    
    //this is just populating the default fields for mrn records. 
    private static void populateDefaultFields(List<Case> newList) {
        for(Case caseRec : newList) {
            if(caseRec.recordtypeid == mrnRecordTypeID){                         
                caseRec.Created_Date__c = system.now();
                caseRec.PRN_Claim_Status__c = 'New';
                caseRec.Task_Due_Date__c = date.today();
                
            }
            
        }
    }
    
    // this is to add a counter whenever a case a CAT case is assigned
    private static void catCounter(List<Case> newList) { 
        List<String> jobTypeString = new List<String>();
        //Map<ID,List<String>> serviceCounterToUpdate = new Map<ID,List<String>>();
        Map<String,Map<String,Integer>> serviceCounterToUpdate = new Map<String,Map<String,Integer>>();
        Map<String,Map<String,Integer>> serviceCounterToRemove = new Map<String,Map<String,Integer>>();
        
        for(Case caseRec : newList) {
            DateTime datecreated = caseRec.Createddate;
            DAte created =  Date.newInstance(datecreated.year(), datecreated.month(), datecreated.day());    
            if( caseRec.recordtypeid == mrnRecordTypeID && caseRec.cat_code__c != null && (caseRec.service_provider__c != null || caseRec.Contractor__c != null ) && caseRec.PRN_Claim_Status__c != 'Closed' && ( created > (Date.today() -2)) &&
               caseRec.Cat_Assigned_Updated__c == false && caseRec.claim_job_type__c != null &&  (caseRec.claim_job_type__c.containsIgnoreCase('Tarp')  || caseRec.claim_job_type__c.containsIgnoreCase('EMS Board/Tarp')|| caseRec.claim_job_type__c.containsIgnoreCase('Tree') ||
                                                                                                  caseRec.claim_job_type__c.containsIgnoreCase('Water') ||  caseRec.claim_job_type__c.containsIgnoreCase('Repair') ||  caseRec.claim_job_type__c.containsIgnoreCase('General')))
            {
                caseRec.Cat_Assigned_Updated__c = true;
                String servicekey = '';
                if(caseRec.service_provider__c != null)
                {
                    servicekey = caseRec.service_provider__c;
                }
                else
                {
                    servicekey = caseRec.Contractor__c;
                }
                if(caseRec.claim_job_type__c.containsIgnoreCase('Tarp')|| caseRec.claim_job_type__c.containsIgnoreCase('EMS Board/Tarp'))
                {
                    if(serviceCounterToUpdate.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToUpdate.get(servicekey);
                        if(mapOfJobs.keySet().contains('Tarp'))
                        {
                            Integer count  = mapOfJobs.get('Tarp');
                            count = count + 1;
                            mapOfJobs.put('Tarp', count);
                        }
                        else
                        {
                            mapOfJobs.put('Tarp', 1);
                        }
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('Tarp', 1);
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('Tree'))
                {
                    if(serviceCounterToUpdate.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToUpdate.get(servicekey);
                        if(mapOfJobs.keySet().contains('Tree'))
                        {
                            Integer count  = mapOfJobs.get('Tree');
                            count = count + 1;
                            mapOfJobs.put('Tree', count);
                        }
                        else
                        {
                            mapOfJobs.put('Tree', 1);
                        }
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('Tree', 1);
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('Water'))
                {
                    if(serviceCounterToUpdate.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToUpdate.get(servicekey);
                        if(mapOfJobs.keySet().contains('Water'))
                        {
                            Integer count  = mapOfJobs.get('Water');
                            count = count + 1;  mapOfJobs.put('Water', count);
                        }
                        else
                        {
                            mapOfJobs.put('Water', 1);
                        }
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('Water', 1);     serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    } 
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('Repair'))
                {
                    if(serviceCounterToUpdate.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToUpdate.get(servicekey);
                        if(mapOfJobs.keySet().contains('Repair'))
                        {
                            Integer count  = mapOfJobs.get('Repair');
                            count = count + 1;          mapOfJobs.put('Repair', count);
                        }
                        else
                        {
                            mapOfJobs.put('Repair', 1);
                        }
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('Repair', 1);
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    } 
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('General'))
                {
                    if(serviceCounterToUpdate.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToUpdate.get(servicekey);
                        if(mapOfJobs.keySet().contains('General'))
                        {
                            Integer count  = mapOfJobs.get('General');
                            count = count + 1;
                            mapOfJobs.put('General', count);
                        }
                        else
                        {
                            mapOfJobs.put('General', 1);
                        }
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('General', 1);
                        serviceCounterToUpdate.put(servicekey,mapOfJobs);
                    }  
                }
                
            }
            else if( caseRec.recordtypeid == mrnRecordTypeID  && caseRec.cat_code__c != null  && (caseRec.service_provider__c != null || caseRec.Contractor__c != null ) && caseRec.PRN_Claim_Status__c == 'Closed' && 
                    caseRec.Cat_Assigned_Updated__c == true && caseRec.claim_job_type__c != null &&   ( created > (Date.today() -2))
                    && (caseRec.claim_job_type__c.containsIgnoreCase('Tarp') || caseRec.claim_job_type__c.containsIgnoreCase('EMS Board/Tarp')|| caseRec.claim_job_type__c.containsIgnoreCase('Tree') ||
                        caseRec.claim_job_type__c.containsIgnoreCase('Water') ||  caseRec.claim_job_type__c.containsIgnoreCase('Repair') ||  
                        caseRec.claim_job_type__c.containsIgnoreCase('General')))
            {
                caseRec.Cat_Assigned_Updated__c = false; 
                String servicekey = '';
                if(caseRec.service_provider__c != null)
                {
                    servicekey = caseRec.service_provider__c;
                }
                else
                {
                    servicekey = caseRec.Contractor__c;
                }
                if(caseRec.claim_job_type__c.containsIgnoreCase('Tarp') || caseRec.claim_job_type__c.containsIgnoreCase('EMS Board/Tarp'))
                {
                    if(serviceCounterToRemove.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToRemove.get(servicekey);
                        if(mapOfJobs.keySet().contains('Tarp'))
                        {
                            Integer count  = mapOfJobs.get('Tarp');count = count + 1; mapOfJobs.put('Tarp', count);
                        }
                        else   {  mapOfJobs.put('Tarp', 1); }  serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('Tarp', 1);
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('Tree'))
                {
                    if(serviceCounterToRemove.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToRemove.get(servicekey);
                        if(mapOfJobs.keySet().contains('Tree'))
                        {
                            Integer count  = mapOfJobs.get('Tree'); count = count + 1;  mapOfJobs.put('Tree', count);
                        }
                        else {     mapOfJobs.put('Tree', 1);
                             }
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>(); mapOfJobs.put('Tree', 1);
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                    
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('Water'))
                {
                    if(serviceCounterToRemove.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToRemove.get(servicekey);
                        if(mapOfJobs.keySet().contains('Water'))
                        {
                            Integer count  = mapOfJobs.get('Water'); count = count + 1;  mapOfJobs.put('Water', count);
                        }
                        else  {  mapOfJobs.put('Water', 1);
                              }
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('Water', 1);
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    } 
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('Repair'))
                {
                    if(serviceCounterToRemove.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToRemove.get(servicekey);
                        if(mapOfJobs.keySet().contains('Repair'))
                        {
                            Integer count  = mapOfJobs.get('Repair'); count = count + 1;                 mapOfJobs.put('Repair', count);
                        }
                        else   { mapOfJobs.put('Repair', 1);   } serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>(); mapOfJobs.put('Repair', 1); serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }  
                }
                else if(caseRec.claim_job_type__c.containsIgnoreCase('General'))
                {
                    if(serviceCounterToRemove.keySet().contains(servicekey))
                    {
                        Map<String,Integer> mapOfJobs = serviceCounterToRemove.get(servicekey);
                        if(mapOfJobs.keySet().contains('General'))
                        {
                            Integer count  = mapOfJobs.get('General');
                            count = count + 1; 
                            mapOfJobs.put('General', count);
                        }
                        else { 
                            mapOfJobs.put('General', 1); 
                        }
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }
                    else
                    {
                        Map<String,Integer> mapOfJobs = new Map<String,Integer>();
                        mapOfJobs.put('General', 1); 
                        serviceCounterToRemove.put(servicekey,mapOfJobs);
                    }    
                }
            }
            
        }
        Set<String> serviceIds = new Set<String>();
        serviceIds.addAll(serviceCounterToUpdate.keySet());
        serviceIds.addAll(serviceCounterToRemove.keySet());
        System.debug('serviceCounterToUpdate=>'+serviceCounterToUpdate);
        System.debug('serviceCounterToRemove=>'+serviceCounterToRemove);
        if(serviceIds.size()>0)
        {
            List<Service_Provider_Questionnaire__c> serviceProviders = [Select ID, name,Water_Mitigation_CAT_Assigned__c,Tarping_CAT_Assigned__c,Tree_Removal_CAT_Assigned__c,
                                                                        Rebuild_CAT_Assigned__c from Service_Provider_Questionnaire__c 
                                                                        Where id in:serviceIds OR  Name in:serviceIds]; 
            system.debug('Service Providers' + ServiceProviders);
            system.debug('ServiceIDs' + serviceids);
            if(serviceCounterToUpdate.size() > 0)
            {
                for(Service_Provider_Questionnaire__c  serviceProvider:serviceProviders)
                {
                    Map<String,Integer> mapOfJobs = new  Map<String,Integer>();
                    if(serviceCounterToUpdate.keySet().contains(serviceProvider.Id))
                    {
                        mapOfJobs = serviceCounterToUpdate.get(serviceProvider.Id);
                        
                    }
                    Map<String,Integer> mapNameofJobs = new  Map<String,Integer>();
                    if(serviceCounterToUpdate.keyset().contains(serviceProvider.name)){
                        
                        mapNameofJobs = serviceCounterToUpdate.get(serviceProvider.name);
                    }
                    
                    if(mapOfJobs.keySet().contains('Tarp') || mapNameofJobs.keySet().contains('Tarp') )
                    {
                        if(serviceProvider.Tarping_CAT_Assigned__c == null)    
                        { 
                            serviceProvider.Tarping_CAT_Assigned__c = 0; 
                        }
                        Integer tarping = mapOfJobs.get('Tarp');
                        Integer tarpingName = mapNameofJobs.get('Tarp');
                        if(tarping == null){tarping=0;}
                        if(tarpingName == null){tarpingName=0;} 
                        serviceProvider.Tarping_CAT_Assigned__c = serviceProvider.Tarping_CAT_Assigned__c + tarping + tarpingName ;
                    }
                    if(mapOfJobs.keySet().contains('Tree') || mapNameofJobs.keySet().contains('Tree'))
                    {
                        if(serviceProvider.Tree_Removal_CAT_Assigned__c == null)    { serviceProvider.Tree_Removal_CAT_Assigned__c = 0;   }
                        Integer Tree = mapOfJobs.get('Tree');
                        Integer TreeName = mapNameofJobs.get('Tree');
                        if(Tree == null){Tree=0;}
                        if(TreeName == null){TreeName=0;} 
                        serviceProvider.Tree_Removal_CAT_Assigned__c = serviceProvider.Tree_Removal_CAT_Assigned__c + Tree + TreeName ;
                    }
                    if(mapOfJobs.keySet().contains('Water') || mapNameofJobs.keySet().contains('Water'))
                    {
                        if(serviceProvider.Water_Mitigation_CAT_Assigned__c == null)    { serviceProvider.Water_Mitigation_CAT_Assigned__c = 0;   }
                        Integer water = mapOfJobs.get('Water');
                        Integer waterName = mapNameofJobs.get('Water');
                        if(water == null){water=0;}
                        if(waterName == null){waterName=0;} 
                        serviceProvider.Water_Mitigation_CAT_Assigned__c = serviceProvider.Water_Mitigation_CAT_Assigned__c + water + waterName;
                    }
                    if(mapOfJobs.keySet().contains('Repair') || mapNameofJobs.keySet().contains('Repair'))
                    {
                        if(serviceProvider.Rebuild_CAT_Assigned__c == null)    { serviceProvider.Rebuild_CAT_Assigned__c = 0;   }
                        Integer Repair = mapOfJobs.get('Repair');
                        Integer RepairName = mapNameofJobs.get('Repair');
                        if(Repair == null){Repair=0;}
                        if(RepairName == null){RepairName=0;} 
                        serviceProvider.Rebuild_CAT_Assigned__c = serviceProvider.Rebuild_CAT_Assigned__c + Repair + RepairName;
                    }
                    if(mapOfJobs.keySet().contains('General') || mapNameofJobs.keySet().contains('General'))
                    {
                        if(serviceProvider.Rebuild_CAT_Assigned__c == null)    { serviceProvider.Rebuild_CAT_Assigned__c = 0;   }
                        Integer General = mapOfJobs.get('General');
                        Integer GeneralName = mapNameofJobs.get('General');    
                        if(General == null){General=0;}
                        if(GeneralName == null){GeneralName=0;} 
                        serviceProvider.Rebuild_CAT_Assigned__c = serviceProvider.Rebuild_CAT_Assigned__c + General + GeneralName ;
                    }
                }
            }
            if(serviceCounterToRemove.size() > 0)
            {
                system.debug(serviceCounterToRemove + 'Service Counter');
                for(Service_Provider_Questionnaire__c  serviceProvider:serviceProviders)
                {
                    Map<String,Integer> mapOfJobs = new  Map<String,Integer>();
                    if(serviceCounterToRemove.keySet().contains(serviceProvider.Id))
                    {
                        mapOfJobs = serviceCounterToRemove.get(serviceProvider.Id);
                    }
                    Map<String,Integer> mapNameOfJobs = new  Map<String,Integer>();
                    if(serviceCounterToRemove.keySet().contains(serviceProvider.name))
                    {
                        mapNameOfJobs = serviceCounterToRemove.get(serviceProvider.name);
                    }
                    
                    if(mapOfJobs.keySet().contains('Tarp') || mapNameOfJobs.keySet().contains('Tarp'))
                    {
                        if(serviceProvider.Tarping_CAT_Assigned__c == null)    { serviceProvider.Tarping_CAT_Assigned__c = 0;   }
                        Integer tarping = mapOfJobs.get('Tarp');      Integer tarpingName = mapNameofJobs.get('Tarp');
                        if(tarping == null){tarping=0;}
                        if(tarpingName == null){tarpingName=0;} 
                        serviceProvider.Tarping_CAT_Assigned__c = serviceProvider.Tarping_CAT_Assigned__c - tarping - tarpingName ;
                    }
                    if(mapOfJobs.keySet().contains('Tree') || mapNameOfJobs.keySet().contains('Tree'))
                    {
                        if(serviceProvider.Tree_Removal_CAT_Assigned__c == null)    { serviceProvider.Tree_Removal_CAT_Assigned__c = 0;   }
                        Integer Tree = mapOfJobs.get('Tree');       Integer TreeName = mapNameofJobs.get('Tree');
                        if(Tree == null){Tree=0;}
                        if(TreeName == null){TreeName=0;} 
                        serviceProvider.Tree_Removal_CAT_Assigned__c = serviceProvider.Tree_Removal_CAT_Assigned__c - Tree - TreeName ;
                    }
                    if(mapOfJobs.keySet().contains('Water') || mapNameOfJobs.keySet().contains('Water'))
                    {
                        if(serviceProvider.Water_Mitigation_CAT_Assigned__c == null)    { serviceProvider.Water_Mitigation_CAT_Assigned__c = 0;   }
                        Integer water = mapOfJobs.get('Water');
                        Integer waterName = mapNameofJobs.get('Water');
                        if(water == null){water=0;}
                        if(waterName == null){waterName=0;} 
                        serviceProvider.Water_Mitigation_CAT_Assigned__c = serviceProvider.Water_Mitigation_CAT_Assigned__c - water - waterName;
                    }
                    if(mapOfJobs.keySet().contains('Repair') || mapNameOfJobs.keySet().contains('Repair'))
                    {
                        if(serviceProvider.Rebuild_CAT_Assigned__c == null)    { serviceProvider.Rebuild_CAT_Assigned__c = 0;   }
                        Integer Repair = mapOfJobs.get('Repair');
                        Integer RepairName = mapNameofJobs.get('Repair');
                        if(Repair == null){Repair=0;}
                        if(RepairName == null){RepairName=0;} 
                        serviceProvider.Rebuild_CAT_Assigned__c = serviceProvider.Rebuild_CAT_Assigned__c - Repair - RepairName;
                    }
                    if(mapOfJobs.keySet().contains('General') || mapNameOfJobs.keySet().contains('General'))
                    {
                        if(serviceProvider.Rebuild_CAT_Assigned__c == null)    { serviceProvider.Rebuild_CAT_Assigned__c = 0;   }
                        Integer General = mapOfJobs.get('General');
                        Integer GeneralName = mapNameofJobs.get('General');    
                        if(General == null){General=0;}
                        if(GeneralName == null){GeneralName=0;} 
                        serviceProvider.Rebuild_CAT_Assigned__c = serviceProvider.Rebuild_CAT_Assigned__c - General - GeneralName ;
                    }
                }
            }
            if( serviceProviders.size() > 0 )
            {
                update serviceProviders;
            }
            
        }
        
        
        
    }
    
    // this is to auto add account names as well as delete duplicate cases that come from the ninja form and have to be added to Xact
    private static void addAccount(List<Case> newList) { 
        String Security_First_Id = label.Security_First_Id;
        String Openly_AccountId = label.Openly_AccountId;
        Map<String, Id> myMap = new Map<String, Id>();
        Set<String> excludedOrigins = new Set<String>();
        excludedOrigins.addAll(Label.Excluded_Case_Origins.split(','));

        List<Account> aid = [Select id, name From Account Where Account_type__c = 'carrier'];   
        if(aid.size() > 0){         
            for(account a : aid){
                myMap.put(a.name, a.Id);
            }
        }
        for(Case caseRec : newList) {
            
            if( caseRec.Case_Origins__c != null &&   caseRec.Case_Origins__c == 'Vivint EMS Web form'  && caseRec.AccountId != Security_First_Id  && caseRec.AccountId != Openly_AccountId ) {
                 caseRec.AccountId = myMap.get('Vivint Inc');
            }
            else if(  caseRec.AccountId != Security_First_Id && caseRec.AccountId != Openly_AccountId && !excludedOrigins.contains(caseRec.Case_Origins__c)) {
                if(caseRec.claim__c != null && caseRec.Claim__c.startswithignorecase('C')){
                    caseRec.AccountId = myMap.get('American Integrity Insurance Co');
                    if(caseRec.Request_Contractor_Ninja_Form__c == True){
                        caseRec.Delete_Xact_Ninja_Form__c = True;
                    }
                }
                if(caseRec.claim__c != null   && (caseRec.Claim__c.isNumeric() && (caseRec.Claim__c.length() <= 5 && caseRec.Claim__c.startswithignorecase('4') 
                                                                                   || (caseRec.Claim__c.length() == 8 && caseRec.Claim__c.startswithignorecase('100'))                             ) 
                                                 )){
                                                     caseRec.AccountId = myMap.get('Safepoint Insurance Company');
                                                     if( caseRec.Claim__c.length() <= 5 ){       caseRec.Safepoint_File_Listener_Contact__c = label.Safepoint_Personal_File_Listener;
                                                                                         }
                                                     else {    caseRec.Safepoint_File_Listener_Contact__c = label.Safepoint_Commercial_File_Listener;
                                                          }
                                                 }
                if(caseRec.claim__c != null  && (caseRec.Claim__c.startswithignorecase('M') 
                                                 || caseRec.Claim__c.startswithignorecase('W') 
                                                 || (caseRec.Claim__c.startswithignorecase('H') &&  caseRec.Claim__c.length() > 11)
                                                 || (caseRec.Claim__c.isNumeric() && caseRec.Claim__c.length() <= 5 && !caseRec.Claim__c.startswithignorecase('4'))
                                                )){
                                                    caseRec.AccountId = myMap.get('Maison Insurance Company');
                                                    if(caseRec.Request_Contractor_Ninja_Form__c == True){
                                                        caseRec.Delete_Xact_Ninja_Form__c = True;
                                                    }
                                                }
                if(caseRec.claim__c != null  && (caseRec.Claim__c.startswithignorecase('S') || caseRec.Claim__c.containsIgnoreCase('SWYC'))){ 
                    caseRec.AccountId = myMap.get('Swyfft');
                    if(caseRec.Request_Contractor_Ninja_Form__c == True){
                        caseRec.Delete_Xact_Ninja_Form__c = True;
                    }
                }
                if(caseRec.claim__c != null  && caseRec.Claim__c.startswithignorecase('O')){
                    caseRec.AccountId = myMap.get('Olympus Insurance Company');  
                    if(caseRec.Request_Contractor_Ninja_Form__c == True){
                        caseRec.Delete_Xact_Ninja_Form__c = True;
                    }
                }
                if(caseRec.claim__c != null  && caseRec.Claim__c.startswithignorecase('HO') && caseRec.Claim__c.length() <= 11){
                    caseRec.AccountId = myMap.get('Openly'); 
                }
                if( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('velocity') ) {
                    if( myMap.containsKey('Velocity Risk Claims LLC') ) {
                        caseRec.AccountId = myMap.get('Velocity Risk Claims LLC'); 
                    }
                }
                
                if(  ( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('Centauri Insurance') ) || 
                   ( caseRec.Claim__c != null && caseRec.Claim__c.startsWithIgnoreCase('M') && (caseRec.Claim__c.length() == 5 || caseRec.Claim__c.length() == 6 ) )   ||
                   ( caseRec.Adjuster_Email__c != null && caseRec.Adjuster_Email__c.containsIgnoreCase('@auw.com') )  ) {
                       if( myMap.containsKey('Centauri Insurance') ) {
                           caseRec.AccountId = myMap.get('Centauri Insurance'); 
                       }  
                   }
                
                if( caseRec.Claim__c != null &&  caseRec.Claim__c.isNumeric() &&  caseRec.Claim__c.startswithignorecase('010') && caseRec.Claim__c.length() == 11 && caseRec.AccountId == null ) {
                  if( myMap.containsKey('Frontline Insurance') ) {
                           caseRec.AccountId = myMap.get('Frontline Insurance'); 
                       }  
                }
                
                //Westfield
                if( caseRec.Claim__c != null &&  caseRec.Claim__c.isNumeric() &&  caseRec.Claim__c.startswithignorecase('000') && caseRec.Claim__c.length() == 10 && caseRec.AccountId == null ) {
                  if( myMap.containsKey('Westfield') ) {
                           caseRec.AccountId = myMap.get('Westfield'); 
                       }  
                }
                
                if( caseRec.Claim__c!= null && caseRec.Claim__c.contains('-') ) {
                    list<String> claimNumbers = caseRec.Claim__c.split('-');
                    if( claimNumbers != null && claimNumbers.size() == 2 && claimNumbers[0] != null && claimNumbers[1] != null
                       && claimNumbers[0].length() == 12 && claimNumbers[1].length() == 6 && claimNumbers[0].isNumeric()  && claimNumbers[1].isNumeric()) {
                        if( myMap.containsKey('Plymouth Rock') ) {
                           caseRec.AccountId = myMap.get('Plymouth Rock'); 
                       }
                    }
                }
                
                integer year =  Date.Today().Year();
                string s1=string.valueof(year).right(2);
                Integer Year2= Integer.valueof(s1);
                if(caseRec.Claim__c != null &&  caseRec.Claim__c.startswithignorecase(year2+'PR') && caseRec.Claim__c.length() == 15 && caseRec.AccountId == null){
                    if( myMap.containsKey('Branch Insurance') ) {   caseRec.AccountId = myMap.get('Branch Insurance'); 
                    }
                }
                
                if(caseRec.Claim__c != null &&  caseRec.Claim__c.startswithignorecase('55') && caseRec.Claim__c.length() == 12 && caseRec.AccountId == null){
                    if( myMap.containsKey('Mutual Of Enumclaw') ) {   caseRec.AccountId = myMap.get('Mutual Of Enumclaw'); 
                    }
                }
                
                if(caseRec.Claim__c != null &&  caseRec.Claim__c.startswithignorecase('CLM-') && caseRec.Claim__c.length() == 12 && caseRec.AccountId == null){
                    if( myMap.containsKey('Berkley One') ) {     caseRec.AccountId = myMap.get('Berkley One'); 
                    }
                }
                
            }
            
        }
        
    }
    // this is to auto add account names as well as delete duplicate cases that come from the ninja form and have to be added to Xact
    private static void addAccountEngineering(List<Case> newList) {
        system.debug('newListAccountIssue ' +newList);
        String Security_First_Id = label.Security_First_Id;
        String Openly_AccountId = label.Openly_AccountId;
        Map<String, Id> myMap = new Map<String, Id>();
        Set<String> excludedOrigins = new Set<String>();
        excludedOrigins.addAll(Label.Excluded_Case_Origins.split(','));
        
        List<Account> aid = [Select id, name From Account Where Account_type__c = 'carrier'];   
        if(aid.size() > 0){         
            for(account a : aid){
                myMap.put(a.name, a.Id);
            }
        }
        for(Case caseRec : newList) {
            System.debug('CSORIGIN::'+ caseRec.Case_Origins__c);
            if( (caseRec.Claim_Job_type__c == null ||  caseRec.Claim_Job_type__c == '' || caseRec.Claim_Job_type__c != 'Roof Condition Report')  
               && caseRec.AccountId != Security_First_Id  && caseRec.AccountId != Openly_AccountId  && !excludedOrigins.contains(caseRec.Case_Origins__c)) {
                    System.debug('CSORIGIN INSIDE::'+ caseRec.Case_Origins__c);
                if(caseRec.claim_number__c != null && caseRec.claim_number__c.startswithignorecase('C')){
                    if(myMap.keySet().contains('American Integrity Insurance Co'))
                    {
                        caseRec.AccountId = myMap.get('American Integrity Insurance Co');
                        caseRec.Selected_Carrier_Filter__c = 'American Integrity Insurance Co';
                    }
                    
                }
                if(caseRec.claim_number__c != null   && (caseRec.claim_number__c.isNumeric() && (caseRec.claim_number__c.length() <= 5 && caseRec.claim_number__c.startswithignorecase('4') 
                                                                                                 || (caseRec.claim_number__c.length() == 8 && caseRec.claim_number__c.startswithignorecase('100'))                             ) 
                                                        )){                                                        
                                                            if(myMap.keySet().contains('Safepoint Insurance Company'))
                                                            {
                                                                caseRec.AccountId = myMap.get('Safepoint Insurance Company');
                                                                caseRec.Selected_Carrier_Filter__c = 'Safepoint Insurance Company';
                                                                if( caseRec.claim_number__c.length() <= 5 ){
                                                                    caseRec.Safepoint_File_Listener_Contact__c = label.Safepoint_Personal_File_Listener;
                                                                }
                                                                else {
                                                                    caseRec.Safepoint_File_Listener_Contact__c = label.Safepoint_Commercial_File_Listener;
                                                                }
                                                            }
                                                        }
                if(caseRec.claim_number__c != null  && (caseRec.claim_number__c.startswithignorecase('M') 
                                                        || caseRec.claim_number__c.startswithignorecase('W') 
                                                        || (caseRec.claim_number__c.startswithignorecase('H') &&  caseRec.claim_number__c.length() > 11)
                                                        || (caseRec.claim_number__c.isNumeric() && caseRec.claim_number__c.length() <= 5 && !caseRec.claim_number__c.startswithignorecase('4'))
                                                       )){
                                                           if(myMap.keySet().contains('Maison Insurance Company'))
                                                           {
                                                               caseRec.AccountId = myMap.get('Maison Insurance Company');
                                                               caseRec.Selected_Carrier_Filter__c = 'Maison Insurance Company';
                                                           }
                                                           
                                                           if(caseRec.Request_Contractor_Ninja_Form__c == True){
                                                               caseRec.Delete_Xact_Ninja_Form__c = True;
                                                           }
                                                       }
                if(caseRec.claim_number__c != null  && (caseRec.claim_number__c.startswithignorecase('S') || caseRec.claim_number__c.containsIgnoreCase('SWYC'))){
                    if(myMap.keySet().contains('Swyfft'))
                    {
                        caseRec.AccountId = myMap.get('Swyfft'); 
                        caseRec.Selected_Carrier_Filter__c = 'Swyfft';
                    }
                    
                    if(caseRec.Request_Contractor_Ninja_Form__c == True){
                        caseRec.Delete_Xact_Ninja_Form__c = True;
                    }
                }
                if(caseRec.claim_number__c != null  && caseRec.claim_number__c.startswithignorecase('O')){ 
                    if(myMap.keySet().contains('Olympus Insurance Company'))
                    {
                        caseRec.AccountId = myMap.get('Olympus Insurance Company');
                        caseRec.Selected_Carrier_Filter__c = 'Olympus Insurance Company';
                    }
                    
                    if(caseRec.Request_Contractor_Ninja_Form__c == True){
                        caseRec.Delete_Xact_Ninja_Form__c = True;
                    }
                }
                if(caseRec.claim_number__c != null  && caseRec.claim_number__c.startswithignorecase('HO') && caseRec.claim_number__c.length() <= 11){
                    if(myMap.keySet().contains('Openly'))
                    {
                        caseRec.AccountId = myMap.get('Openly');  
                        caseRec.Selected_Carrier_Filter__c = 'Openly'; 
                    }
                    
                }
                if(caseRec.Claim_Number__c.substring(0,1) == '1' && caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.contains('Coastal Insurance')){ 
                    caseRec.Insurance_Carrier__c = 'US Coastal Insurance Company';
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '11'&& caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Coastal') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'US Coastal Property and Casualty Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '20'&& caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.contains('Harbor')){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Safe Harbor Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '30' && caseRec.Insurance_Carrier__c != null&& (caseRec.Insurance_Carrier__c.contains('Spinnaker') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Spinnaker Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '35' && caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Palomar') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Palomar Specialty Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '40' && caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Rockingham') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';       caseRec.Insurance_Carrier__c = 'Rockingham Casualty Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '42'&& caseRec.Insurance_Carrier__c != null  && (caseRec.Insurance_Carrier__c.contains('National') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';       caseRec.Insurance_Carrier__c = 'National Fire & Marine';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '44'&& caseRec.Insurance_Carrier__c != null  && caseRec.Insurance_Carrier__c.contains('Harbor')){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims 44 Insurance';      caseRec.Insurance_Carrier__c = 'Harbor Claims Insurance';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '79'&& caseRec.Insurance_Carrier__c != null  && (caseRec.Insurance_Carrier__c.contains('Hudson') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';      caseRec.Insurance_Carrier__c = 'Hudson Excess Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '80' && caseRec.Insurance_Carrier__c != null  && (caseRec.Insurance_Carrier__c.contains('Hudson') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';     caseRec.Insurance_Carrier__c = 'Hudson Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '81' && caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Hudson') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.AccountID = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';   caseRec.Insurance_Carrier__c = 'Hudson Specialty Insurance Company';
                }
                System.debug('claim_number__c'+caseRec.claim_number__c);
                System.debug('myMap'+myMap);
                if(caseRec.claim_number__c != null   &&  ( caseRec.claim_number__c.startswithignorecase('SDA')   ||  caseRec.claim_number__c.startswithignorecase('VEL'))  ){                                                        
                    if(myMap.keySet().contains('Velocity Risk Claims LLC'))  {
                        caseRec.AccountId = myMap.get('Velocity Risk Claims LLC');
                        caseRec.Selected_Carrier_Filter__c = 'Velocity Risk Claims LLC';
                    }
                }
                
                
                if( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('velocity') ) {
                    if( myMap.containsKey('Velocity Risk Claims LLC') ) {
                        caseRec.AccountId = myMap.get('Velocity Risk Claims LLC'); 
                        caseRec.Selected_Carrier_Filter__c = 'Velocity Risk Claims LLC';
                    }
                }
                
                if(  ( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('Centauri Insurance') ) 
                   || ( caseRec.Claim_Number__c != null && caseRec.Claim_Number__c.startsWithIgnoreCase('M')   && (caseRec.Claim_Number__c.length() == 5 || caseRec.Claim_Number__c.length() == 6 ) )   ||
                   ( caseRec.Adjuster_Email__c != null && caseRec.Adjuster_Email__c.containsIgnoreCase('@auw.com') )  ) {
                       if( myMap.containsKey('Centauri Insurance') ) {
                           
                           caseRec.Selected_Carrier_Filter__c = 'Centauri Insurance';
                           caseRec.AccountId = myMap.get('Centauri Insurance'); 
                       }  
                   }
                
                   
                   if(  ( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('Frontline Insurance') ) 
                      ||  ( caseRec.Claim_Number__c != null && (  caseRec.Claim_Number__c.startsWithIgnoreCase('01') || caseRec.Claim_Number__c.startsWithIgnoreCase('05') ) && 
                           caseRec.Claim_Number__c.length() == 11  ) ) {
                               if( myMap.containsKey('Frontline Insurance') ) {
                                   caseRec.AccountId = myMap.get('Frontline Insurance');      caseRec.Selected_Carrier_Filter__c = 'Frontline Insurance';     caseRec.Insurance_Carrier__c = 'Frontline Insurance';
                                   String FrontlineContactId = label.Frontline_Contact;
                                   caseRec.ContactId = FrontlineContactId;
                               } 
                           }
                   
                   if( caseRec.Claim_Number__c != null &&  caseRec.Claim_Number__c.isNumeric() &&  caseRec.Claim_Number__c.startswithignorecase('010') && caseRec.Claim_Number__c.length() == 11 && caseRec.AccountId == null ) {
                       if( myMap.containsKey('Frontline Insurance') ) { 
                           caseRec.AccountId = myMap.get('Frontline Insurance'); 
                       }  
                   }
                   if( caseRec.Claim_Number__c!= null && caseRec.Claim_Number__c.contains('-') ) {
                    list<String> claimNumbers = caseRec.Claim_Number__c.split('-');
                    if( claimNumbers != null && claimNumbers.size() == 2 && claimNumbers[0] != null && claimNumbers[1] != null
                       && claimNumbers[0].length() == 12 && claimNumbers[1].length() == 6 && claimNumbers[0].isNumeric()  && claimNumbers[1].isNumeric()) {
                        if( myMap.containsKey('Plymouth Rock') ) {
                           caseRec.AccountId = myMap.get('Plymouth Rock'); 
                       }
                    }
                }
                
                //Westfield
                if( caseRec.Claim__c != null &&  caseRec.Claim__c.isNumeric() &&  caseRec.Claim__c.startswithignorecase('000') && caseRec.Claim__c.length() == 10 ) {
                  if( myMap.containsKey('Westfield') ) {
                           caseRec.AccountId = myMap.get('Westfield');         caseRec.Selected_Carrier_Filter__c = 'Westfield';
                       }  
                }
                   
                integer year =  Date.Today().Year();
                string s1=string.valueof(year).right(2);
                Integer Year2= Integer.valueof(s1);
                if(caseRec.Claim__c != null &&  caseRec.Claim__c.startswithignorecase(year2+'PR') && caseRec.Claim__c.length() == 15){
                    if( myMap.containsKey('Branch Insurance') ) {       caseRec.AccountId = myMap.get('Branch Insurance');        caseRec.Selected_Carrier_Filter__c = 'Branch Insurance';
                    }
                }
                
                if(caseRec.Claim__c != null &&  caseRec.Claim__c.startswithignorecase('55') && caseRec.Claim__c.length() == 12){
                    if( myMap.containsKey('Mutual Of Enumclaw') ) {      caseRec.AccountId = myMap.get('Mutual Of Enumclaw');         caseRec.Selected_Carrier_Filter__c = 'Mutual Of Enumclaw';
                    }
                }
                
                if(caseRec.Claim__c != null &&  caseRec.Claim__c.startswithignorecase('CLM-') && caseRec.Claim__c.length() == 12){
                    if( myMap.containsKey('Berkley One') ) {         caseRec.AccountId = myMap.get('Berkley One');       caseRec.Selected_Carrier_Filter__c = 'Berkley One';
                    }
                }
                
                   
               }
            
            
        }
       /*   System.debug('newList size ' + newList.size());
for(Case caseRec : newList) {
if(caseRec.claim_number__c != null && caseRec.claim_number__c.startswithignorecase('C')){
system.debug('caseRecAddAccountEngineering ' +caseRec);
caseToUpdate.put(caseRec,'American Integrity Insurance Co');
system.debug('caseToUpdatesize ' + caseToUpdate.size());
}
if(caseRec.claim_number__c != null   && (caseRec.claim_number__c.isNumeric() && (caseRec.claim_number__c.length() <= 5 && caseRec.claim_number__c.startswithignorecase('4') 
|| (caseRec.claim_number__c.length() == 8 && caseRec.claim_number__c.startswithignorecase('100'))                             ) 
)){
caseToUpdate.put(caseRec,'Safepoint Insurance Company');
}
if(caseRec.claim_number__c != null  && (caseRec.claim_number__c.startswithignorecase('M') 
|| caseRec.claim_number__c.startswithignorecase('W') 
|| (caseRec.claim_number__c.startswithignorecase('H') &&  caseRec.claim_number__c.length() > 11)
|| (caseRec.claim_number__c.isNumeric() && caseRec.claim_number__c.length() <= 5 && !caseRec.claim_number__c.startswithignorecase('4'))
)){
caseToUpdate.put(caseRec,'Maison Insurance Company');  
if(caseRec.Request_Contractor_Ninja_Form__c == True){
caseRec.Delete_Xact_Ninja_Form__c = True;
}
}
if(caseRec.claim_number__c != null  && (caseRec.claim_number__c.startswithignorecase('S') || caseRec.claim_number__c.containsIgnoreCase('SWYC'))){
caseToUpdate.put(caseRec,'Swyfft');  
if(caseRec.Request_Contractor_Ninja_Form__c == True){
caseRec.Delete_Xact_Ninja_Form__c = True;
}
}
if(caseRec.claim_number__c != null  && caseRec.claim_number__c.startswithignorecase('O')){
caseToUpdate.put(caseRec,'Olympus Insurance Company');   
if(caseRec.Request_Contractor_Ninja_Form__c == True){
caseRec.Delete_Xact_Ninja_Form__c = True;
}
}
if(caseRec.claim_number__c != null  && caseRec.claim_number__c.startswithignorecase('HO') && caseRec.claim_number__c.length() <= 11){
caseToUpdate.put(caseRec,'Openly');      
}


}
system.debug('caseToUpdatesize ' + caseToUpdate.values());
system.debug('caseToUpdatesize ' + caseToUpdate.size() + caseToUpdate.keyset() + caseToUpdate.values());
//map account
if(caseToUpdate.size() > 0){
Map<String, Account> myMap = new Map<String, Account>();
List<Account> aid = [Select id, name From Account Where Name Like :caseToUpdate.values()];   
if(aid.size() > 0){         
for(account a : aid){
myMap.put(a.name, a);
}
}


for(Case c : caseToUpdate.keyset()){
String accountName = caseToUpdate.get(c);
if(myMap.get(accountName) != null){          
c.AccountId = myMap.get(accountName).id; 
c.Selected_Carrier_Filter__c = accountName;
}         
}
}
        */
    }

    // Delete Olympus, Maison, Swyfft, and American Integrity Claims if they come from the ninja form
    private static void deleteXactandSwyfftClaims(List<Case> newList) {
        List<Case> deleteXactSwyfftClaims = new List<Case>();
        for(Case caseRec : newList) {
            if(caseRec.recordtypeid == mrnRecordTypeId  && caseRec.Request_Contractor_Ninja_Form__c == True){                         
                //American Integrity
                if(caseRec.claim__c != null && caseRec.Claim__c.startswithignorecase('C')){
                    deleteXactSwyfftClaims.add(caseRec);
                }
                //Maison
                if(caseRec.claim__c != null && (caseRec.Claim__c.startswithignorecase('M') 
                                                || caseRec.Claim__c.startswithignorecase('W') 
                                                || (caseRec.Claim__c.startswithignorecase('H') &&  caseRec.Claim__c.length() > 11)
                                                || (caseRec.Claim__c.isNumeric() && caseRec.Claim__c.length() <= 5 && !caseRec.Claim__c.startswithignorecase('4'))
                                               )){
                                                   deleteXactSwyfftClaims.add(caseRec);  
                                               }
                //Swyfft
                if(caseRec.claim__c != null && (caseRec.Claim__c.startswithignorecase('S') || caseRec.Claim__c.containsIgnoreCase('SWYC'))){
                    deleteXactSwyfftClaims.add(caseRec);    
                }
                //Olympus
                if(caseRec.claim__c != null && caseRec.Claim__c.startswithignorecase('O')){
                    deleteXactSwyfftClaims.add(caseRec);   
                }
            }
        }
        
        if(deleteXactSwyfftClaims.size() > 0){
            List<Case> listCaseToDelete = [Select Id from case where id in:deleteXactSwyfftClaims];
            delete listCaseToDelete;
        }
    }
    
    
    //Create notes from list view with this automation
    public static void createNoteFromListView(List<Case> newList, Map<Id, Case> oldMap) {
        List<contentnote> noteCreationList = new List<contentnote>();
        List<contentdocumentlink> noteLink = new List<contentdocumentlink>();        
        for(Case caseRec : newList) {  
            if( caseRec.note_ListView_creation__c != null && caseRec.note_ListView_creation__c != oldMap.get(caseRec.Id).note_ListView_creation__c) {
                ContentNote contentNote = new ContentNote();     contentNote.Title = 'Case Update';      contentNote.Content = Blob.valueOf(caseRec.note_ListView_creation__c);       insert contentNote;              
                ContentDocumentLink cdl = new ContentDocumentLink();   cdl.LinkedEntityId = caseRec.Id;  cdl.ContentDocumentId = contentNote.Id;  cdl.ShareType = 'V';     noteLink.add(cdl);
            }
        }
        StopTriggerRecursion.createNoteFromListView = false;
        insert noteLink;
    }
    
    
    
    //Update cases to closed if the invoice and bill is paid and prn job completed is set to true by the PM. Also, set task date for awaiting payment and ready to pay.
    private static void closePRNJobCompletedCases(List<Case> newList, Map<Id, Case> oldMap){
        for (Case c : newList){  
            if(c.recordtypeid == mrnRecordTypeId){     
                if(oldMap.get(c.Id).prn_job_completed__c != c.prn_job_completed__c && c.PRN_Job_Completed__c == True && c.Invoice_Roll_Up_Status__c == 'Paid' && c.Bill_Roll_Up_Paid__c == 'Paid'){
                    c.PRN_Claim_Status__c = 'Closed';
                    
                }
                if(c.prn_claim_status__c != null && oldMap.get(c.Id).prn_claim_status__c != c.prn_claim_status__c && (c.prn_claim_status__c == 'Awaiting Payment' || c.prn_claim_status__c == 'Ready to Pay')){
                    c.Task_Due_Date__c = date.today() + 15;
                }
            }
        }
        
    }
    
    //this is just a simple automation to update a field based off a workflow
    private static void workAuthStatusChange(List<Case> newList, Map<Id, Case> oldMap){
        for (Case c : newList){ 
            if(c.recordtypeid == mrnRecordTypeId){   
                if(oldMap.get(c.Id).work_auth_checkbox__c != c.work_auth_checkbox__c && c.work_auth_checkbox__c == True && c.prn_claim_status__c == 'Job Start Pending' && c.work_auth_automation__c == True){
                    c.PRN_Claim_Status__c = 'Estimate Approved';
                    
                }
                if(oldMap.get(c.Id).Invoice_Number_MFN__c != c.Invoice_Number_MFN__c && c.work_auth_checkbox__c == True && c.prn_claim_status__c == 'Estimate Approved' && c.work_auth_automation__c == True){
                    c.PRN_Claim_Status__c = 'Job Start Pending';
                    
                }
            }
        }
    }
    
    
    //this is the red flag check i was telling you about. when you use case milestone updates it's like a fake
    //update that does not register in triggers. so what we have to do is create a checkbox field and call a future
    //method to refresh the case so our email automation can read the changes and act accordingly
    private static void refreshMilestoneAutomation(List<Case> newList, Map<Id, Case> oldMap){
        Set<Id> idsForTestFieldUpdate = new Set<Id>();
        Set<Id> backidsForTestFieldUpdate = new Set<Id>();
        Set<Id> backidsForTestFieldUpdateReport = new Set<Id>();
        Set<Id> backidsForTestFieldUpdateInspection = new Set<Id>();
        
        for (Case c: newList){
            if (c.red_flag_automation_check__c == true && (oldMap == null || oldMap.get(c.Id).red_flag_automation_check__c == false)) {
                idsForTestFieldUpdate.add(c.Id);
            }
            if (c.date_and_time_engineer_accepted__c < Datetime.now() && c.date_and_time_engineer_accepted__c != null && (oldMap == null || oldMap.get(c.Id).date_and_time_engineer_accepted__c != c.date_and_time_engineer_accepted__c)) {
                backidsForTestFieldUpdate.add(c.id);
            }
            if (c.date_and_time_report_received__c < Datetime.now() && c.date_and_time_report_received__c != null && (oldMap == null || oldMap.get(c.Id).date_and_time_report_received__c != c.date_and_time_report_received__c)) {
                backidsForTestFieldUpdateReport.add(c.id);
            }
            if (c.date_and_time_of_inspection__c < Datetime.now() && c.date_and_time_of_inspection__c != null && (oldMap == null || oldMap.get(c.Id).date_and_time_of_inspection__c != c.date_and_time_of_inspection__c)) {
                backidsForTestFieldUpdateInspection.add(c.id);
            }
        }
        if (idsForTestFieldUpdate.Size() > 0 && !System.IsFuture() && !System.isBatch()){
            // fire future context handler to update these cases and set FirePB__c to true, to get the PB to fire
            // (note this is being done as a workaround to get a PB to fire after an entitlement field update on a case)
            updateTestField(idsForTestFieldUpdate); 
        }
        if (backidsForTestFieldUpdate.Size() > 0  && !System.isBatch()  && !System.isFuture()){
            // fire future context handler to update these cases and set FirePB__c to true, to get the PB to fire
            // (note this is being done as a workaround to get a PB to fire after an entitlement field update on a case)
            backDateTestFieldUpdate(backidsForTestFieldUpdate, 'Inspection');
        }    
        
        if (backidsForTestFieldUpdateReport.Size() > 0  && !System.isBatch()  && !System.isFuture()){
            // fire future context handler to update these cases and set FirePB__c to true, to get the PB to fire
            // (note this is being done as a workaround to get a PB to fire after an entitlement field update on a case)
            backDateTestFieldUpdate(backidsForTestFieldUpdateReport, 'Invoice');                     
        }   
        if (backidsForTestFieldUpdateInspection.Size() > 0  && !System.isBatch()  && !System.isFuture()){
            // fire future context handler to update these cases and set FirePB__c to true, to get the PB to fire
            // (note this is being done as a workaround to get a PB to fire after an entitlement field update on a case)
            backDateTestFieldUpdate(backidsForTestFieldUpdateInspection, 'no report');                     
        }   
    }
    
    // Future context method to get PB to fire via setting FirePB__c to true
    // (Note this is being done as a workaround to get a PB to fire after an entitlement field update on a case)
    @future
    public static void updateTestField(Set<Id> caseIds) {
        List<Case> casesForUpdate = new List<Case>();
        Set<string> caseIdSet = new set<string>();
        for (Id caseId : caseIds) {
            casesForUpdate.add(new Case(Id = caseId, red_flag_automation_check__c = true));
            caseIdSet.add(caseId);
        }
        update casesForUpdate;
        
        //method will be used to update the eng rec milestone fields.
        SyncCaseToEngineering.updateMilestonesField(caseIdSet);
    }
    // this is the future call for when we backdate milestone fields. for example if a milestone triggers
    // when date and time assigned to engineer is 1 day past due and I enter a date 4 days before it should already
    // get triggered, without these methods it would just start the clock. With these methods we backdate the milestone
    // to automatically get triggered
    @future
    private static void backDateTestFieldUpdate(Set <ID> casesID, String fieldName){
        List<Case> casesForUpdate = [Select ID, date_and_time_engineer_accepted__c, date_and_time_report_received__c, date_and_time_of_inspection__c From Case Where ID IN :casesID];
        List<CaseMilestone> UpdateMilestones = new List<CaseMilestone>();
        
        Set<string> caseIdSet = new set<string>();
        
        String queryName;
        if(fieldName == 'Inspection'){queryName = 'Red Flag Inspection Not Set'; }
        else if(fieldName == 'Invoice'){queryName = 'Red Flag Invoice Not Received';}
        else if(fieldName == 'no report'){queryName = 'Red flag no report received';}
        // INEFFICIENT CODE CHANGES FOR OPTIMIZATION - Query was written inside the loop.
        MilestoneType mt = [SELECT Id, Name FROM MilestoneType WHERE Name = :queryName];
        Set<Id> CaseUniqueIdSet = new Set<Id>();
        for (Case c : casesForUpdate){
            CaseUniqueIdSet.add(c.Id);
        }
        Map<Id,CaseMilestone> CaseIdvsMileStoneMap = new Map<Id,CaseMilestone>();
        List<CaseMilestone> B = [SELECT Id, Startdate, MilestoneTypeID,CaseID
                                 FROM CaseMilestone WHERE  CaseID IN :CaseUniqueIdSet AND MilestoneTypeId = :mt.id];
        if(B!= null && B.size() > 0){
            for(CaseMilestone each : B){
                if(String.isNotEmpty(each.CaseID)){
                    CaseIdvsMileStoneMap.put(each.CaseID,each);
                }
            }
        }
        
        for (Case c : casesForUpdate){
            caseIdSet.add(c.Id); 
            if (CaseIdvsMileStoneMap.containskey(c.Id)){ 
                if(fieldName == 'Inspection'){
                    CaseIdvsMileStoneMap.get(c.Id).StartDate = c.date_and_time_engineer_accepted__c;}
                if(fieldName == 'no report'){
                    CaseIdvsMileStoneMap.get(c.Id).StartDate = c.date_and_time_of_inspection__c;}
                if(fieldName == 'Invoice'){
                    CaseIdvsMileStoneMap.get(c.Id).StartDate = c.date_and_time_report_received__c;}
                UpdateMilestones.add(CaseIdvsMileStoneMap.get(c.Id));
            }
            
        }
        //INEFFICIENT CODE CHANGES FOR OPTIMIZATION - DML and function call was inside the loop
        update casesForUpdate; 
        update UpdateMilestones; 
        //method will be used to update the eng rec milestone fields.
        SyncCaseToEngineering.updateMilestonesField(caseIdSet);
    }
    
    // this is a method to populate a text field with the account name so we can use it as a filter on a restricted 
    // lookup filter so only engineering firms that are approved for the accounts can be selected
    private static void associateAccountNameEngineeringFilter(List<Case> newList, Map<Id, Case> oldMap){
        for(Case c : newList){
            if(oldmap != null && c.RecordTypeId == engRecordTypeId  && c.Account_Name__c != oldMap.get(c.id).account_name__c){                 
                c.Selected_Carrier_Filter__c = c.Account_Name__c;             
                if(c.Account_Name__c == 'Harbor Claims Insurance' && c.Claim_Number__c.substring(0,2) == '44'){
                    c.Selected_Carrier_Filter__c = 'Harbor Claims 44 Insurance';                  
                } 
            }
            
        }
    }
    //another automapping account method
    /*
private static void associateHarborClaimToCarrier(List<Case> caseList){
Map<Case,String> caseToUpdateHarbor = new Map<Case,String>();  
for(Case c : caseList){
if(c.RecordTypeId == engRecordTypeId && c.Insurance_Carrier__c != null){
if(c.Claim_Number__c.substring(0,1) == '1' && c.Insurance_Carrier__c.contains('Coastal Insurance')){ 
c.Insurance_Carrier__c = 'US Coastal Insurance Company';
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
}
else if(c.Claim_Number__c.substring(0,2) == '11' && (c.Insurance_Carrier__c.contains('Coastal') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'US Coastal Property and Casualty Insurance Company';
}
else if(c.Claim_Number__c.substring(0,2) == '20' && c.Insurance_Carrier__c.contains('Harbor')){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Safe Harbor Insurance Company';
}
else if(c.Claim_Number__c.substring(0,2) == '30' && (c.Insurance_Carrier__c.contains('Spinnaker') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Spinnaker Insurance Company';
}
else if(c.Claim_Number__c.substring(0,2) == '35' && (c.Insurance_Carrier__c.contains('Palomar') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Palomar Specialty Insurance Company';
}
else if(c.Claim_Number__c.substring(0,2) == '40' && (c.Insurance_Carrier__c.contains('Rockingham') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Rockingham Casualty Company';
}
else if(c.Claim_Number__c.substring(0,2) == '42' && (c.Insurance_Carrier__c.contains('National') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'National Fire & Marine';
}
else if(c.Claim_Number__c.substring(0,2) == '44' && c.Insurance_Carrier__c.contains('Harbor')){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Harbor Claims Insurance';
}
else if(c.Claim_Number__c.substring(0,2) == '79' && (c.Insurance_Carrier__c.contains('Hudson') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Hudson Excess Insurance Company';
}
else if(c.Claim_Number__c.substring(0,2) == '80' && (c.Insurance_Carrier__c.contains('Hudson') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Hudson Insurance Company';
}
else if(c.Claim_Number__c.substring(0,2) == '81' && (c.Insurance_Carrier__c.contains('Hudson') || c.Insurance_Carrier__c.contains('Harbor'))){
caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
c.Insurance_Carrier__c = 'Hudson Specialty Insurance Company';
}
}
}
if(caseToUpdateHarbor.size() > 0){
Map<String, Account> myMap = new Map<String, Account>();
List<Account> aid = [Select id, name From Account Where Name Like :caseToUpdateHarbor.values()];  
system.debug('aid' + aid);
if(aid.size() > 0){         
for(account a : aid){
myMap.put(a.name, a);
}
}

for(Case c : caseToUpdateHarbor.keyset()){
String accountName = caseToUpdateHarbor.get(c);
if(myMap.get(accountName) != null){          
c.AccountId = myMap.get(accountName).id;                                    
if(c.Claim_Number__c.substring(0,2) == '44'){
c.Selected_Carrier_Filter__c = 'Harbor Claims 44 Insurance';                  
} else{
c.selected_carrier_filter__c = accountName;
}                
}
}
}
}

*/
    public static void updateVendorId(list<Case> Cases){
        list<Case> casesToUpated = new list<Case>();
        for(Case cs:Cases){
            
            if(cs.Vendor_Access_Encrypted_Id__c == null && cs.Id != null)
            {
                Id caseId = cs.Id;
                cs.Vendor_Access_Encrypted_Id__c = MyEncodingUtil.encodeString(caseId);
            }
        }
    }
    
    public static void verifyCDSFieldsOnUpdate(Map<Id,Case> oldMap ,Map<Id,Case> newMap)
    {
        Map<String,String> docsMap = new Map<String,String>();
        Map<String,String> notesMap = new Map<String,String>();
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        boolean isAPICalled = false;
        if(newMap.keySet().size()>0)
        {
            Case cs = newMap.values()[0];
            Case oldCase = oldMap.values()[0];
            Id recordtypeId = cs.RecordTypeId;
            String vendorId = '';
            String serviceProvider = '';
            String claim = cs.Claim__c;
            String caseId = cs.id;
            if(cs.Service_Provider_Name__c !=null)
            {
                serviceProvider = cs.Service_Provider_Name__c;
                serviceProvider = CDSServiceHelper.htmlEncode(cs.Service_Provider_Name__c);
            }
            if(cs.mfn__c != null && cs.MFN__c.contains('-'))
            {
                list<String> assignIds = cs.MFN__c.split('-');
                vendorId = assignIds[1];
            }
            if(recordtypeId == mrnRecordTypeId )
            {
                claim = cs.Claim__c;
            }
            else
            {
                claim = cs.Claim_Number__c;
            }
            System.debug('claim'+claim);
            if(cs.Account_Name__c == 'Southern Fidelity Insurance' && oldCase.MFN__c ==null && cs.MFN__c != null && cs.Underwriting_Company__c != null)
            {
                if(cs.Date_and_Time_Vendor_Accepted__c !=  null )
                {
                    String fileName = 'Accepted - '+serviceProvider+'.pdf';
                    String pdfString = 'Claim was accepted by '+cs.Service_Provider_Name__c+' at '+String.valueOf(cs.Date_and_Time_Vendor_Accepted__c);
                    String chatterPost = 'PRN Accepted Claim '+claim+' on '+String.valueOf(cs.Date_and_Time_Vendor_Accepted__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Initial_Contact_Date__c  !=  null)
                {
                    String fileName = 'customer contacted - '+serviceProvider+'.pdf';
                    String pdfString = 'customer was contacted at '+String.valueOf(cs.Initial_Contact_Date__c);
                    String chatterPost = 'PRN customer contacted Claim '+claim+' on '+String.valueOf(cs.Initial_Contact_Date__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Date_and_Time_of_Inspection__c  !=  null )
                {
                    String fileName = 'Inspection Set - '+serviceProvider+'.pdf';
                    String pdfString = ' Inspection planned at '+String.valueOf(cs.Date_and_Time_of_Inspection__c);
                    String chatterPost = 'PRN Inspection Claim '+claim+' on '+String.valueOf(cs.Date_and_Time_of_Inspection__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Date_Inspected__c  !=  null  )
                {
                    String fileName = 'Inspection Completed - '+serviceProvider+'.pdf';
                    String pdfString = 'Inspection completed at '+String.valueOf(cs.Date_Inspected__c);
                    String chatterPost = 'PRN Inspection completed Claim '+claim+' on '+String.valueOf(cs.Date_Inspected__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Planned_Inspection_Date__c  !=  null  )
                {
                    String fileName = 'Planned Inspection Date - '+serviceProvider+'.pdf';
                    String pdfString = '';
                    if(oldCase.Planned_Inspection_Date__c == null)
                    {
                        pdfString = 'Planned Inspection date has been set for '+String.valueOf(cs.Planned_Inspection_Date__c);
                    }
                    else
                    {
                        pdfString = 'Planned Inspection date has been changed from '+String.valueOf(oldCase.Planned_Inspection_Date__c)+' to '+String.valueOf(cs.Planned_Inspection_Date__c)+' because of '+cs.Date_and_Time_Inspection_Changed_Reason__c;
                    }
                    String chatterPost = 'PRN Planned Inspection date Claim '+claim+' on '+String.valueOf(cs.Planned_Inspection_Date__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                } 
            }
            else if(cs.Account_Name__c == 'Southern Fidelity Insurance' && cs.MFN__c != null && cs.Underwriting_Company__c != null)
            {
                if(cs.Date_and_Time_Vendor_Accepted__c !=  oldCase.Date_and_Time_Vendor_Accepted__c )
                {
                    String fileName = 'Accepted - '+serviceProvider+'.pdf';
                    String pdfString = 'Claim was accepted by '+cs.Service_Provider_Name__c+' at '+String.valueOf(cs.Date_and_Time_Vendor_Accepted__c);
                    String chatterPost = 'PRN Accepted Claim '+claim+' on '+String.valueOf(cs.Date_and_Time_Vendor_Accepted__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Initial_Contact_Date__c  !=  oldCase.Initial_Contact_Date__c)
                {
                    String fileName = 'customer contacted - '+serviceProvider+'.pdf';
                    String pdfString = 'customer was contacted at '+String.valueOf(cs.Initial_Contact_Date__c);
                    String chatterPost = 'PRN customer contacted Claim '+claim+' on '+String.valueOf(cs.Initial_Contact_Date__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Date_and_Time_of_Inspection__c  !=  oldCase.Date_and_Time_of_Inspection__c )
                {
                    String fileName = 'Inspection Set - '+serviceProvider+'.pdf';
                    String pdfString = ' Inspection planned at '+String.valueOf(cs.Date_and_Time_of_Inspection__c);
                    String chatterPost = 'PRN Inspection Claim '+claim+' on '+String.valueOf(cs.Date_and_Time_of_Inspection__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Date_Inspected__c  !=  oldCase.Date_Inspected__c  )
                {
                    String fileName = 'Inspection Completed - '+serviceProvider+'.pdf';
                    String pdfString = 'Inspection completed at '+String.valueOf(cs.Date_Inspected__c);
                    String chatterPost = 'PRN Inspection completed Claim '+claim+' on '+String.valueOf(cs.Date_Inspected__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                }
                if(cs.Planned_Inspection_Date__c  !=  oldCase.Planned_Inspection_Date__c  )
                {
                    String fileName = 'Planned Inspection Date - '+serviceProvider+'.pdf';
                    String pdfString = '';
                    if(oldCase.Planned_Inspection_Date__c == null)
                    {
                        pdfString = 'Planned Inspection date has been set for '+String.valueOf(cs.Planned_Inspection_Date__c);
                    }
                    else
                    {
                        pdfString = 'Planned Inspection date has been changed from '+String.valueOf(oldCase.Planned_Inspection_Date__c)+' to '+String.valueOf(cs.Planned_Inspection_Date__c)+' because of '+cs.Date_and_Time_Inspection_Changed_Reason__c;
                    }
                    String chatterPost = 'PRN Planned Inspection date Claim '+claim+' on '+String.valueOf(cs.Planned_Inspection_Date__c)+' Acknowledgement Sent';
                    System.debug('pdfString'+pdfString);
                    pdfString = EncodingUtil.base64Encode(Blob.valueOf(pdfString));
                    docsMap.put(fileName,pdfString);
                    notesMap.put(fileName,chatterPost);
                    isAPICalled = true;
                } 
            }
            
            if(isAPICalled) 
            {
                StopTriggerRecursion.firstcall = false;  
                String jsonMap = JSON.serialize( docsMap );
                String jsonnotesMap = JSON.serialize( notesMap );
                System.debug('jsonMap'+jsonMap);
                System.debug('jsonnotesMap'+jsonnotesMap);
                if( !System.isFuture() )
                {
                    CDSWebService.uploadAcknowledgmentDocumentCallout(jsonMap,jsonnotesMap,claim,vendorId,cs.Underwriting_Company__c,caseId, cs.Claim_Job_type__c );
                }
                
            }
        }
        
    }
    
    public static void checkforPRNJOBCompleted(List<Case> newList, Map<Id, Case> oldMap)
    {
        if( StopTriggerRecursion.checkforPRNJobCompleted )
        {
            list<String>  CaseIds = new list<String>();
            for(Case  cas : newList  )
            {
                Case oldCase = oldMap.get(cas.Id);
                if( oldCase.PRN_Job_Completed__c == false &&  cas.PRN_Job_Completed__c == true )
                {
                    CaseIds.add( cas.Id );
                }
            }
            
            if(CaseIds.size()>0) 
            {
                StopTriggerRecursion.checkforPRNJobCompleted = false;
                list<Invoices__c> invoices = [SELECT Id, Name, PRN_Job_Completed__c, Case__c FROM Invoices__c WHERE Case__c in :CaseIds];
                if(invoices.size()>0)
                {
                    for(Invoices__c invoice:invoices)   {  invoice.PRN_Job_Completed__c = true; }  update invoices;
                }
            }
            
        }
    }
    
    public static void checkforDateFields(List<Case> newList, Map<Id, Case> oldMap)
    {
        System.debug('checkforDateFields');
        if( oldMap != null ) {
            if( newList.size() > 0 ) {
                String vendorId = '';
                Case cs = newList[0];
                Case oldCase = oldMap.get( cs.Id );
                if( cs.mfn__c != null && cs.MFN__c.contains('-') &&  cs.RecordTypeId == mrnRecordTypeId && cs.Case_Origins__c!= null && cs.Case_Origins__c.containsIgnoreCase('CDS')  ) {
                    list<String> assignIds = cs.MFN__c.split('-');
                    vendorId = assignIds[1];
                    if( vendorId != null && vendorId.isNumeric() && cs.Date_and_Time_of_Inspection__c != null &&  cs.Date_and_Time_of_Inspection__c != oldCase.Date_and_Time_of_Inspection__c )   {
                        
                        CDSWebService.UpdateClaimDates dates = new CDSWebService.UpdateClaimDates();
                        dates.ClaimNumber = cs.Claim__c ;
                        dates.AssignmentId = Integer.valueOf(vendorId)  ;
                        dates.ProgressDateType = 'VendorInspectionDate';
                        dates.Progress_Date =  String.valueOf(cs.Date_and_Time_of_Inspection__c);
                        String UpdateClaimDates = JSON.serialize(dates);
                        System.debug('UpdateClaimDates'+UpdateClaimDates);
                        CDSWebService.updateClaimToCDS(UpdateClaimDates);
                    }
                    if(  vendorId != null &&  vendorId.isNumeric() && cs.Initial_Contact_Date__c != null &&  cs.Initial_Contact_Date__c  != oldCase.Initial_Contact_Date__c  )   {
                        
                        CDSWebService.UpdateClaimDates dates = new CDSWebService.UpdateClaimDates();   dates.ClaimNumber = cs.Claim__c ;
                        dates.AssignmentId = Integer.valueOf(vendorId)  ;  dates.ProgressDateType = 'VendorFirstContactDate';
                        dates.Progress_Date = String.valueOf(cs.Initial_Contact_Date__c) ;  String UpdateClaimDates = JSON.serialize(dates);
                        CDSWebService.updateClaimToCDS(UpdateClaimDates);
                    }
                    System.debug('');
                    if(  vendorId != null &&  vendorId.isNumeric() && cs.PRN_Job_Completed_Date__c != null &&  cs.PRN_Job_Completed_Date__c  != oldCase.PRN_Job_Completed_Date__c  && cs.Claim_Job_type__c == 'Managed Repair' )   {
                        
                        CDSWebService.UpdateClaimDates dates = new CDSWebService.UpdateClaimDates();
                        dates.ClaimNumber = cs.Claim__c ;  dates.AssignmentId = Integer.valueOf(vendorId)  ;  dates.ProgressDateType = 'VendorRepairProgramJobCompletedDate';
                        dates.Progress_Date = String.valueOf(cs.PRN_Job_Completed_Date__c) ; String UpdateClaimDates = JSON.serialize(dates);   CDSWebService.updateClaimToCDS(UpdateClaimDates);
                    }
                }
            } 
        }
        else {
            if( newList.size() > 0 ) {
                String vendorId = '';
                Case cs = newList[0];
                if( cs.mfn__c != null && cs.MFN__c.contains('-') &&  cs.RecordTypeId == mrnRecordTypeId &&  cs.Case_Origins__c!= null && cs.Case_Origins__c.containsIgnoreCase('CDS')  ) {
                    list<String> assignIds = cs.MFN__c.split('-');
                    vendorId = assignIds[1];
                    if( vendorId != null &&  vendorId.isNumeric() &&  cs.Date_and_Time_of_Inspection__c != null )   {
                        
                        CDSWebService.UpdateClaimDates dates = new CDSWebService.UpdateClaimDates();
                        dates.ClaimNumber = cs.Claim__c ;
                        dates.AssignmentId = Integer.valueOf(vendorId)  ;
                        dates.ProgressDateType = 'VendorInspectionDate';
                        dates.Progress_Date =  String.valueOf(cs.Date_and_Time_of_Inspection__c);
                        String UpdateClaimDates = JSON.serialize(dates);
                        CDSWebService.updateClaimToCDS(UpdateClaimDates);
                        
                        
                    }
                    if( vendorId != null &&  vendorId.isNumeric() &&  cs.Initial_Contact_Date__c != null  )   {
                        
                        CDSWebService.UpdateClaimDates dates = new CDSWebService.UpdateClaimDates();
                        dates.ClaimNumber = cs.Claim__c ;
                        dates.AssignmentId = Integer.valueOf(vendorId)  ;
                        dates.ProgressDateType = 'VendorFirstContactDate';
                        dates.Progress_Date = String.valueOf(cs.Initial_Contact_Date__c) ;
                        String UpdateClaimDates = JSON.serialize(dates);
                        CDSWebService.updateClaimToCDS(UpdateClaimDates);
                        
                    }
                    if(  vendorId != null &&  vendorId.isNumeric() && cs.PRN_Job_Completed_Date__c != null  && cs.Claim_Job_type__c == 'Managed Repair' )   {
                        
                        CDSWebService.UpdateClaimDates dates = new CDSWebService.UpdateClaimDates();
                        dates.ClaimNumber = cs.Claim__c ;  dates.AssignmentId = Integer.valueOf(vendorId)  ;   dates.ProgressDateType = 'VendorRepairProgramJobCompletedDate';
                        dates.Progress_Date = String.valueOf(cs.PRN_Job_Completed_Date__c) ; String UpdateClaimDates = JSON.serialize(dates);   CDSWebService.updateClaimToCDS(UpdateClaimDates);
                    }
                }
                
                
            }
        }
    }
    
    public static void updateProgramManager(List<Case> newList)  {  
        
        
        Map<Id ,Account> mapOfAccounts = new Map<Id ,Account>();
        list<Account> accs = [Select id, name, Account_type__c,Program_Manager_Owner__c,Program_Manager_Owner__r.Name  From Account WHERE Account_Type__c='Carrier'];
        for(Account acc:accs)
        {
            mapOfAccounts.put( acc.Id , acc );
        }
        
        System.debug('mapOfAccounts=>'+mapOfAccounts);  
        for(Case  cs : newList) {   
            if(cs.recordtypeid == engRecordTypeID   && (cs.CAT_Code__c == null || cs.CAT_Code__c == '')  ) {    
                System.debug('AccountId=>'+cs.AccountId);   
                if( cs.AccountId != null && mapOfAccounts.ContainsKey( cs.AccountId ) ) {
                    Account acc = mapOfAccounts.get( cs.AccountId );
                    System.debug('acc=>'+acc);
                    if( acc.Program_Manager_Owner__c != null ) {
                        cs.Program_Manager__c = acc.Program_Manager_Owner__r.Name;
                    }
                    
                    
                }
            }   
            
            
        }   
        
    }   
    
    public static void updateProgramManagerOnUpdate(List<Case> newList, Map<Id, Case> oldMap)
    {
       List<Case> casestoUpdate =  new List<Case>();
        for(Case cs :newList )
        {
            Case oldCase =  oldMap.get(cs.Id);
            if( cs.AccountId != null && cs.AccountId != oldCase.AccountId  && (cs.CAT_Code__c == null || cs.CAT_Code__c == '') )
            {
                casestoUpdate.add(cs);
            }
        }
        if( casestoUpdate.size() > 0 )
        {
            updateProgramManagerOnCase(casestoUpdate);
        }
        
    }
    
    public static void updateProgramManagerOnCase(List<Case> newList) 
    {
        list<Case> AleCases = new list<Case>();
        list<Case> AleMRNCases = new list<Case>();
        list<Case> AleEnggCases = new list<Case>();
        list<Case> OtherCases = new list<Case>();
        list<Case> OtherMRNCases = new list<Case>();
        list<Case> OtherEnggCases = new list<Case>();
        
        for( Case cs :  newList )
        {
            if( cs.RecordTypeId == mrnRecordTypeId   &&  (cs.Claim_Job_type__c == 'Ladder Assist' || cs.Claim_Job_type__c == 'EMS Board/Tarp') ) {
                //cs.Program_Manager__c = 'Katie Hamlin'; //56525
            }
            else if( cs.RecordTypeId == mrnRecordTypeId   && (cs.CAT_Code__c == null || cs.CAT_Code__c == ''))
            {
                if( cs.Claim_Job_type__c != null &&  cs.Claim_Job_type__c == 'ALE' )
                {
                    AleMRNCases.add(cs);
                }
                else
                {
                    OtherMRNCases.add(cs);
                }
            }
            else if(cs.CAT_Code__c == null || cs.CAT_Code__c == '')
            {
                OtherEnggCases.add(cs);
            }
            
        }
        
        
        
        if( AleMRNCases.size() > 0 )
        {
            updateProgramManagerOnALECase(AleMRNCases);
        }
        if( OtherMRNCases.size() > 0 )
        {
            updateProgramManagerOnOtherCase(OtherMRNCases);
        }
        
        
        if( OtherEnggCases.size() > 0 )
        {
            updateProgramManagerOnEnggCase(OtherEnggCases);
        }
        
    }
    
    public static void updateProgramManagerOnALECase(List<Case> AleCases) 
    {
        list<Case_MRN_Program_Manager_Setup__c> customSettings = [SELECT Id, Name, Assignment_Order__c, Completed__c, Current_Case_Count__c, Number_Of_Cases__c,
                                                                  Program_Manager__c, Account_Name__c,Claim_Job_Type__c FROM Case_MRN_Program_Manager_Setup__c 
                                                                  WHERE Claim_Job_Type__c='ALE' AND Deactivate__c  = false
                                                                  ORDER BY Assignment_Order__c ASC];
        if( customSettings.size() > 0 )
        {
            Case_MRN_Program_Manager_Setup__c customSetting = customSettings[0];
            String programManager = customSetting.Program_Manager__c; 
            for(Case  cs : AleCases)
            {
                cs.Program_Manager__c = programManager;
            }
            
        }
        
    }
    
    public static void updateProgramManagerOnOtherCase(List<Case> OtherCases) 
    {
        
        List<Id> accountIds = new List<Id>();
        List<String> claimList = new List<String>();
        Map<Id,String> mapOfAccounts = new Map<Id,String>();
        Map<String,Case> mapOfRelatedCases = new Map<String,Case>();
        
        for(Case   cs : OtherCases )    
        {   
            claimList.add(cs.Claim__c);
            if( cs.AccountId != null )  
            {   
                accountIds.add(cs.AccountId);   
            }   
        }
        
        List<Case> relatedCases = [Select Id, CaseNumber,Program_Manager__c,CreatedDate,Claim__c  From Case 
                                   WHERE Claim__c in :claimList AND prn_claim_status__c!='Closed'  ];
        for( Case cs :  relatedCases )
        {
            if( mapOfRelatedCases.containsKey(cs.Claim__c) )
            {
                Case tempCase = mapOfRelatedCases.get(cs.Claim__c);
                if( tempCase.CreatedDate < cs.CreatedDate   )
                {
                    mapOfRelatedCases.put(cs.Claim__c,cs);
                }
            }
            else
            {
                mapOfRelatedCases.put(cs.Claim__c,cs);
            }
        }
        
        
        List<Account> accounts = [Select Id, Name, Account_type__c From Account where Id in :accountIds  ];
        for(Account   acc : accounts ) 
        {
            mapOfAccounts.put(acc.Id,acc.Name);
        }
        if( accounts.size() > 0 )
        {
            System.debug('OtherCases=>'+OtherCases);    
            list<Case_MRN_Program_Manager_Setup__c> customSettings = [SELECT Id, Name, Assignment_Order__c, Completed__c, Current_Case_Count__c, Number_Of_Cases__c,
                                                                      Program_Manager__c, Account_Name__c,Claim_Job_Type__c FROM Case_MRN_Program_Manager_Setup__c
                                                                      WHERE Claim_Job_Type__c != 'ALE' AND Deactivate__c  = false
                                                                      ORDER BY Assignment_Order__c ASC];    
            
            Map<String,list<Case_MRN_Program_Manager_Setup__c>> mapOfSeetings = new Map<String,list<Case_MRN_Program_Manager_Setup__c>>();
            
            for(Case_MRN_Program_Manager_Setup__c  setting : customSettings) 
            {
                if( mapOfSeetings.containsKey(setting.Account_Name__c) )
                {
                    list<Case_MRN_Program_Manager_Setup__c> existing = mapOfSeetings.get(setting.Account_Name__c);
                    existing.add( setting );  mapOfSeetings.put(setting.Account_Name__c,existing);
                }
                else
                {
                    list<Case_MRN_Program_Manager_Setup__c> newSettingList = new list<Case_MRN_Program_Manager_Setup__c>();
                    newSettingList.add( setting );   mapOfSeetings.put(setting.Account_Name__c,newSettingList);
                }
            }
            
            for(Case  engg : OtherCases)
            {
                Boolean initiateAssignment = true;
                if( mapOfRelatedCases.containsKey(engg.Claim__c) )
                {
                    Case tempCase = mapOfRelatedCases.get(engg.Claim__c);
                    if( tempCase!=null && (tempCase.Program_Manager__c == 'Mandy Martin' ||  tempCase.Program_Manager__c == 'Samantha Hough'  ||  tempCase.Program_Manager__c == 'Danny Frazier' 
                                           ||  tempCase.Program_Manager__c == 'Abraham Buckner'  ||  tempCase.Program_Manager__c == 'Mark Herring')  )
                    {
                        initiateAssignment = false;
                    }
                }
                
                
                
                if(initiateAssignment )
                {
                    String accName =   mapOfAccounts.get( engg.AccountId );
                    if( mapOfSeetings.containsKey(accName) )
                    {
                        list<Case_MRN_Program_Manager_Setup__c> singleAccountCustomSetting = mapOfSeetings.get(accName);
                        for(Case_MRN_Program_Manager_Setup__c  customSetting: singleAccountCustomSetting) {
                            if( ! customSetting.Completed__c )  
                            {   
                                engg.Program_Manager__c =  customSetting.Program_Manager__c;    
                                if(  customSetting.Number_Of_Cases__c > 0 )
                                {
                                    customSetting.Current_Case_Count__c = customSetting.Current_Case_Count__c + 1;
                                    if( customSetting.Current_Case_Count__c == customSetting.Number_Of_Cases__c || customSetting.Current_Case_Count__c > customSetting.Number_Of_Cases__c )      {  
                                        customSetting.Completed__c = true;  
                                    }   
                                }
                                
                                
                                
                                System.debug('customSettings=>'+customSettings);    
                                singleAccountCustomSetting = refreshCustomSettings(singleAccountCustomSetting);
                                mapOfSeetings.put(accName,singleAccountCustomSetting);
                                System.debug('singleAccountCustomSetting=>'+singleAccountCustomSetting);    
                                break;  
                                
                            }   
                        }
                    }
                }
                
            }
            
            list<Case_MRN_Program_Manager_Setup__c> updateSetttings = new list<Case_MRN_Program_Manager_Setup__c>();
            for(String key :  mapOfSeetings.keySet() )
            {
                list<Case_MRN_Program_Manager_Setup__c> existing = mapOfSeetings.get(key);  updateSetttings.addAll(existing);
            }
            if( updateSetttings.size() > 0 )     {        update updateSetttings;
            }
            
            
        }
        
    }
    
    public static void updateProgramManagerOnEnggCase(List<Case> OtherCases) 
    {
        
        List<Id> accountIds = new List<Id>();
        Map<Id,String> mapOfAccounts = new Map<Id,String>();
        
        for(Case   cs : OtherCases )    
        {   
            if( cs.AccountId != null )  
            {   
                accountIds.add(cs.AccountId);   
            }   
        }
        
        
        
        List<Account> accounts = [Select Id, Name, Account_type__c From Account where Id in :accountIds  ];
        for(Account   acc : accounts ) 
        {
            mapOfAccounts.put(acc.Id,acc.Name);
        }
        if( accounts.size() > 0 )
        {
            System.debug('OtherCases=>'+OtherCases);    
            list<Case_Engineer_Program_Manager_Assignment__c> customSettings = [SELECT Id, Name, Account_Name__c, Assignment_Order__c, Completed__c, Current_Case_Count__c,
                                                                                Number_Of_Cases__c, Program_Manager__c 
                                                                                FROM Case_Engineer_Program_Manager_Assignment__c WHERE Deactivate__c  = false
                                                                                ORDER BY Assignment_Order__c ASC];  
            
            Map<String,list<Case_Engineer_Program_Manager_Assignment__c>> mapOfSeetings = new Map<String,list<Case_Engineer_Program_Manager_Assignment__c>>();
            
            for(Case_Engineer_Program_Manager_Assignment__c  setting : customSettings) 
            {
                if( mapOfSeetings.containsKey(setting.Account_Name__c) )
                {
                    list<Case_Engineer_Program_Manager_Assignment__c> existing = mapOfSeetings.get(setting.Account_Name__c);
                    existing.add( setting );
                    mapOfSeetings.put(setting.Account_Name__c,existing);
                }
                else
                {
                    list<Case_Engineer_Program_Manager_Assignment__c> newSettingList = new list<Case_Engineer_Program_Manager_Assignment__c>();
                    newSettingList.add( setting );
                    mapOfSeetings.put(setting.Account_Name__c,newSettingList);
                }
            }
            
            for(Case  engg : OtherCases)
            {
                
                String accName =   mapOfAccounts.get( engg.AccountId );
                if( mapOfSeetings.containsKey(accName) )
                {
                    list<Case_Engineer_Program_Manager_Assignment__c> singleAccountCustomSetting = mapOfSeetings.get(accName);
                    for(Case_Engineer_Program_Manager_Assignment__c  customSetting: singleAccountCustomSetting) 
                    {
                        if( ! customSetting.Completed__c )  
                        {   
                            engg.Program_Manager__c =  customSetting.Program_Manager__c;    
                            if(  customSetting.Number_Of_Cases__c > 0 )
                            {
                                customSetting.Current_Case_Count__c = customSetting.Current_Case_Count__c + 1;
                                if( customSetting.Current_Case_Count__c == customSetting.Number_Of_Cases__c  || customSetting.Current_Case_Count__c > customSetting.Number_Of_Cases__c )    
                                {   
                                    customSetting.Completed__c = true;  
                                }   
                            }
                            
                            
                            
                            System.debug('customSettings=>'+customSettings);    
                            singleAccountCustomSetting = refreshEnggCustomSettings(singleAccountCustomSetting);
                            mapOfSeetings.put(accName,singleAccountCustomSetting);
                            System.debug('singleAccountCustomSetting=>'+singleAccountCustomSetting);    
                            break;  
                            
                        }   
                    }
                }  
                
                
                
            }
            
            list<Case_Engineer_Program_Manager_Assignment__c> updateSetttings = new list<Case_Engineer_Program_Manager_Assignment__c>();
            for(String key :  mapOfSeetings.keySet() )
            {
                list<Case_Engineer_Program_Manager_Assignment__c> existing = mapOfSeetings.get(key);
                updateSetttings.addAll(existing);
            }
            if( updateSetttings.size() > 0 )
            {
                update updateSetttings;
            }
            
            
        }
        
    }
    
    public static list<Case_Engineer_Program_Manager_Assignment__c> refreshEnggCustomSettings(list<Case_Engineer_Program_Manager_Assignment__c> customSettings) 
    {   
        Boolean allCompleted = true;    
        for( Case_Engineer_Program_Manager_Assignment__c  customSetting:customSettings )    
        {   
            if( customSetting.Completed__c == false ) { 
                allCompleted = false;   
            }   
        }   
        
        if(allCompleted) {  
            for( Case_Engineer_Program_Manager_Assignment__c  customSetting:customSettings )      {     customSetting.Current_Case_Count__c = 0;    
                customSetting.Completed__c = false; 
            }   
        }   
        
        
        return customSettings;  
    }
    
    
    public static list<Case_MRN_Program_Manager_Setup__c> refreshCustomSettings(list<Case_MRN_Program_Manager_Setup__c> customSettings) 
    {   
        Boolean allCompleted = true;    
        for( Case_MRN_Program_Manager_Setup__c  customSetting:customSettings )  
        {   
            if( customSetting.Completed__c == false ) { 
                allCompleted = false;   
            }   
        }   
        
        if(allCompleted) {  
            for( Case_MRN_Program_Manager_Setup__c  customSetting:customSettings )      {    customSetting.Current_Case_Count__c = 0;   
                customSetting.Completed__c = false; 
            }   
        }   
        
        
        return customSettings;  
    }   
    
    /*public static void createHancockClaim(List<Case> newList) {
        if( StopTriggerRecursion.sentCaseToHancockOnCreate  ) {
            StopTriggerRecursion.sentCaseToHancockOnCreate = false;
            String Hancock_Service_Provider = label.Hancock_Service_Provider;
            String Hancock_Engineering_Firm = label.Hancock_Engineering_Firm;
            list<Case> HancockCases = new list<Case>();
            for(Case  cs :  newList ) {
                if( cs.RecordTypeId == mrnRecordTypeId &&  cs.Service_Provider__c == Hancock_Service_Provider  ) {
                    
                    if( cs.Claim__c != null  ) {
                        HancockService.createClaim(cs.Id);
                    }
                    
                }
                else if( cs.RecordTypeId == engRecordTypeId &&  cs.Selected_Engineering_Firm__c == Hancock_Engineering_Firm  ) {
                    
                    if(   cs.Claim_Number__c != null ) {
                        HancockService.createClaim(cs.Id);
                    }
                    
                }
            }
        }
        
    }*/
    
    public static void updateHancockInspectionDatetime(List<Case> newList, Map<Id, Case> oldMap) {
        
        if( StopTriggerRecursion.sentCaseToHancockOnUpdate  ) {
            StopTriggerRecursion.sentCaseToHancockOnUpdate = false;
            String Hancock_Service_Provider = label.Hancock_Service_Provider;
            String Hancock_Engineering_Firm = label.Hancock_Engineering_Firm; 
            list<Case> HancockCases = new list<Case>();
            for(Case  cs :  newList ) {
                Case oldCase = oldMap.get( cs.Id );
                if( (  cs.Hancock_Claim_Id__c != null && cs.RecordTypeId == mrnRecordTypeId &&  cs.Service_Provider__c == Hancock_Service_Provider && cs.Hancock_Claim_Id__c!=null ) ||
                   (  cs.Hancock_Claim_Id__c != null && cs.RecordTypeId == engRecordTypeId &&  cs.Selected_Engineering_Firm__c == Hancock_Engineering_Firm  && cs.Hancock_Claim_Id__c!=null )
                  ) {
                      if( cs.Date_and_Time_of_Inspection__c != null &&  cs.Date_and_Time_of_Inspection__c != oldCase.Date_and_Time_of_Inspection__c  ) {
                          System.debug('updateInspectionDateTime');
                          HancockService.updateInspectionDateTime(cs.Hancock_Claim_Id__c,cs.Date_and_Time_of_Inspection__c);
                      }
                      
                  }
                
                
                if(  (cs.RecordTypeId == mrnRecordTypeId &&  cs.Service_Provider__c == Hancock_Service_Provider &&  cs.Service_Provider__c !=  oldCase.Service_Provider__c ) ||
                   (cs.RecordTypeId == engRecordTypeId &&   cs.Selected_Engineering_Firm__c == Hancock_Engineering_Firm  &&  cs.Selected_Engineering_Firm__c !=  oldCase.Selected_Engineering_Firm__c ) ) {
                       HancockService.createClaim(cs.Id);
                   }
                
                
            }
        }
        
        
        
    }
    
    public static void cancelXactCase(List<Case> newList, Map<Id, Case> oldMap) {
        if( StopTriggerRecursion.isCancelXactCase  ) {
            StopTriggerRecursion.isCancelXactCase = false;
            for(Case  cs :  newList ) {
                Case oldCase = oldMap.get( cs.Id );
                if((cs.case_origins__c == 'Xact API' || (cs.link_to_claim_system__c !=null && cs.link_to_claim_system__c.contains('xact'))) 
                   && cs.Cancel_Xact_Case__c != oldCase.Cancel_Xact_Case__c  && cs.Cancel_Xact_Case__c == true) {
                      XactWebService.cancelClaimInXact(cs.Id, cs.MFN__c);
                   }
            }
        }
    }
    
    public static void sendInvoiceBilltoQuickbooks(List<Case> newList, Map<Id, Case> oldMap) {
        if( StopTriggerRecursion.isSentToQBO  ) {
            list<Case> cases = new list<Case>();
            for(Case  cs :  newList ) {
                Case oldCase = oldMap.get( cs.Id );
                System.debug('cs.Send_Invoice_Bill_to_Quickbooks__c=> '+cs.Send_Invoice_Bill_to_Quickbooks__c );
                System.debug('oldCase.Send_Invoice_Bill_to_Quickbooks__c=> '+oldCase.Send_Invoice_Bill_to_Quickbooks__c );
                System.debug('cs.Sent_to_QBO__c=> '+cs.Sent_to_QBO__c );
                if(cs.Send_Invoice_Bill_to_Quickbooks__c == true  && cs.Send_Invoice_Bill_to_Quickbooks__c != oldCase.Send_Invoice_Bill_to_Quickbooks__c  && cs.Sent_to_QBO__c == true && cs.RecordTypeId == mrnRecordTypeId) {
                    StopTriggerRecursion.isSentToQBO = false;
                    cases.add(cs);
                }
            }
            if( cases.size() > 0 ) {
                MRNQboHandler.sendInvoicesToQBO(newlist);
            }
        }
    }
    
    public static void updatePRNStatus(List<Case> newList, Map<Id, Case> oldMap) {
        for(Case cs : newList ) {
            Case oldCase = oldMap.get(cs.Id);
            if( cs.PRN_Claim_Status__c != oldCase.PRN_Claim_Status__c &&  oldCase.PRN_Claim_Status__c == 'Estimate in QA'  &&  cs.PRN_Claim_Status__c != 'Estimate in QA'
               &&  cs.PRN_Claim_Status__c != 'QA Revisions Pending' &&  cs.PRN_Claim_Status__c != 'QA Rejected' &&  cs.PRN_Claim_Status__c != 'Estimate Approved' &&  cs.PRN_Claim_Status__c != 'Pending Client Approval'
               && cs.RecordTypeId == mrnRecordTypeId ) {
                   cs.PRN_Claim_Status__c = 'Estimate in QA';
               }
            
            if( cs.PRN_Claim_Status__c != oldCase.PRN_Claim_Status__c &&  oldCase.PRN_Claim_Status__c == 'Pending Client Approval'   
               &&  cs.PRN_Claim_Status__c != 'Estimate Approved'    &&  cs.PRN_Claim_Status__c != 'QA Revisions Pending' &&  cs.PRN_Claim_Status__c != 'QA Rejected'   && cs.RecordTypeId == mrnRecordTypeId ) {
                   cs.PRN_Claim_Status__c = 'Pending Client Approval';
               }
            
            
        }
    }
    
}