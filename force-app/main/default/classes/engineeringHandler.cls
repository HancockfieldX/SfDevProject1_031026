public class engineeringHandler {
    
    public static void onBeforeInsert(List<Engineering__c> newList) {
        if(stopTriggerRecursion.insertEngRec){
        populateZipCode(newList, null); // Done  
        addAccount(newList); // Done 
      //  associateHarborClaimToCarrier(newList); //Done
            system.debug('checkifengonbeforeinsert');
        }
        
        
    }
    
    public static void onBeforeUpdate(List<Engineering__c> newList, Map<Id, Engineering__c> oldMap) {
        if(stopTriggerRecursion.updateEngRec){
            populateZipCode(newList, oldMap); // Done  
            // associateHarborClaimToCarrier(newList);  //Done 
            insertInspectionHistory(newList, oldMap); //Done
            associateAccountNameEngineeringFilter(newList, oldMap);  //Done
            insertWorkHistory(newList, oldMap);
        }
    }
    
    
    
    //For this method we have a zipcode obect that has all 42000 zip codes in the US. What we are doing here is based
    //on the zip code entered we completely automate the city state county to the case record (and the associated sister
    //or brother record) so this is where we start with what we need help with. For managed repair we did a really 
    //fast way of connecting them which you see down there. Just a full update or create whenever anything is created
    //or changed. This breaks because when we update things with process builder the associated sister record doesn't get
    //properly updated(due to after trigger stop recursion) so we pushed this instead so it probably needs rewriting
    private static void populateZipCode(List<Engineering__c> newList, Map<Id, Engineering__c> oldMap) {
        List<Engineering__c> populateDefaultList = new List<Engineering__c>();
        Map<Engineering__c, String> zipCodeMap = new Map<Engineering__c, String>();
        for(Engineering__c caseRec : newList) {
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
            
            for(Engineering__c C: populateDefaultList){               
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
    private static void addAccount(List<Engineering__c> newList) { 
        
        Map<String, ID> myMap = new Map<String, ID>();
        List<Account> aid = [Select id, name From Account Where Account_type__c = 'carrier'];   
        if(aid.size() > 0){         
            for(account a : aid){
                myMap.put(a.name, a.id);
            }
        }     
        for(Engineering__c caseRec : newList) { 
            if( caseRec.Claim_Job_type__c == null ||  caseRec.Claim_Job_type__c == '' || caseRec.Claim_Job_type__c != 'Roof Condition Report'   ) {
                if(caseRec.claim_number__c != null && caseRec.claim_number__c.startswithignorecase('C')){
                    caseRec.Selected_Carrier_Filter__c = 'American Integrity Insurance Co';
                    caseRec.Account_Name__c = myMap.get('American Integrity Insurance Co');
                }
                if(caseRec.claim_number__c != null   && (caseRec.claim_number__c.isNumeric() && (caseRec.claim_number__c.length() <= 5 && caseRec.claim_number__c.startswithignorecase('4') 
                                                                                                 || (caseRec.claim_number__c.length() == 8 && caseRec.claim_number__c.startswithignorecase('100'))                             ) 
                                                        )){
                                                            caseRec.Selected_Carrier_Filter__c = 'Safepoint Insurance Company';
                                                            caseRec.Account_Name__c = myMap.get('Safepoint Insurance Company');
                                                        }
                if(caseRec.claim_number__c != null  && (caseRec.claim_number__c.startswithignorecase('M') 
                                                        || caseRec.claim_number__c.startswithignorecase('W') 
                                                        || (caseRec.claim_number__c.startswithignorecase('H') &&  caseRec.claim_number__c.length() > 11)
                                                        || (caseRec.claim_number__c.isNumeric() && caseRec.claim_number__c.length() <= 5 && !caseRec.claim_number__c.startswithignorecase('4'))
                                                       )){
                                                           caseRec.Selected_Carrier_Filter__c = 'Maison Insurance Company';
                                                           caseRec.Account_Name__c = myMap.get('Maison Insurance Company');
                                                       }
                if(caseRec.claim_number__c != null  && (caseRec.claim_number__c.startswithignorecase('S') || caseRec.claim_number__c.containsIgnoreCase('SWYC'))){
                    caseRec.Selected_Carrier_Filter__c = 'Swyfft';
                    caseRec.Account_Name__c = myMap.get('Swyfft');
                    
                }
                if(caseRec.claim_number__c != null  && caseRec.claim_number__c.startswithignorecase('O')){ 
                    caseRec.Selected_Carrier_Filter__c = 'Olympus Insurance Company';
                    caseRec.Account_Name__c = myMap.get('Olympus Insurance Company');
                }
                if(caseRec.claim_number__c != null  && caseRec.claim_number__c.startswithignorecase('HO') && caseRec.claim_number__c.length() <= 11){
                    caseRec.Selected_Carrier_Filter__c = 'Openly';
                    caseRec.Account_Name__c = myMap.get('Openly');
                }
                System.debug('Claim_Number__c=>'+caseRec.Claim_Number__c);
                if(caseRec.Claim_Number__c.substring(0,1) == '1' && caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.contains('Coastal Insurance')){ 
                    caseRec.Insurance_Carrier__c = 'US Coastal Insurance Company';
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '11'&& caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Coastal') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'US Coastal Property and Casualty Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '20'&& caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.contains('Harbor')){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Safe Harbor Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '30' && caseRec.Insurance_Carrier__c != null&& (caseRec.Insurance_Carrier__c.contains('Spinnaker') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Spinnaker Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '35' && caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Palomar') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Palomar Specialty Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '40' && caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Rockingham') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Rockingham Casualty Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '42'&& caseRec.Insurance_Carrier__c != null  && (caseRec.Insurance_Carrier__c.contains('National') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'National Fire & Marine';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '44'&& caseRec.Insurance_Carrier__c != null  && caseRec.Insurance_Carrier__c.contains('Harbor')){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims 44 Insurance';
                    caseRec.Insurance_Carrier__c = 'Harbor Claims Insurance';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '79'&& caseRec.Insurance_Carrier__c != null  && (caseRec.Insurance_Carrier__c.contains('Hudson') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Hudson Excess Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '80' && caseRec.Insurance_Carrier__c != null  && (caseRec.Insurance_Carrier__c.contains('Hudson') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Hudson Insurance Company';
                }
                else if(caseRec.Claim_Number__c.substring(0,2) == '81' && caseRec.Insurance_Carrier__c != null && (caseRec.Insurance_Carrier__c.contains('Hudson') || caseRec.Insurance_Carrier__c.contains('Harbor'))){
                    caseRec.Account_Name__c = myMap.get('Harbor Claims Insurance');
                    caseRec.Selected_Carrier_Filter__c = 'Harbor Claims Insurance';
                    caseRec.Insurance_Carrier__c = 'Hudson Specialty Insurance Company';
                }
                System.debug('claim_number__c'+caseRec.claim_number__c);
                System.debug('myMap'+myMap);
                if(caseRec.claim_number__c != null   &&  ( caseRec.claim_number__c.startswithignorecase('SDA')   ||  caseRec.claim_number__c.startswithignorecase('VEL'))  ){                                                        
                    if(myMap.keySet().contains('Velocity Risk Claims LLC'))  {
                        caseRec.Account_Name__c = myMap.get('Velocity Risk Claims LLC');
                        caseRec.Selected_Carrier_Filter__c = 'Velocity Risk Claims LLC';
                    }
                }
                if( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('velocity') ) {
                    if( myMap.containsKey('Velocity Risk Claims LLC') ) {
                        caseRec.Account_Name__c = myMap.get('Velocity Risk Claims LLC');
                        caseRec.Selected_Carrier_Filter__c = 'Velocity Risk Claims LLC'; 
                    }
                }
                if( ( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('Centauri Insurance') ) ||
                   (  caseRec.claim_number__c != null && caseRec.claim_number__c.startsWithIgnoreCase('M') && ( caseRec.claim_number__c.length() == 5 || caseRec.claim_number__c.length() == 6 ) )  ||
                   ( caseRec.Adjuster_Email__c != null && caseRec.Adjuster_Email__c.containsIgnoreCase('@auw.com') )  ) {
                       
                       caseRec.Account_Name__c = myMap.get('Centauri Insurance');
                       caseRec.Selected_Carrier_Filter__c = 'Centauri Insurance';
                   }
                
                if(  ( caseRec.Insurance_Carrier__c != null && caseRec.Insurance_Carrier__c.containsIgnoreCase('Frontline Insurance') ) 
                   ||  ( caseRec.Claim_Number__c != null && (  caseRec.Claim_Number__c.startsWithIgnoreCase('01') || caseRec.Claim_Number__c.startsWithIgnoreCase('05') )  && 
                        caseRec.Claim_Number__c.length() == 11    ) ) {
                            if( myMap.containsKey('Frontline Insurance') ) {
                                caseRec.Account_Name__c = myMap.get('Frontline Insurance'); 
                                caseRec.Selected_Carrier_Filter__c = 'Frontline Insurance';
                                caseRec.Insurance_Carrier__c = 'Frontline Insurance';
                                String FrontlineContactId = label.Frontline_Contact;
                                caseRec.Contact_Name__c = FrontlineContactId;
                            } 
                        }
                if( caseRec.Claim_Number__c != null &&  caseRec.Claim_Number__c.isNumeric() &&  caseRec.Claim_Number__c.startswithignorecase('010') && caseRec.Claim_Number__c.length() == 11 && caseRec.Account_Name__c == null ) {
                       if( myMap.containsKey('Frontline Insurance') ) { 
                           caseRec.Account_Name__c = myMap.get('Frontline Insurance'); 
                       }  
                   }
                   if( caseRec.Claim_Number__c!= null && caseRec.Claim_Number__c.contains('-') ) {
                    list<String> claimNumbers = caseRec.Claim_Number__c.split('-');
                    if( claimNumbers != null && claimNumbers.size() == 2 && claimNumbers[0] != null && claimNumbers[1] != null
                       && claimNumbers[0].length() == 12 && claimNumbers[1].length() == 6 && claimNumbers[0].isNumeric()  && claimNumbers[1].isNumeric()) {
                        if( myMap.containsKey('Plymouth Rock') ) {
                           caseRec.Account_Name__c = myMap.get('Plymouth Rock'); 
                       }
                    }
                }
                
                
            }
            
            
        }
    }
    

    
    
    //another automapping account method 
    /*
    private static void associateHarborClaimToCarrier(List<Engineering__c> caseList){
        Map<Engineering__c,String> caseToUpdateHarbor = new Map<Engineering__c,String>();  
        for(Engineering__c c : caseList){
            if(c.Claim_Number__c.substring(0,1) == '1' && c.Insurance_Carrier__c != null && c.Insurance_Carrier__c.contains('Coastal Insurance')){ 
                c.Insurance_Carrier__c = 'US Coastal Insurance Company';
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
            }
            else if(c.Claim_Number__c.substring(0,2) == '11'&& c.Insurance_Carrier__c != null && (c.Insurance_Carrier__c.contains('Coastal') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'US Coastal Property and Casualty Insurance Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '20'&& c.Insurance_Carrier__c != null && c.Insurance_Carrier__c.contains('Harbor')){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Safe Harbor Insurance Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '30' && c.Insurance_Carrier__c != null&& (c.Insurance_Carrier__c.contains('Spinnaker') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Spinnaker Insurance Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '35' && c.Insurance_Carrier__c != null && (c.Insurance_Carrier__c.contains('Palomar') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Palomar Specialty Insurance Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '40' && c.Insurance_Carrier__c != null && (c.Insurance_Carrier__c.contains('Rockingham') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Rockingham Casualty Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '42'&& c.Insurance_Carrier__c != null  && (c.Insurance_Carrier__c.contains('National') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'National Fire & Marine';
            }
            else if(c.Claim_Number__c.substring(0,2) == '79'&& c.Insurance_Carrier__c != null  && (c.Insurance_Carrier__c.contains('Hudson') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Hudson Excess Insurance Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '80' && c.Insurance_Carrier__c != null  && (c.Insurance_Carrier__c.contains('Hudson') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Hudson Insurance Company';
            }
            else if(c.Claim_Number__c.substring(0,2) == '81' && c.Insurance_Carrier__c != null && (c.Insurance_Carrier__c.contains('Hudson') || c.Insurance_Carrier__c.contains('Harbor'))){
                caseToUpdateHarbor.put(c, 'Harbor Claims Insurance');
                c.Insurance_Carrier__c = 'Hudson Specialty Insurance Company';
            }
            
        }
        if(caseToUpdateHarbor.size() > 0){
            Map<String, Account> myMap = new Map<String, Account>();
            List<Account> aid = [Select id, name From Account Where Name Like :caseToUpdateHarbor.values()];  

            if(aid.size() > 0){         
                for(account a : aid){
                    myMap.put(a.name, a);
                }
            }
            
            for(Engineering__c c : caseToUpdateHarbor.keyset()){
                String accountName = caseToUpdateHarbor.get(c);
                if(myMap.get(accountName) != null){          
                    c.Account_Name__c = myMap.get(accountName).id; 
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
    
    // this is a method to populate a text field with the account name so we can use it as a filter on a restricted 
    // lookup filter so only engineering firms that are approved for the accounts can be selected
    
    private static void associateAccountNameEngineeringFilter(List<Engineering__c> newList, Map<Id, Engineering__c> oldMap){
        for(Engineering__c c : newList){

            if(oldmap != null &&  c.Account_Name__c != oldMap.get(c.id).account_name__c){                 
                c.Selected_Carrier_Filter__c = c.Account_Name_text__c;             
                if(c.Account_Name_text__c == 'Harbor Claims Insurance' && c.Claim_Number__c.substring(0,2) == '44'){
                    c.Selected_Carrier_Filter__c = 'Harbor Claims 44 Insurance';                  
                } 
            }
            
        }
    }

    
    //This is inserting inspection history essentially everytime date and time of inspection is changed we create an object
    //record called inspection plan history so the users have a place to go and easily see what changes were made
    //to this field
    private static void insertInspectionHistory(List<Engineering__c> newList, Map<Id, Engineering__c> oldMap) {
        List<inspection_plan_history__c> validList = new List<inspection_plan_history__c>();
        for(Engineering__c C : newList) {
            if(C.date_and_time_of_inspection__c != oldMap.get(C.Id).date_and_time_of_inspection__c && c.Date_and_Time_Inspection_Changed_Reason__c != null) {
                inspection_plan_history__c inspection = new inspection_plan_history__c();
                inspection.case__c = c.case__c;
                inspection.engineering__c = c.id;
                inspection.Date_changed__c = datetime.now();
                inspection.Old_Value__c = oldMap.get(c.Id).date_and_time_of_inspection__c;
                inspection.New_Value__c = c.date_and_time_of_inspection__c;
                inspection.reason_for_change__c = c.Date_and_Time_Inspection_Changed_Reason__c;
                validList.add(inspection);
            }

            
        }
        
        insert validList;
    }
    
    
    private static void insertWorkHistory(List<Engineering__c> newList, Map<Id, Engineering__c> oldMap) {
        List<work_plan_history__c> validList = new List<work_plan_history__c>();
        for(Engineering__c engg : newList) {
            if(engg.work_plan__c != oldMap.get(engg.Id).work_plan__c) {
                work_plan_history__c work = new work_plan_history__c();
                work.case__c = engg.case__c;
                work.Engineering__c = engg.Id;
                work.Date__c = datetime.now();
                work.Old_Value__c = oldMap.get(engg.Id).work_plan__c;
                work.New_Value__c = engg.work_plan__c;
                validList.add(work);
            }
            
        } insert validList;
    }
    
    public static void updateProgramManagerOnUpdate(List<Engineering__c> newList, Map<Id, Engineering__c> oldMap)
    {
        StopTriggerRecursion.updatePM = false;
        List<Engineering__c> casestoUpdate =  new List<Engineering__c>();
        for(Engineering__c cs :newList )
        {
            Engineering__c oldCase =  oldMap.get(cs.Id);
            if( cs.Account_Name__c != null && cs.Account_Name__c != oldCase.Account_Name__c  && (cs.CAT_Code__c == null || cs.CAT_Code__c == '') )
            {
                casestoUpdate.add(cs);
            }
        }
        if( casestoUpdate.size() > 0 )
        {
            updateProgramManager(casestoUpdate);
        }
    }
    
    
    public static void updateProgramManager(List<Engineering__c> newList) {
       List<Engineering__c> enggSettingsList = new List<Engineering__c>();
        List<Engineering__c> enggList = new List<Engineering__c>();
        List<Id> accountIds = new List<Id>();
        Map<Id,String> mapOfAccounts = new Map<Id,String>();
        
        for(Engineering__c   engg : newList ) 	
        {	
            if( engg.Account_Name__c != null  && (engg.CAT_Code__c == null || engg.CAT_Code__c == ''))	
            {	
                accountIds.add(engg.Account_Name__c);	
            }	
        }
        List<Account> accounts = [Select Id, Name, Account_type__c From Account where Id in :accountIds  ];
        
        for(Account   acc : accounts ) 
        {
            mapOfAccounts.put(acc.Id,acc.Name);
        }
        
        list<Engineering_Owner_Assignments__c> customSettings = [SELECT Id, Name, Account_Name__c, Assignment_Order__c, Current_Case_Count__c,
                                                                          Completed__c, Number_Of_Cases__c, User_Id__c, User_Name__c 
                                                                          FROM Engineering_Owner_Assignments__c WHERE Deactivate__c  = false	
                                                                          ORDER BY Assignment_Order__c ASC];	
        
        Map<String,list<Engineering_Owner_Assignments__c>> mapOfSeetings = new Map<String,list<Engineering_Owner_Assignments__c>>();
        
        for(Engineering_Owner_Assignments__c  setting : customSettings) 
        {
            if( mapOfSeetings.containsKey(setting.Account_Name__c) )
            {
                list<Engineering_Owner_Assignments__c> existing = mapOfSeetings.get(setting.Account_Name__c);
                existing.add( setting );
                mapOfSeetings.put(setting.Account_Name__c,existing);
            }
            else
            {
                list<Engineering_Owner_Assignments__c> newSettingList = new list<Engineering_Owner_Assignments__c>();
                newSettingList.add( setting );
                mapOfSeetings.put(setting.Account_Name__c,newSettingList);
            }
        }
        
        
        
        for(Engineering__c   engg : newList ) 
        {
            if( engg.Account_Name__c != null  && (engg.CAT_Code__c == null || engg.CAT_Code__c == '') )
            {
                String accName = mapOfAccounts.get(engg.Account_Name__c);
                if( mapOfSeetings.containsKey(accName)  )
                {
                    enggSettingsList.add(engg);
                }
                else {
                    enggList.add(engg);
                } 
            }
            
        }
        
        if( enggSettingsList.size() > 0 ) {
            updateProgramManagerOnEngineering(enggSettingsList,mapOfSeetings,mapOfAccounts);
        }
        
        if( enggList.size() > 0 ) {
            updateProgramManagerforOtherAccounts(enggList);
        }

        
    }  
    
    public static void updateProgramManagerOnEngineering(List<Engineering__c> newList,Map<String,list<Engineering_Owner_Assignments__c>> mapOfSeetings,Map<Id,String> mapOfAccounts)
    {
        List<Id> accountIds = new List<Id>();
        
        for(Engineering__c   engg : newList ) 	
        {	
            if( engg.Account_Name__c != null  )	
            {	
                accountIds.add(engg.Account_Name__c);	
            }	
        }
        
        
       
            System.debug('newList=>'+newList);	
            list<Engineering_Owner_Assignments__c> customSettings = [SELECT Id, Name, Account_Name__c, Assignment_Order__c, Completed__c, 
                                                                              Current_Case_Count__c, Number_Of_Cases__c, User_Id__c, User_Name__c 
                                                                              FROM Engineering_Owner_Assignments__c WHERE Deactivate__c  = false
                                                                              ORDER BY Assignment_Order__c ASC];	
            
            
            for(Engineering__c  engg : newList)
            {
                String accName =   mapOfAccounts.get( engg.Account_Name__c );
                if( mapOfSeetings.containsKey(accName) )
                {
                    list<Engineering_Owner_Assignments__c> singleAccountCustomSetting = mapOfSeetings.get(accName);
                    for(Engineering_Owner_Assignments__c  customSetting: singleAccountCustomSetting)	
                    {
                        if( ! customSetting.Completed__c ) 	
                        {	
                            engg.Program_Manager__c =  customSetting.User_Name__c;
                            engg.OwnerId = customSetting.User_Id__c;
                            if(  customSetting.Number_Of_Cases__c > 0 )
                            {
                                customSetting.Current_Case_Count__c = customSetting.Current_Case_Count__c + 1;
                                if( customSetting.Current_Case_Count__c == customSetting.Number_Of_Cases__c || customSetting.Current_Case_Count__c > customSetting.Number_Of_Cases__c) 	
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
            
            list<Engineering_Owner_Assignments__c> updateSetttings = new list<Engineering_Owner_Assignments__c>();
            for(String key :  mapOfSeetings.keySet() )
            {
                list<Engineering_Owner_Assignments__c> existing = mapOfSeetings.get(key);
                updateSetttings.addAll(existing);
            }
            if( updateSetttings.size() > 0 )
            {
                update updateSetttings;
            }
            
            
        
    }
    
    
    
    public static void updateProgramManagerforOtherAccounts(List<Engineering__c> newList) {
                
        Map<Id ,Account> mapOfAccounts = new Map<Id ,Account>();
        list<Account> accs = [Select id, name, Account_type__c,Program_Manager_Owner__c,Program_Manager_Owner__r.Name  From Account WHERE Account_Type__c='Carrier'];
        for(Account acc:accs)
        {
            mapOfAccounts.put( acc.Id , acc );
        }
        
        
        for(Engineering__c  engg : newList) {
            
            if( engg.Account_Name__c != null && mapOfAccounts.ContainsKey( engg.Account_Name__c )  && (engg.CAT_Code__c == null || engg.CAT_Code__c == '')  ) {
                Account acc = mapOfAccounts.get( engg.Account_Name__c );
                if( acc.Program_Manager_Owner__c != null ) {
                    engg.Program_Manager__c = acc.Program_Manager_Owner__r.Name;
                    engg.OwnerId = acc.Program_Manager_Owner__c;
                }
                
                
            }
            
        }
        
    }
    /*
     * This below code is for the auto program manager assignment on american integrity
     * 
     * 
 /*   public static void updateProgramManagerUsingSettings(List<Engineering__c> newList,Map<String,list<Engineering_Program_Manager_Assignment__c>> mapOfSeetings,Map<Id,String> mapOfAccounts) {
        
        
     
     for(Engineering__c  engg : newList) 
     {
         if( mapOfAccounts.containsKey(engg.Account_Name__c) )
         {
             String accName =   mapOfAccounts.get( engg.Account_Name__c );
             if( mapOfSeetings.containsKey(accName) )
             {
                 list<Engineering_Program_Manager_Assignment__c> singleAccountCustomSetting = mapOfSeetings.get(accName);
                 for(Engineering_Program_Manager_Assignment__c  customSetting : singleAccountCustomSetting)
                 {
                     if( ! customSetting.Completed__c ) 
                     {
                         engg.Program_Manager__c =  customSetting.User_Name__c;
                         engg.OwnerId = customSetting.User_Id__c;
                         
                         customSetting.Current_Case_Count__c = customSetting.Current_Case_Count__c + 1;
                         
                         if( customSetting.Current_Case_Count__c == customSetting.Number_Of_Cases__c ) 
                         {
                             customSetting.Completed__c = true;
                         }
                         singleAccountCustomSetting = refreshCustomSettings(singleAccountCustomSetting);
                         break;
                         
                     }
                 }
                }
            }
          
            
        }
     
     list<Engineering_Program_Manager_Assignment__c> updateSetttings = new list<Engineering_Program_Manager_Assignment__c>();
     for(String key :  mapOfSeetings.keySet() )
     {
         list<Engineering_Program_Manager_Assignment__c> singleAccountCustomSetting = mapOfSeetings.get(key);
         updateSetttings.addAll(singleAccountCustomSetting);
     }
     if( updateSetttings.size() > 0 )
     {
         update updateSetttings;
     }
     
 }*/
    
    public static list<Engineering_Owner_Assignments__c> refreshCustomSettings(list<Engineering_Owner_Assignments__c> customSettings)
    {
        Boolean allCompleted = true;
        for( Engineering_Owner_Assignments__c  customSetting:customSettings )
        {
            if( customSetting.Completed__c == false ) {
                allCompleted = false;
            }
        }
        
        if(allCompleted) {
            for( Engineering_Owner_Assignments__c  customSetting:customSettings )
            {
                customSetting.Current_Case_Count__c = 0;
                customSetting.Completed__c = false;
            } 
        }
        
        
        return customSettings;
    }
    
    
    
    
    
}