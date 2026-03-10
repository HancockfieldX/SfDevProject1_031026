global class DuplicateCaseScript2  implements Database.Batchable<sObject>, Database.AllowsCallouts{

    
    global String query; 
    
    global DuplicateCaseScript2(String query1) 
    {
        query = query1;
    }
    
    
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        //String query = 'SELECT Id, CaseNumber, AccountId, Type, Status, Subject, ClosedDate, Claim_Number__c, Claim_Job_type__c, Claim__c, PRN_Claim_Status__c, Claim_Reported_Date__c, Claim_Length__c, Record_Type_Name__c, Invoice__c, Invoice_Number_MFN__c, QB_Invoice_Id__c, Full_Invoice_Information__c, Invoice_Count__c, Invoice_Sent__c,Vendor_Services_Requested__c,Updated_Duplicate3__c, Duplicate_Active__c FROM Case WHERE claim__c =:claim OR Claim_Number__c=:claimNumber';
        return  Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Case> caseList)  {
        Map<Id,Case>  mapofCaseRecs = new Map<Id,Case>();
        list<String> claimNumbers = new list<String>();
        list<String> claims = new list<String>();
        for(Case cs : caseList ) {
            String InvoiceNumberMFN = cs.Invoice_Number_MFN__c;
            if( InvoiceNumberMFN != null  && InvoiceNumberMFN != '') {
                InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(' ', '');
                InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(',', '');
            }
            
            if( InvoiceNumberMFN != null && InvoiceNumberMFN != ''   ) {
                cs.Duplicate_Active__c = 'Active'; 
                cs.Updated_Duplicate3__c = true;
                mapofCaseRecs.put(cs.Id,cs);
            }
            if( cs.Record_Type_Name__c == 'Managed Repair Network' ) {
                claims.add(cs.Claim__c);
            }
            else {
                claimNumbers.add(cs.Claim_Number__c);
            }
        }
        
       System.debug('claims =>'+claims);
        
        mapofCaseRecs.clear();
        
        
        list<Case> cases = [SELECT Id, CaseNumber,Status, AccountId, Claim_Job_type__c, Claim__c, PRN_Claim_Status__c, Record_Type_Name__c, Invoice__c,Vendor_Services_Requested__c, 
                            Invoice_Number_MFN__c, QB_Invoice_Id__c,Duplicate_Active__c,Engineering_Contact_Name__c,Selected_Engineering_Firm__r.Name,Case_Origins__c,Claim_Number__c
                            FROM Case  WHERE (Claim__c in :claims OR Claim_Number__c in :claimNumbers )  AND Updated_Duplicate2__c = false];
        
       System.debug('cases =>'+cases.size());
        Map<String,list<Case>>  mapofCases = new Map<String,list<Case>>();
        
        for(Case cs : cases ) {
            if( cs.Record_Type_Name__c == 'Managed Repair Network' ) {
                if( mapofCases.containsKey( cs.Claim__c ) ) {
                    list<Case> tempList = mapofCases.get(cs.Claim__c);
                    tempList.add(cs);
                    mapofCases.put( cs.Claim__c,tempList);
                }
                else {
                    list<Case> tempList = new list<Case>();
                    tempList.add(cs);
                    mapofCases.put( cs.Claim__c,tempList);
                }
            }
            else {
                if( mapofCases.containsKey( cs.Claim_Number__c ) ) {
                    list<Case> tempList = mapofCases.get(cs.Claim_Number__c);
                    tempList.add(cs);
                    mapofCases.put( cs.Claim_Number__c,tempList);
                }
                else {
                    list<Case> tempList = new list<Case>();
                    tempList.add(cs);
                    mapofCases.put( cs.Claim_Number__c,tempList);
                }
            }
        }
        System.debug('mapofCaseRecs ALD=>'+mapofCaseRecs);
        for(String claimNumber : mapofCases.KeySet() ) {
            list<Case> tempList = mapofCases.get(claimNumber);
            list<Case> tempList2 = new list<Case>();
            for(Case cs : tempList ) {
                if(  ( cs.Claim_Job_type__c != null && cs.Claim_Job_type__c.equalsIgnoreCase('Leak detection') )  ||  ( cs.Vendor_Services_Requested__c != null && cs.Vendor_Services_Requested__c.equalsIgnoreCase('Leak detection')  )  ) {
                    tempList2.add(cs); 
                }                   
            }
            
            Boolean isMRNExists = false;
            for(Case cs : tempList2 ) {
                if( cs.Record_Type_Name__c == 'Managed Repair Network' ) {
                    isMRNExists = true;
                }
            }
            
            if(!isMRNExists ) {
                for(Case cs : tempList2 ) {
                    if( cs.Selected_Engineering_Firm__r.Name == 'ALD' && cs.Engineering_Contact_Name__c == 'American Leak Detection') {
                       String InvoiceNumberMFN = cs.Invoice_Number_MFN__c;
                        if( InvoiceNumberMFN != null  && InvoiceNumberMFN != '') {
                            InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(' ', '');  InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(',', '');
                        }
                        
                        if( InvoiceNumberMFN != null && InvoiceNumberMFN != ''   ) {
                            cs.Duplicate_Active__c = 'Active';  cs.Updated_Duplicate3__c = true;  cs.Duplicate_Reason__c = ''; mapofCaseRecs.put(cs.Id,cs);
                        }
                        else {
                            cs.Duplicate_Active__c = 'Duplicate'; cs.Updated_Duplicate3__c = true;    cs.Duplicate_Reason__c = 'Submitted Into Wrong Workflow';
                            mapofCaseRecs.put(cs.Id,cs);
                        }
                    }
                }
                
            }
        }
        System.debug('mapofCaseRecs ALD=>'+mapofCaseRecs);
        for(String claimNumber : mapofCases.KeySet() ) {
            list<Case> tempList = mapofCases.get(claimNumber);
            list<Case> tempList2 = new list<Case>();
            for(Case cs : tempList ) {
                if(  ( cs.Claim_Job_type__c != null && cs.Claim_Job_type__c.equalsIgnoreCase('Ladder Assist') )  
                   ||  ( cs.Vendor_Services_Requested__c != null && cs.Vendor_Services_Requested__c.equalsIgnoreCase('Ladder Assist')  )  ) {
                    tempList2.add(cs); 
                }                   
            }
            
            for(Case cs : tempList2 ) { 
                Integer invoiceCount = 0 ;
                if( cs.Invoices__r != null ) {
                    list<Invoices__c> invoices = cs.Invoices__r; invoiceCount = invoices.size();
                }
                if( invoiceCount > 0 )  {
                    cs.Duplicate_Active__c = 'Duplicate';   cs.Duplicate_Reason__c = 'Submitted Into Wrong Workflow';
                    cs.Updated_Duplicate3__c = true;  mapofCaseRecs.put(cs.Id,cs);
                }
                else {
                    cs.Duplicate_Active__c = 'Active';  cs.Updated_Duplicate3__c = true;
                    mapofCaseRecs.put(cs.Id,cs);
                }
            }
            
        }
        System.debug('mapofCaseRecs ALD=>'+mapofCaseRecs);
        for(String claimNumber : mapofCases.KeySet() ) {
            list<Case> templist = mapofCases.get(claimNumber);
            list<Case> XactCases = new list<Case>();
            Set<String> CaseOrigins = new Set<String>();
            for(Case cs : templist ) {
                if( cs.Case_Origins__c == 'Xact API'  || cs.Case_Origins__c  == 'Symbility API' ) {
                    XactCases.add(cs);
                }
            }
            for(Case cs : XactCases ) {
                if( cs.Case_Origins__c == 'Xact API'  || cs.Case_Origins__c  == 'Symbility API' ) {
                    CaseOrigins.add(cs.Case_Origins__c);
                }
            }
            
            
            if( CaseOrigins.size() > 1 && CaseOrigins.contains('Symbility API') ) {
                if( XactCases.size() > 1 )  {
                    Map<String,list<Case>>  mapofJobType = new Map<String,list<Case>>();
                    Map<String,list<Case>>  mapofDuplicate = new Map<String,list<Case>>();
                    for(Case cs : XactCases ) {
                        if( cs.Record_Type_Name__c == 'Managed Repair Network' ) {
                            if( mapofJobType.containsKey( cs.Claim_Job_type__c ) ) {
                                list<Case> tempList2 = mapofJobType.get(cs.Claim_Job_type__c);
                                tempList2.add(cs);  mapofJobType.put( cs.Claim_Job_type__c,tempList2);
                            }
                            else {
                                list<Case> tempList2 = new list<Case>();
                                tempList2.add(cs);
                                mapofJobType.put( cs.Claim_Job_type__c,tempList2);
                            } 
                        }
                        else {
                            if( mapofJobType.containsKey( cs.Vendor_Services_Requested__c ) ) {
                                list<Case> tempList2 = mapofJobType.get(cs.Vendor_Services_Requested__c);
                                tempList2.add(cs);   mapofJobType.put( cs.Vendor_Services_Requested__c,tempList2);
                            }
                            else {
                                list<Case> tempList2 = new list<Case>();
                                tempList2.add(cs);  mapofJobType.put( cs.Vendor_Services_Requested__c,tempList2);
                            } 
                        }
                        
                    }
                    
                    for( String jobType : mapofJobType.KeySet()  ) {
                        list<Case> tempList2 = mapofJobType.get(jobType);
                        for(Case cs : tempList2 ) {
                            if( cs.Case_Origins__c  == 'Symbility API' ) {
                                cs.Duplicate_Active__c = 'Active';
                                cs.Duplicate_Reason__c = '';
                                cs.Updated_Duplicate3__c = true;
                                mapofCaseRecs.put(cs.Id,cs);
                            }
                            else if(  cs.Case_Origins__c == 'Xact API' ) {
                                cs.Duplicate_Active__c = 'Duplicate'; 
                                cs.Updated_Duplicate3__c = true;
                                cs.Duplicate_Reason__c = 'Xact Provider Assigned on Symbility File';
                                mapofCaseRecs.put(cs.Id,cs);                        
                            }
                        }
                        
                    }
                }
               
            }
            
        }
        System.debug('mapofCaseRecs ALD=>'+mapofCaseRecs);
        if( mapofCaseRecs.keySet().size() > 0 ) {
             Database.update(mapofCaseRecs.values(), false);
        }
        
        mapofCaseRecs.clear();
        mapofCases.clear();
        
        cases = [SELECT Id, CaseNumber,Status, AccountId, Claim_Job_type__c, Claim__c,Claim_Number__c, PRN_Claim_Status__c, Record_Type_Name__c, Invoice__c,Vendor_Services_Requested__c, 
                 Invoice_Number_MFN__c, QB_Invoice_Id__c,Duplicate_Active__c,Engineering_Contact_Name__c,Selected_Engineering_Firm__r.Name,CreatedDate,Duplicate_Reason__c
                 FROM Case  WHERE (Claim__c in :claims OR Claim_Number__c in :claimNumbers )   AND Updated_Duplicate3__c = false];
        
        
        for(Case cs : cases ) {
            if( cs.Record_Type_Name__c == 'Managed Repair Network' ) {
                if( mapofCases.containsKey( cs.Claim__c ) ) {
                    list<Case> tempList = mapofCases.get(cs.Claim__c);
                    tempList.add(cs);  mapofCases.put( cs.Claim__c,tempList);
                }
                else {
                    list<Case> tempList = new list<Case>();
                    tempList.add(cs);   mapofCases.put( cs.Claim__c,tempList);
                }
            }
            else {
                if( mapofCases.containsKey( cs.Claim_Number__c ) ) {
                    list<Case> tempList = mapofCases.get(cs.Claim_Number__c);
                    tempList.add(cs);
                    mapofCases.put( cs.Claim_Number__c,tempList);
                }
                else {
                    list<Case> tempList = new list<Case>();
                    tempList.add(cs);
                    mapofCases.put( cs.Claim_Number__c,tempList);
                }
            }
            
        }
        
        Map<String,Map<String,list<Case>>>  mapofclaimNumbers = new Map<String,Map<String,list<Case>>>();
        for(String claimNumber : mapofCases.KeySet() ) {
            list<Case> tempList = mapofCases.get(claimNumber);
            if( tempList.size() > 1 ) {
                
                Map<String,list<Case>>  mapofJobType = new Map<String,list<Case>>();
                Map<String,list<Case>>  mapofDuplicate = new Map<String,list<Case>>();
                for(Case cs : tempList ) {
                    if( cs.Record_Type_Name__c == 'Managed Repair Network' ) {
                        if( mapofJobType.containsKey( cs.Claim_Job_type__c ) ) {
                            list<Case> tempList2 = mapofJobType.get(cs.Claim_Job_type__c);
                            tempList2.add(cs);
                            mapofJobType.put( cs.Claim_Job_type__c,tempList2);
                        }
                        else {
                            list<Case> tempList2 = new list<Case>();
                            tempList2.add(cs);
                            mapofJobType.put( cs.Claim_Job_type__c,tempList2);
                        } 
                    }
                    else {
                        if( mapofJobType.containsKey( cs.Vendor_Services_Requested__c ) ) {
                            list<Case> tempList2 = mapofJobType.get(cs.Vendor_Services_Requested__c);
                            tempList2.add(cs);
                            mapofJobType.put( cs.Vendor_Services_Requested__c,tempList2);
                        }
                        else {
                            list<Case> tempList2 = new list<Case>();
                            tempList2.add(cs);
                            mapofJobType.put( cs.Vendor_Services_Requested__c,tempList2);
                        } 
                    }
                    
                }
                
                for( String jobType : mapofJobType.KeySet()  ) {
                    list<Case> tempList2 = mapofJobType.get(jobType);
                    if( tempList2.size() > 1 ) {
                        Boolean allDuplicate = true;
                        for(Case cs : tempList2 ) {
                
                       String InvoiceNumberMFN = cs.Invoice_Number_MFN__c;
                        if( InvoiceNumberMFN != null  && InvoiceNumberMFN != '') {
                            InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(' ', '');
                            InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(',', '');
                        }
                        
                        
                            if( ( (cs.Record_Type_Name__c == 'Managed Repair Network' &&  cs.PRN_Claim_Status__c == 'Closed') || 
                                 (cs.Record_Type_Name__c == 'Engineering' &&  cs.Status == 'Closed')) &&  (InvoiceNumberMFN == null || InvoiceNumberMFN == '')  ) {
                                     cs.Duplicate_Active__c = 'Duplicate';     cs.Duplicate_Reason__c = 'Reassignment';
                                     cs.Updated_Duplicate3__c = true;
                                     mapofCaseRecs.put(cs.Id,cs);
                                 }
                            else {
                                cs.Duplicate_Active__c = 'Active';  cs.Duplicate_Reason__c = ''; cs.Updated_Duplicate3__c = true;
                                mapofCaseRecs.put(cs.Id,cs);
                                allDuplicate = false;
                            }
                        }
                        
                        if( allDuplicate ) {
                            Case latestCase = tempList2[0];
                            for(Case cs : tempList2 )  {
                                if( latestCase.CreatedDate < cs.CreatedDate ) {
                                    latestCase = cs;
                                }
                            }
                            latestCase.Duplicate_Active__c = 'Active'; latestCase.Duplicate_Reason__c = '';
                            latestCase.Updated_Duplicate3__c = true;
                            mapofCaseRecs.put(latestCase.Id,latestCase);
                        }
                        
                    }
                    else if( tempList2.size() == 1 ) {
                        tempList2[0].Duplicate_Active__c = 'Active';  tempList2[0].Duplicate_Reason__c = '';
                        tempList[0].Updated_Duplicate3__c = true;
                        mapofCaseRecs.put(tempList2[0].Id,tempList2[0]);
                    }
                } 
            }
            else if( tempList.size() == 1 ) {
                tempList[0].Duplicate_Active__c = 'Active';  tempList[0].Updated_Duplicate3__c = true;
                mapofCaseRecs.put(tempList[0].Id,tempList[0]);
            }
        }
        System.debug('cases =>'+cases.size());
        if( mapofCaseRecs.size() > 0 ) {
            Database.update(mapofCaseRecs.values(), false);
        }
        
        
        mapofCaseRecs.clear();
        mapofCases.clear();
        
        cases = [SELECT Id, CaseNumber,Status, AccountId, Claim_Job_type__c, Claim__c,Claim_Number__c, PRN_Claim_Status__c, Record_Type_Name__c, Invoice__c,Vendor_Services_Requested__c, 
                 Invoice_Number_MFN__c, QB_Invoice_Id__c,Duplicate_Active__c,Engineering_Contact_Name__c,Selected_Engineering_Firm__r.Name,CreatedDate,Duplicate_Reason__c
                 FROM Case  WHERE (Claim__c in :claims OR Claim_Number__c in :claimNumbers ) ];
       
        System.debug('cases =>'+cases.size());
        
        for(Case cs : caseList ) {
            String InvoiceNumberMFN = cs.Invoice_Number_MFN__c;
            if( InvoiceNumberMFN != null  && InvoiceNumberMFN != '') {
                InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(' ', '');
                InvoiceNumberMFN = InvoiceNumberMFN.replaceAll(',', '');
            }
            
            if( InvoiceNumberMFN != null && InvoiceNumberMFN != ''   ) {
                cs.Duplicate_Active__c = 'Active'; 
                cs.Updated_Duplicate2__c = true;
                mapofCaseRecs.put(cs.Id,cs);
            }
        }
        
        System.debug('mapofCaseRecs=>'+mapofCaseRecs);
         if( mapofCaseRecs.size() > 0 ) {
             Database.update(mapofCaseRecs.values(), false);
        }
        
        
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
}