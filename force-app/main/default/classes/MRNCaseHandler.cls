public without sharing class MRNCaseHandler {
    public static void onBeforeInsert(List<Managed_Repair_Network__c> newList) {
        if(stopTriggerRecursion.insertMRNRec){
            //Done
            populateZipCode(newList, null); //Done
            addAccount(newList); //Done
            system.debug('MRNInsertBefore');
        }
        populateDefaultFields(newList); 
        
    }
    
    public static void onAfterInsert(List<Managed_Repair_Network__c> newList) {
        if(StopTriggerRecursion.insertMRNRec == True){
            SyncMRNToCase.createCaseRec(newList);
            system.debug('MRNInsertAfter');
        }
    }
    
    public static void onBeforeUpdate(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        //updatePRNStatus(newList, oldMap);
        if(stopTriggerRecursion.updateMRNRec){
            //populateStatusFieldsOnMRN(newList, oldMap);   //Done  
            populateAssignmentinQA(newList, oldMap); // Done
            insertWorkHistory(newList, oldMap); //Done
            populateZipCode(newList, oldMap); //Done
            closePRNJobCompletedCases(newList, oldMap); // Done
            //workAuthStatusChange(newList, oldMap); //Done
            system.debug('MRNUpdateBefore');
        }
        populateUser(newList, oldMap); //MRN only
        system.debug('MRNUpdateBeforeOutside');
    }
    
    public static void onAfterUpdate(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        if(StopTriggerRecursion.updateMRNRec == True){
            SyncMRNToCase.updateCaseRec(newList, oldMap); 
            system.debug('MRNUpdateAfter');
        }
    }
    public static void onBeforeDelete(List<Managed_Repair_Network__c> oldList){
        
    } 
    public static void onAfterDelete(List<Managed_Repair_Network__c> oldList){
        deleteManagedRepairObjectLinkedToCase(oldList); 
    }    
    
    private static void deleteManagedRepairObjectLinkedToCase(List<managed_repair_network__c> oldList){
        if(triggercontextutility.isFirstRun()){
            List <ID> mrnToDelete = new List<ID>();
            for(managed_repair_network__c mrn : oldList){
                mrnToDelete.add(mrn.case__c);     
            }
            List <Case> caseToDelete = [Select ID From case Where ID IN:mrnToDelete];
            if(caseToDelete.size()>0)
            {
                delete caseToDelete;
            }
        }
        
    }   
    
    private static void populateDefaultFields(List<Managed_Repair_Network__c> newList) {
        Group mrnQueue = [Select ID from Group Where name = 'MRN Queue'];
        for(Managed_Repair_Network__c mrnRec : newList) {
            mrnRec.Created_Date__c = system.now();
            mrnRec.PRN_Claim_Status__c = 'New';
            mrnRec.Task_Due_Date__c = date.today();
            mrnRec.OwnerId = mrnQueue.Id;
            
        }
    }
    
    //Required Case Migration
    
    /*private static void populateStatusFieldsOnMRN(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        system.debug('triggercontextfirstrun '+ triggercontextutility.isFirstRun());
        List<Managed_Repair_Network__c> validList = new List<Managed_Repair_Network__c>();
        for(Managed_Repair_Network__c mrnRec : newList) {
            if(mrnRec.Reassigned_Date__c != null && mrnRec.Reassigned_Date__c != oldMap.get(mrnRec.Id).Reassigned_Date__c) {
                mrnRec.File_Status__c = 'Closed';
                mrnRec.PRN_Claim_Status__c = 'Closed';
            }
        }
    }*/
    
    //Required Case Migration
    private static void populateAssignmentinQA(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        List<Managed_Repair_Network__c> validList = new List<Managed_Repair_Network__c>();
        for(Managed_Repair_Network__c mrnQA : newList) {
            if(mrnQA.prn_claim_status__c == 'Estimate in QA' && mrnQA.prn_claim_status__c != oldMap.get(mrnQA.Id).prn_claim_status__c && mrnQA.Assignment_Entered_QA__c == null) {
                mrnQA.Assignment_entered_qa__c = datetime.now();
            }
        }
    }
    //Required Case Migration
    private static void insertWorkHistory(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        List<work_plan_history__c> validList = new List<work_plan_history__c>();
        for(Managed_Repair_Network__c mrnRec : newList) {
            if(mrnRec.work_plan__c != oldMap.get(mrnRec.Id).work_plan__c) {
                work_plan_history__c work = new work_plan_history__c();
                work.case__c = mrnRec.case__c;
                work.Managed_Repair_Network__c = mrnRec.Id;
                work.Date__c = datetime.now();
                work.Old_Value__c = oldMap.get(mrnRec.Id).work_plan__c;
                work.New_Value__c = mrnRec.work_plan__c;
                validList.add(work);
            }
            
        } insert validList;
    }
    
    //MRN Only to update owner
    private static void populateUser(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        System.debug(' Method call populateUser');
        
        set<String> allPMS = new Set<String>();
        List<Managed_Repair_Network__c> mrpPMChange = new List<Managed_Repair_Network__c>();
        // Step 1: Find any cases where program manager has changed
        for(Managed_Repair_Network__c mrnRec : newList) {
            if(oldmap != null){
                if(mrnRec.program_manager__c != null && (mrnRec.program_manager__c != oldMap.get(mrnRec.Id).program_manager__c) || (mrnRec.prn_claim_status__c != oldMap.get(mrnRec.Id).prn_claim_status__c) ) {
                    allPMS.add(mrnRec.Program_Manager__c);
                    mrpPMChange.add(mrnRec);               
                }
            } 
        }
        
        // Step 2: Find All Program Manager User IDs
        List<User> potentialUsers = [Select ID, FirstName,LastName, isActive From User Where name IN : allPMS];
        // Step 3: Make a Map that lets you search for Users by Email
        Map<String, User> pmToUserMap = new Map<String, User>();
        for (User u : potentialUsers) {
            if(u.isActive == True){
                pmToUserMap.put(u.FirstName +' '+ u.LastName, u);
            }
        }
        
        System.debug(' pmToUserMap :- ' + pmToUserMap);
        //Step 4: Get all Queue IDs
        Map<String, ID> mapQueueID = new Map<String,ID>();
        List<Group> queue = [Select ID, Name From Group Where Type = 'Queue'];
        for(Group q : queue){
            mapQueueID.put(q.name, q.Id);
        }
        system.debug(mapQueueID);
        system.debug(potentialUsers);
        // Step 5: Get the matching user in the Map by Email!
        for (Managed_Repair_Network__C mrp : mrpPMChange) {
            if (mrp.program_manager__c != null) {
                User taskOwner = pmToUserMap.get(mrp.program_manager__c);
                if (taskOwner != null) {
                    mrp.ownerid = taskOwner.Id;
                }
                if ((mrp.PRN_Claim_Status__c == 'Estimate in QA' || mrp.PRN_Claim_Status__c == 'QA Revisions Pending')){
                    ID qaReviewQueueOwner = mapQueueID.get('QA Review Queue');
                    system.debug(qaReviewQueueOwner);
                    if(qaReviewQueueOwner != null){
                        mrp.ownerid = qaReviewQueueOwner;
                    }
                }
                if ((mrp.PRN_Claim_Status__c == 'Estimate Approved' || mrp.PRN_Claim_Status__c == 'Ready To Pay' || mrp.PRN_Claim_Status__c == 'Awaiting Payment')){
                    system.debug('Accounting');
                    ID accountingQueueOwner = mapQueueID.get('Accounting Queue');
                    system.debug(accountingQueueOwner);
                    if(accountingQueueOwner != null){
                        mrp.ownerid = accountingQueueOwner;
                    }
                }
            }
        }
        System.debug(' mrpPMChange last values:- ' + mrpPMChange);
    }
    private static void populateZipCode(List<Managed_repair_network__c> newList, Map<Id, Managed_repair_network__c> oldMap) {
        List<Managed_repair_network__c> populateDefaultList = new List<Managed_repair_network__c>();
        Map<Managed_repair_network__c, String> zipCodeMap = new Map<Managed_repair_network__c, String>();
        for(Managed_repair_network__c caseRec : newList) {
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
            
            for(Managed_repair_network__c C: populateDefaultList){               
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
    // this is to auto add account names as well as delete duplicate cases that come from the ninja form and have to be added to Xact
    private static void addAccount(List<managed_repair_network__c> newList) { 
        
        
        Map<String, Id> myMap = new Map<String, Id>();
        List<Account> aid = [Select id, name From Account Where Account_type__c = 'carrier'];   
        if(aid.size() > 0){         
            for(account a : aid){
                myMap.put(a.name, a.Id);
            }
        }
        for(managed_repair_network__c caseRec : newList) {
            if(caseRec.claim__c != null && caseRec.Claim__c.startswithignorecase('C')){
                caseRec.Accounts__c = myMap.get('American Integrity Insurance Co');
                
            }
            if(caseRec.claim__c != null   && (caseRec.Claim__c.isNumeric() && (caseRec.Claim__c.length() <= 5 && caseRec.Claim__c.startswithignorecase('4') 
                                                                               || (caseRec.Claim__c.length() == 8 && caseRec.Claim__c.startswithignorecase('100'))                             ) 
                                             )){
                                                 caseRec.Accounts__c = myMap.get('Safepoint Insurance Company');
                                             }
            if(caseRec.claim__c != null  && (caseRec.Claim__c.startswithignorecase('M') 
                                             || caseRec.Claim__c.startswithignorecase('W') 
                                             || (caseRec.Claim__c.startswithignorecase('H') &&  caseRec.Claim__c.length() > 11)
                                             || (caseRec.Claim__c.isNumeric() && caseRec.Claim__c.length() <= 5 && !caseRec.Claim__c.startswithignorecase('4'))
                                            )){
                                                caseRec.Accounts__c = myMap.get('Maison Insurance Company');  
                                                
                                            }
            if(caseRec.claim__c != null  && (caseRec.Claim__c.startswithignorecase('S') || caseRec.Claim__c.containsIgnoreCase('SWYC'))){
                caseRec.Accounts__c = myMap.get('Swyfft'); 
                
            }
            
            if(caseRec.claim__c != null  && caseRec.Claim__c.startswithignorecase('O')){
                caseRec.Accounts__c = myMap.get('Olympus Insurance Company');   
                
            }
            
            if(caseRec.claim__c != null  && caseRec.Claim__c.startswithignorecase('HO') && caseRec.Claim__c.length() <= 11){
                caseRec.Accounts__c = myMap.get('Openly');      
            }
            if( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('velocity') ) {
                if( myMap.containsKey('Velocity Risk Claims LLC') ) {
                    caseRec.Accounts__c = myMap.get('Velocity Risk Claims LLC'); 
                }
            }
            if( ( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('Centauri Insurance') ) ||
               ( caseRec.Claim__c != null && caseRec.Claim__c.startsWithIgnoreCase('M') && ( caseRec.Claim__c.length() == 5 || caseRec.Claim__c.length() == 6 ) )  ||
               ( caseRec.Adjuster_Email__c != null && caseRec.Adjuster_Email__c.containsIgnoreCase('@auw.com') )  ) {
                   
                   caseRec.Accounts__c = myMap.get('Centauri Insurance');  
               }
            if( caseRec.Claim__c != null &&  caseRec.Claim__c.isNumeric() &&  caseRec.Claim__c.startswithignorecase('010') && caseRec.Claim__c.length() == 11 && caseRec.Accounts__c == null ) {
                  if( myMap.containsKey('Frontline Insurance') ) {
                           caseRec.Accounts__c = myMap.get('Frontline Insurance'); 
                       }  
                }
                
                if( caseRec.Claim__c!= null && caseRec.Claim__c.contains('-') ) {
                    list<String> claimNumbers = caseRec.Claim__c.split('-');
                    if( claimNumbers != null && claimNumbers.size() == 2 && claimNumbers[0] != null && claimNumbers[1] != null
                       && claimNumbers[0].length() == 12 && claimNumbers[1].length() == 6 && claimNumbers[0].isNumeric()  && claimNumbers[1].isNumeric()) {
                        if( myMap.containsKey('Plymouth Rock') ) {
                           caseRec.Accounts__c = myMap.get('Plymouth Rock'); 
                       }
                    }
                }
        }
        
    }
    
    
    //Update cases to closed if the invoice and bill is paid and prn job completed is set to true by the PM. Also, set task date for awaiting payment and ready to pay.
    private static void closePRNJobCompletedCases(List<managed_repair_network__c> newList, Map<Id, managed_repair_network__c> oldMap){
        for (managed_repair_network__c c : newList){  
            /*if(oldMap.get(c.Id).prn_job_completed__c != c.prn_job_completed__c && c.PRN_Job_Completed__c == True && c.Invoice_Roll_Up_Status__c == 'Paid' && c.Bill_Roll_Up_Paid__c == 'Paid'){
                c.PRN_Claim_Status__c = 'Closed';
            }*/
            if(c.prn_claim_status__c != null && oldMap.get(c.Id).prn_claim_status__c != c.prn_claim_status__c && (c.prn_claim_status__c == 'Awaiting Payment' || c.prn_claim_status__c == 'Ready to Pay')){
                c.Task_Due_Date__c = date.today() + 15;
            }
        }       
        
    }  
    
    /*private static void workAuthStatusChange(List<managed_repair_network__c> newList, Map<Id, managed_repair_network__c> oldMap){
        for (managed_repair_network__c c : newList){  
            if(oldMap.get(c.Id).work_auth_checkbox__c != c.work_auth_checkbox__c && c.work_auth_checkbox__c == True && c.prn_claim_status__c == 'Job Start Pending' && c.work_auth_automation__c == True){
                c.PRN_Claim_Status__c = 'Estimate Approved';
                
            }
            if(oldMap.get(c.Id).Invoice_Number__c != c.Invoice_Number__c && c.work_auth_checkbox__c == True && c.prn_claim_status__c == 'Estimate Approved' && c.work_auth_automation__c == True){
                c.PRN_Claim_Status__c = 'Job Start Pending';
                
            }
        }
    }*/
    
    public static void updateProgramManagerOnUpdate(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap)
    {
        List<Managed_Repair_Network__c> casestoUpdate =  new List<Managed_Repair_Network__c>();
        for(Managed_Repair_Network__c cs :newList )
        {
            Managed_Repair_Network__c oldCase =  oldMap.get(cs.Id);
            if( cs.Accounts__c != null && cs.Accounts__c != oldCase.Accounts__c  && (cs.CAT_Code__c == null || cs.CAT_Code__c == ''))
            {
                casestoUpdate.add(cs);
            }
        }
        if( casestoUpdate.size() > 0 )
        {
            updateProgramManager(casestoUpdate);
        }
    }
    
    public static void updateProgramManager(List<Managed_Repair_Network__c> newList)
    {
        
        list<Managed_Repair_Network__c> AleMRNCases = new list<Managed_Repair_Network__c>();
        list<Managed_Repair_Network__c> OtherMRNCases = new list<Managed_Repair_Network__c>();
        
        
        
        for( Managed_Repair_Network__c mrn :  newList ) 
        {
            if(mrn.Claim_Job_type__c == 'Ladder Assist'  || mrn.Claim_Job_type__c == 'EMS Board/Tarp' ) {
                //mrn.Program_Manager__c = 'Katie Hamlin'; //56525
                //mrn.OwnerId = label.Katie_Hamlin; ////56525
            }
            else if( mrn.Claim_Job_type__c != null &&  mrn.Claim_Job_type__c == 'ALE'  && (mrn.CAT_Code__c == null || mrn.CAT_Code__c == '') )
            {
                AleMRNCases.add(mrn);
            }
            else if(mrn.CAT_Code__c == null || mrn.CAT_Code__c == '')
            {
                OtherMRNCases.add(mrn);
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
        
    }
    
    public static void updateProgramManagerOnALECase(List<Managed_Repair_Network__c> AleCases) 
    {
        
        list<MRN_Program_Manager_Assignment__c> customSettings = [SELECT Id, Name, Account_Name__c, Assignment_Order__c, Current_Case_Count__c,
                                                                          Completed__c, Number_Of_Cases__c, User_Id__c, User_Name__c 
                                                                          FROM MRN_Program_Manager_Assignment__c	 
                                                                          WHERE Claim_Job_Type__c='ALE' AND Deactivate__c  = false
                                                                          ORDER BY Assignment_Order__c ASC];
        if( customSettings.size() > 0 )
        {
            MRN_Program_Manager_Assignment__c customSetting = customSettings[0];
            String programManager = customSetting.User_Name__c; 
            String owner = customSetting.User_Id__c; 
            for(Managed_Repair_Network__c  mrn : AleCases)
            {
                mrn.Program_Manager__c = programManager;
                mrn.OwnerId = owner;
            }
            
        }
        
        
    }
    
    public static void updateProgramManagerOnOtherCase(List<Managed_Repair_Network__c> OtherCases) 
    {
        List<Managed_Repair_Network__c> mrnSettingsList = new List<Managed_Repair_Network__c>();
        List<Managed_Repair_Network__c> mrnList = new List<Managed_Repair_Network__c>();
        List<Id> accountIds = new List<Id>();
        Map<Id,String> mapOfAccounts = new Map<Id,String>();
        List<String> claimList = new List<String>();
        Map<String,Managed_Repair_Network__c> mapOfRelatedCases = new Map<String,Managed_Repair_Network__c>();
        
        
        for(Managed_Repair_Network__c   mrn : OtherCases ) 	
        {	
            claimList.add( mrn.Claim__c );
            if( mrn.Accounts__c != null )	
            {	
                accountIds.add(mrn.Accounts__c);	
            }	
        }
        
        List<Managed_Repair_Network__c> relatedCases = [Select Id,Program_Manager__c,CreatedDate,Claim__c  From Managed_Repair_Network__c 
                                   WHERE Claim__c in :claimList AND prn_claim_status__c!='Closed'  ];
        for( Managed_Repair_Network__c cs :  relatedCases )
        {
            if( mapOfRelatedCases.containsKey(cs.Claim__c) )
            {
                Managed_Repair_Network__c tempCase = mapOfRelatedCases.get(cs.Claim__c);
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
        list<MRN_Program_Manager_Assignment__c> customSettings = [SELECT Id, Name, Account_Name__c, Assignment_Order__c, Current_Case_Count__c,
                                                                          Completed__c, Number_Of_Cases__c, User_Id__c, User_Name__c 
                                                                          FROM MRN_Program_Manager_Assignment__c WHERE Deactivate__c  = false
                                                                          ORDER BY Assignment_Order__c ASC];	
        
        Map<String,list<MRN_Program_Manager_Assignment__c>> mapOfSeetings = new Map<String,list<MRN_Program_Manager_Assignment__c>>();
        
        for(MRN_Program_Manager_Assignment__c  setting : customSettings) 
        {
            if( mapOfSeetings.containsKey(setting.Account_Name__c) )
            {
                list<MRN_Program_Manager_Assignment__c> existing = mapOfSeetings.get(setting.Account_Name__c);
                existing.add( setting );
                mapOfSeetings.put(setting.Account_Name__c,existing);
            }
            else
            {
                list<MRN_Program_Manager_Assignment__c> newSettingList = new list<MRN_Program_Manager_Assignment__c>();
                newSettingList.add( setting );
                mapOfSeetings.put(setting.Account_Name__c,newSettingList);
            }
        }
        
        
        
        for(Managed_Repair_Network__c   mrn : OtherCases ) 
        {
            if( mrn.Accounts__c != null )
            {
                String accName = mapOfAccounts.get(mrn.Accounts__c);
                if( mapOfSeetings.containsKey(accName)  )
                {
                    mrnSettingsList.add(mrn);
                }
            }
            
        }  
        
        
        for(Managed_Repair_Network__c  mrn : mrnSettingsList)
        {
            
            Boolean initiateAssignment = true;
            if( mapOfRelatedCases.containsKey(mrn.Claim__c) )
            {
                Managed_Repair_Network__c tempCase = mapOfRelatedCases.get(mrn.Claim__c);
                if( tempCase!=null && (tempCase.Program_Manager__c == 'Mandy Martin' ||  tempCase.Program_Manager__c == 'Samantha Hough'  ||  tempCase.Program_Manager__c == 'Danny Frazier' 
                                       ||  tempCase.Program_Manager__c == 'Abraham Buckner'  ||  tempCase.Program_Manager__c == 'Mark Herring')  )
                {
                    initiateAssignment = false;
                }
            }
            
            
            
            if(initiateAssignment )
            {
                String accName =   mapOfAccounts.get( mrn.Accounts__c );
                if( mapOfSeetings.containsKey(accName) )
                {
                    list<MRN_Program_Manager_Assignment__c> singleAccountCustomSetting = mapOfSeetings.get(accName);
                    for(MRN_Program_Manager_Assignment__c  customSetting: singleAccountCustomSetting)	
                    {
                        if( ! customSetting.Completed__c ) 	
                        {	
                            mrn.Program_Manager__c =  customSetting.User_Name__c;
                            mrn.OwnerId =  customSetting.User_Id__c;	
                            if(  customSetting.Number_Of_Cases__c > 0 )
                            {
                                customSetting.Current_Case_Count__c = customSetting.Current_Case_Count__c + 1;
                                if( customSetting.Current_Case_Count__c == customSetting.Number_Of_Cases__c  || customSetting.Current_Case_Count__c > customSetting.Number_Of_Cases__c) 	
                                {	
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
            
            list<MRN_Program_Manager_Assignment__c> updateSetttings = new list<MRN_Program_Manager_Assignment__c>();
            for(String key :  mapOfSeetings.keySet() )
            {
                list<MRN_Program_Manager_Assignment__c> existing = mapOfSeetings.get(key);
                updateSetttings.addAll(existing);
            }
            if( updateSetttings.size() > 0 )
            {
                update updateSetttings;
            }
            
        
        
    }
    
     public static list<MRN_Program_Manager_Assignment__c> refreshCustomSettings(list<MRN_Program_Manager_Assignment__c> customSettings)
    {
        Boolean allCompleted = true;
        for( MRN_Program_Manager_Assignment__c  customSetting:customSettings )
        {
            if( customSetting.Completed__c == false ) {
                allCompleted = false;
            }
        }
        
        if(allCompleted) {
            for( MRN_Program_Manager_Assignment__c  customSetting:customSettings )
            {
                customSetting.Current_Case_Count__c = 0;
                customSetting.Completed__c = false;
            } 
        }
        
        
        return customSettings;
    }
    
    /*public static void updatePRNStatus(List<Managed_Repair_Network__c> newList, Map<Id, Managed_Repair_Network__c> oldMap) {
        for(Managed_Repair_Network__c cs : newList ) {
            Managed_Repair_Network__c oldCase = oldMap.get(cs.Id);
            if( cs.PRN_Claim_Status__c != oldCase.PRN_Claim_Status__c &&  oldCase.PRN_Claim_Status__c == 'Estimate in QA'  &&  cs.PRN_Claim_Status__c != 'Estimate in QA'
               &&  cs.PRN_Claim_Status__c != 'QA Revisions Pending' &&  cs.PRN_Claim_Status__c != 'QA Rejected' &&  cs.PRN_Claim_Status__c != 'Estimate Approved' && cs.PRN_Claim_Status__c != 'Pending Client Approval' ) {
                   //String errorMsg = 'You can only change the status from \'Estimate in QA\' to \'QA Revisions Pending\', \'QA Rejected\', \'Pending Client Approval\', or \'Estimate Approved\'.';
                   cs.PRN_Claim_Status__c = 'Estimate in QA';
               }
            
            if( cs.PRN_Claim_Status__c != oldCase.PRN_Claim_Status__c &&oldCase.PRN_Claim_Status__c == 'Pending Client Approval'&&  
               cs.PRN_Claim_Status__c != 'QA Revisions Pending' &&  cs.PRN_Claim_Status__c != 'QA Rejected' && cs.PRN_Claim_Status__c!='Job in Progress' && cs.PRN_Claim_Status__c != 'Estimate Approved'  ) {
                  // String errorMsg = 'You can only change the status from \'Pending Client Approval\' to \'QA Revisions Pending\', \'QA Rejected\', \'Job in Progress\', or \'Estimate Approved\'.';
                   cs.PRN_Claim_Status__c='Pending Client Approval';
               }
            
        }
    }*/
}