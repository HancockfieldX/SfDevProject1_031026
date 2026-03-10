global class ReportingBatchHelper  implements Database.Batchable<Case> , Database.Stateful , Database.AllowsCallouts{
    
    List<Case> newList = new List<Case>();
    Map<Id, Case> oldMap = new Map<Id, Case>();
    
    global ReportingBatchHelper(List<Case> newList1, Map<Id, Case> oldMap1)
    {
        newList = newList1;
        oldMap = oldMap1;
    }
    
    global  list<Case> start(Database.BatchableContext bc)
    {
        return newList; 
    }
    
    global  void execute(Database.BatchableContext BC,  list<Case>  cases)
    {
        list<String> caseIds = new list<String>();
        list<Reporting_Inventory_Milestone__c> oldRIMforUpdate = new list<Reporting_Inventory_Milestone__c>(); 
        list<Reporting_Inventory_Milestone__c> listOfRIM = new list<Reporting_Inventory_Milestone__c>();
        Map<String,list<Reporting_Inventory_Milestone__c>> mapOfRIM = new Map<String,list<Reporting_Inventory_Milestone__c>>();
        for(Case cs:newList)
        {
            caseIds.add(cs.Id);
        }
      
        list<Reporting_Inventory_Milestone__c> oldRIMs = [SELECT Id, Name, Case__c, Reassigned__c, Date_and_Time__c,Case_Program_Manager__c,
                                                          Program_Manager__c
                                                                FROM Reporting_Inventory_Milestone__c
                                                                WHERE Case__c in :caseIds 
                                                           AND Reassigned__c =false ];
        for(Reporting_Inventory_Milestone__c oldRIM:oldRIMs)
        {
            if( oldRIM.Program_Manager__c != oldRIM.Case_Program_Manager__c )
            {
                if(mapOfRIM.keySet().contains(oldRIM.Case__c))
                {
                    list<Reporting_Inventory_Milestone__c> rimlist =  mapOfRIM.get(oldRIM.Case__c);
                    rimlist.add(oldRIM);
                    mapOfRIM.put(oldRIM.Case__c, rimlist);
                    
                }
                else
                {
                    list<Reporting_Inventory_Milestone__c> rimlist =  new  list<Reporting_Inventory_Milestone__c>();
                    rimlist.add(oldRIM);
                    mapOfRIM.put(oldRIM.Case__c, rimlist);
                }
            }
            
        }
        
        for(Case cs:newList)
        {
            
            // Creating and updating Reporting_Inventory_PM__c from here
            Case oldcase = oldMap.get(cs.Id);
            System.debug('Program_Manager__c'+cs.Program_Manager__c);
            System.debug('old Program_Manager__c'+oldcase.Program_Manager__c);
            System.debug('PRN_Claim_Status__c'+cs.PRN_Claim_Status__c);
            System.debug('old PRN_Claim_Status__c'+oldcase.PRN_Claim_Status__c);
            if( cs.Program_Manager__c != null && cs.Program_Manager__c != oldcase.Program_Manager__c )
            {
                Reporting_Inventory_Milestone__c rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id;
                rim.Date_and_Time__c = DateTime.now();
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.Reporting_Type__c = 'Program Manager';
                rim.User__c = UserInfo.getName();
                rim.New_Value__c = cs.Program_Manager__c;
                rim.Old_Value__c = oldcase.Program_Manager__c;
                if(  oldcase.Program_Manager__c != null  && mapOfRIM.keySet().contains(cs.id) )   
                {
                    list<Reporting_Inventory_Milestone__c> ripmlist =  mapOfRIM.get(cs.id);
                    oldRIMforUpdate.addAll(ripmlist);                    
                }
                listOfRIM.add(rim);
                
            }
            
            // Creating Reporting_Inventory_Milestone__c from here
            if( oldcase.PRN_Claim_Status__c == 'Estimate in QA' && cs.PRN_Claim_Status__c != oldcase.PRN_Claim_Status__c )
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.New_Value__c = cs.PRN_Claim_Status__c;
                rim.Old_Value__c = oldcase.PRN_Claim_Status__c;
                if( cs.PRN_Claim_Status__c.equalsIgnoreCase('QA Rejected') )
                {
                    rim.Reporting_Type__c = 'QA Rejected';
                }
                else if( cs.PRN_Claim_Status__c.equalsIgnoreCase('QA Revisions Pending') )
                {
                    rim.Reporting_Type__c = 'QA Revised';
                }
                else
                {
                    if(cs.Assignment_Entered_QA__c != null)
                    {
                       // Date AssignmentDate = Date.valueOf(cs.Assignment_Entered_QA__c);
                        System.debug('now=>'+DateTime.now().getTime());
                        System.debug('now=>'+cs.Assignment_Entered_QA__c.getTime());
                        Long t1 = DateTime.now().getTime() ;
                        Long t2 =  cs.Assignment_Entered_QA__c.getTime() ;
                        Long milliseconds = t1 - t2;
                        Long seconds = milliseconds / 1000;
                        Long minutes = seconds / 60;
                        Decimal hours = minutes / 60;
                        Decimal  diff = hours/24;
                        System.debug('diff of seconds=>'+seconds);
                        System.debug('diff of hours=>'+hours); 
                        System.debug('diff=>'+diff);
                        rim.Cycle_time_in_Days__c = diff;
                        System.debug('Cycle_time_in_Days__c=>'+rim.Cycle_time_in_Days__c);
                    }
                    rim.Reporting_Type__c = 'QA Approved';
                }
                listOfRIM.add(rim);
            }
            if( cs.PRN_Claim_Status__c == 'Awaiting Payment' && cs.PRN_Claim_Status__c != oldcase.PRN_Claim_Status__c )
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'Invoiced';
                rim.New_Value__c = cs.PRN_Claim_Status__c;
                rim.Old_Value__c = oldcase.PRN_Claim_Status__c;
                listOfRIM.add(rim);
            }
            if( cs.PRN_Claim_Status__c == 'Estimate in QA' && cs.PRN_Claim_Status__c != oldcase.PRN_Claim_Status__c )
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'Estimate in QA';
                rim.New_Value__c = cs.PRN_Claim_Status__c;
                rim.Old_Value__c = oldcase.PRN_Claim_Status__c;
                listOfRIM.add(rim);
            }
            if( cs.PRN_Claim_Status__c == 'Pending Client Approval' && cs.PRN_Claim_Status__c != oldcase.PRN_Claim_Status__c )
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'Pending Client Approval';
                rim.New_Value__c = cs.PRN_Claim_Status__c;
                rim.Old_Value__c = oldcase.PRN_Claim_Status__c;
                listOfRIM.add(rim);
            }
            if( cs.PRN_Claim_Status__c == 'Estimate Approved' && cs.PRN_Claim_Status__c != oldcase.PRN_Claim_Status__c )
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'Estimate Approved';
                rim.New_Value__c = cs.PRN_Claim_Status__c;
                rim.Old_Value__c = oldcase.PRN_Claim_Status__c;
                listOfRIM.add(rim);
            }
            if( cs.PRN_Claim_Status__c == 'Closed' && cs.PRN_Claim_Status__c != oldcase.PRN_Claim_Status__c )
            {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'Closed Case';
                rim.New_Value__c = cs.PRN_Claim_Status__c;
                rim.Old_Value__c = oldcase.PRN_Claim_Status__c;
                listOfRIM.add(rim);
            }
            if( (cs.Status == 'Internal QA' || oldcase.Status == 'Internal QA') && cs.Status != oldcase.Status ) {
                Reporting_Inventory_Milestone__c  rim = new Reporting_Inventory_Milestone__c();
                rim.Case__c = cs.Id; 
                rim.QA_Reviewer__c = cs.QA_Reviewer__c;
                rim.Program_Manager__c = cs.Program_Manager__c;
                rim.User__c = UserInfo.getName();
                rim.Date_and_Time__c = DateTime.now();
                rim.Reporting_Type__c = 'Estimate Approved';
                rim.New_Value__c = cs.Status;
                rim.Old_Value__c = oldcase.Status;
                listOfRIM.add(rim);
            }
            
        } 
        
        if( oldRIMforUpdate.size()>0 )
        {
            for(Reporting_Inventory_Milestone__c oldRIM:oldRIMforUpdate)
            {
                oldRIM.Reassigned__c = true;
            }
            update oldRIMforUpdate;
        }
        if(listOfRIM.size()>0 )
        {
            insert listOfRIM;
        }
        
    }
    
    global  void finish(Database.BatchableContext BC)
    {
        
    }
    
}