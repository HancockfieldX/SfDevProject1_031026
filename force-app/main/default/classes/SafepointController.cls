public without sharing  class SafepointController {
    
    @AuraEnabled
    public static String getCases()
    {
        String query = 'SELECT Id,';
        List<Schema.FieldSetMember> fieldSetMemberList =  SafepointController.readFieldSet('Safeoint_list_view','Managed_Repair_Network__c');
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
        }
        query = query.removeEndIgnoreCase(',');
        query = query + ' FROM Managed_Repair_Network__c WHERE Accounts__r.Name=\'Safepoint Insurance Company\'';
            list<sObject> mrns = Database.query(query);
       
        System.debug('mrns'+mrns);
        String response  = JSON.serialize( mrns );
        
        return response;
        
    }
    
    @AuraEnabled
    public static String getEnggCases()
    {
        String query = 'SELECT Id,';
        List<Schema.FieldSetMember> fieldSetMemberList =  SafepointController.readFieldSet('Safeoint_list_view','Engineering__c');
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
        }
        query = query.removeEndIgnoreCase(',');
        query = query + ' FROM Engineering__c WHERE Account_Name__r.Name=\'Safepoint Insurance Company\'';
        list<sObject> mrns = Database.query(query);
        /*list<Engineering__c> mrns = [SELECT Id, Name, Claim_Number__c, Status__c, PRN_Claim_Status__c, Type_of_Loss__c, CreatedDate, Date_of_Loss__c,Account_Name__r.Name,
                                     Date_and_Time_Engineer_Accepted__c,Date_and_Time_Assigned_to_Engineer__c,Policyholder_Owner_Name__c,Service_Requested__c
                                     ,Selected_Engineering_Firm__c,Selected_Engineering_Firm__r.Name,Adjuster_Name__c,case__r.Program_Manager__c,Date_Received_From_Carrier__c,
                                     Date_and_Time_Inspection_Set__c,Date_and_Time_of_Inspection__c,Date_and_Time_Report_Received__c,
                                     case__r.Invoice_Amount__c,Invoice_Number__c,case__r.Invoice_Roll_Up_Status__c,Rate__c
                                     FROM Engineering__c 
                                     WHERE Account_Name__r.Name='Safepoint Insurance Company'];*/
        System.debug('mrns'+mrns);
        String response  = JSON.serialize( mrns );
        
        return response;
        
    } 
    
    @AuraEnabled
    public static String getSortedEnggCases(String sortedBy,String sortedDirection,String searchKey)
    {
        String query = 'SELECT Id,';
        List<Schema.FieldSetMember> fieldSetMemberList =  SafepointController.readFieldSet('Safeoint_list_view','Engineering__c');
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
        }
        query = query.removeEndIgnoreCase(',');
        query = query + ' FROM Engineering__c WHERE Account_Name__r.Name=\'Safepoint Insurance Company\'';
        if(searchKey != null && searchKey != '')
        {
            searchKey = '%'+searchKey+'%';
            query = query +' AND ( Name like \''+searchKey+'\' OR Claim_Number__c like \''+searchKey+'\' OR Status__c like \''+searchKey+'\' OR Adjuster_Name__c like \''+searchKey+'\' OR Service_Requested__c like \''+searchKey+'\' OR Selected_Engineering_Firm__r.Name like \''+searchKey+'\')';
            
        }
        if(sortedDirection.equalsIgnoreCase('desc') )
        {
            sortedDirection = ' DESC NULLS LAST';
        }
        query = query +' ORDER BY  '+sortedBy+'  '+sortedDirection;
        list<Engineering__c> enggs = Database.query(query);
        System.debug('enggs'+enggs);
        String response  = JSON.serialize( enggs );
        
        return response;
        
    }
    
    @AuraEnabled
    public static String getSearchedEnggCases(String searchKey)
    {
        searchKey = '%'+searchKey+'%';
        String query = 'SELECT Id,';
        List<Schema.FieldSetMember> fieldSetMemberList =  SafepointController.readFieldSet('Safeoint_list_view','Engineering__c');
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
        }
        query = query.removeEndIgnoreCase(',');
        query = query + ' FROM Engineering__c WHERE Account_Name__r.Name=\'Safepoint Insurance Company\'';
        query = query +' AND ( Name like \''+searchKey+'\' OR Claim_Number__c like \''+searchKey+'\' OR Status__c like \''+searchKey+'\' OR Adjuster_Name__c like \''+searchKey+'\' OR Case__r.Program_Manager__c like \''+searchKey+'\' OR Selected_Engineering_Firm__r.Name like \''+searchKey+'\')';
        
        list<Engineering__c> enggs = Database.query(query);
        System.debug('enggs'+enggs);
        String response  = JSON.serialize( enggs );
        
        return response;
        
    }
    
    @AuraEnabled
    public static String getSingleEnggCases(String recordId)
    {
        String response  = null; 
        list<Engineering__c> mrns = [SELECT AI_Adjuster_Comments__c, Account_Name__c, Adjuster_Email__c, Contact_Name__r.Name,AI_Created_Date__c,AI_Spin_Loss_Description__c, 
                                     Adjuster_Name__c, Adjuster_Phone__c, Age__c, Age_of_Home__c, Aging_of_Accepted__c, Aging_of_Inspection__c, Aging_of_Received__c,
                                     Approved_Budget_Amount__c, Assignment_Sent_SLA__c, Case__c, Causation_Claim__c, City__c, Claim_Number__c, 
                                     Claim_Reported_Date__c, Claim__c, Community_User__c, Contact_Email__c, Contact_Name__c, Contact_Phone__c, County__c, CreatedById,
                                     CreatedDate, Date_Carrier_Returned_For_Edits__c, Date_Corrected_Report_Sent_To_Carrier__c, 
                                     Date_Eng_Returned_After_Quality_Changes__c, Date_Engineer_Report_Sent__c, Date_Received_From_Carrier__c, Date_Rejected__c, 
                                     Date_Returned_Internal_QA__c, Date_Sent_Internal_QA__c, Date_Sent_to_Engineer_For_Quality_Reason__c, Date_Time_Closed__c, 
                                     Date_Time_Opened__c, Date_and_Time_Assigned_to_Engineer__c, Date_and_Time_Cancelled__c, Date_and_Time_Engineer_Accepted__c, 
                                     Date_and_Time_Inspection_Changed_Reason__c, Date_and_Time_Inspection_Set__c, Date_and_Time_Report_Received__c,
                                     Date_and_Time_of_Inspection__c, Date_of_Loss__c, Days_to_Inspection_SLA__c,  
                                     Description_of_Loss_Area_s_Impacted__c, Does_this_request_require_expedited_serv__c, Endorsement__c, 
                                     Engg_Update_Field_Data_Loading__c, EngineeringReportContentID__c, Engineering_Contact__c,Engineering_Contact__r.Name, Engineering_Report_Content_ID__c, 
                                     Entitlement_Name__c, Entitlement_Process_Start_Time__c, Entitlement__c, Escalation_Start_Date__c,Escalation_Resolved_Date__c,
                                     Escalation__c, Firm_Accepted_SLA__c,  Full_Bill_Information__c, Full_Invoice_Information__c, Id,
                                     If_Other_Service_Required_Please_Describ__c, If_Represented_By_Which_Party__c, If_more_than_one_service_required_pleas__c, 
                                     If_other_please_describe__c, Inspection_Not_Set__c, Inspection_Set_SLA__c, Insurance_Carrier__c, 
                                     Invoice_Due_Date__c, Invoice_Number__c, Invoice_Received__c, Invoice_Sent__c, IsDeleted, Is_the_Claim_Reported_After_90_Days__c,
                                     Is_there_a_pre_approved_budget__c, Is_there_a_pre_approved_budget_for_this__c, Language__c, Large_Loss__c, LastActivityDate,
                                     LastModifiedById, LastModifiedDate, LastReferencedDate, LastViewedDate, Lightning_Email_Template__c, Managed_Repair_Network__c, 
                                     Management_Case_Lock__c, Manager_Authorization__c, Manager_Name__c, MileStone_Name__c, Milestone_Status__c, Name, Origin__c,
                                     Other_Loss_Type__c, Output_desired__c, OwnerId, Owner_Name__c, PRN_Claim_Status__c, Parent_Id__c, 
                                     Please_outline_questions_you_would_like__c, Plumbing_Last_Updated__c, Point_of_Contact_Email__c, 
                                     Point_of_Contact_If_Different_From_Poli__c, Point_of_Contact_Phone_Number__c, Point_of_Contact__c,
                                     Policyholder_Mobile_Phone__c, Policyholder_Owner_Name__c, Policyholder_Point_of_Contact_Email__c,
                                     Policyholder_Point_of_Contact_Phone_Numb__c, Policyholder_Work_Phone__c, Quality_Issues_found__c, Rate__c, Reassigned_Date__c,
                                     Received_to_Report_Delivered_SLA__c,  Red_Flag_Automation__c, Rejected_Reason__c,Red_Flag_Automation_Check__c, 
                                     Remove_Engineering_Firm_Filter__c, Report_Received_SLA__c, Report_in_Review__c, Representative_Email_2__c, Representative_Email__c,
                                     Representative_Name_2__c, Representative_Name__c, Representative_Phone_Number_2__c, Representative_Phone_Number__c, Roof_Age__c,
                                     Roof_Type__c, Root_Consulting_Automation__c,  Secondary_Policyholder_Owner_Name__c, Selected_Carrier_Filter__c,
                                     Selected_Engineering_Firm__c, Service_Requested__c, Start_Date__c, State__c, Status__c, Stopped_Since__c, Stopped__c, 
                                     Street_Address__c,  Supporting_Services__c, SystemModstamp, Target_Date__c,
                                     Task_Due_Date__c, Trenching_Related__c, Turn_Off_Pending_Report_Automation__c, Turn_off_Assignment_Accepted_Automation__c, 
                                     Turn_off_Assignment_Referral_Automation__c, Turn_off_Engineer_Report_Automation__c, Turn_off_Inspection_Set_Email_Automation__c,
                                     Turn_off_Waiting_For_Customer_Automation__c, Type_of_Loss__c, Unstop_Date__c, Vendor_Services_Requested__c, Web_Email__c,
                                     Zip_code__c,case__r.Invoice_Amount__c,Invoice_Roll_Up_Status__c,Selected_Engineering_Firm__r.Name,Requestor_Name__c,Requestor_Detail__c,
                                     Date_and_time_of_pre_inspection_call__c,Date_and_time_of_post_inspection_call__c,Is_this_Single_Cause_or_Multi_Cause__c
                                     FROM Engineering__c
                                     WHERE Account_Name__r.Name='Safepoint Insurance Company'  AND  id=:recordId];
        System.debug('recordId'+recordId);
        if( mrns.size()>0 )
        {
            response  = JSON.serialize( mrns[0] ); 
        }
        
        
        return response;
    }
    
    @AuraEnabled
    public static String getSingleCases(String recordId)
    {
        String response  = null; 
        list<Managed_Repair_Network__c> mrns = [SELECT Id, Name, MFN__c, Claim__c, Program_Manager__c, Task_Owner__c,Invoice_Number__c,
                                                Claim_Job_Type__c, CreatedDate,Accounts__c,Invoice_Roll_Up_Status__c,Rate__c,Acount_Name__c,
                                                PRN_Claim_Status__c,Task_Due_Date__c,Created_Date__c,Work_Plan__c,Date_of_Loss__c,Type_of_Loss__c,
                                                Adjuster_Name__c,Service_Provider__r.Name,Adjuster_Phone__c,Description_of_Loss_Area_s_Impacted__c,
                                                Representative_Name__c,Adjuster_Email__c,Reassigned_Date__c,Link_to_Claim_System__c,Representative_Phone_Number__c,
                                                Accounts__r.Name,Insurance_Carrier__c,CAT_Code__c,Policyholder_Owner_Name__c,Policyholder_Point_of_Contact_Email__c,
                                                Secondary_Policyholder_Owner_Name__c,Policyholder_Phone__c,Street_Address__c,Policyholder_Mobile_Phone__c,City__c,
                                                State__c,County__c,Zip_Code__c,Project_Manager_Email__c,Estimate_Amount__c,Job_Completed_Date__c,Requestor_Name__c,Requestor_Detail__c,
                                                Assignment_Entered_Queue__c,Job_Started_Date__c,Date_and_Time_Vendor_Accepted__c,JobStartedUserDate__c,Initial_Contact_Date__c,
                                                Estimate_Uploaded__c,QA_Approval_Date__c,Job_Sold_Date__c,Reassignment__c,Job_Not_Sold_Date__c,Job_Not_Sold_Reason__c,
                                                Project_Manager__c,Project_Manager_Phone__c,Date_and_Time_Rejected__c,Scheduled_Inspection_Date__c,Date_and_Time_of_Inspection__c
                                                FROM Managed_Repair_Network__c
                                                WHERE Accounts__r.Name='Safepoint Insurance Company'  AND  id=:recordId];
        System.debug('recordId'+recordId);
        if( mrns.size()>0 )
        {
            response  = JSON.serialize( mrns[0] ); 
        }
        
        
        return response;
    }
    
    @AuraEnabled
    public static String getSortedCases(String sortedBy,String sortedDirection,String searchKey)
    {
        
        String query = 'SELECT Id,';
        List<Schema.FieldSetMember> fieldSetMemberList =  SafepointController.readFieldSet('Safeoint_list_view','Managed_Repair_Network__c');
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
        }
        query = query.removeEndIgnoreCase(',');
        query = query + ' FROM Managed_Repair_Network__c WHERE Accounts__r.Name=\'Safepoint Insurance Company\'';
        if(searchKey != null && searchKey != '')
        {
            searchKey = '%'+searchKey+'%';
            query = query +' AND ( Name like \''+searchKey+'\' OR Claim__c like \''+searchKey+'\' OR Program_Manager__c like \''+searchKey+'\' OR Service_Provider__r.Name like \''+searchKey+'\' OR Claim_Job_Type__c like \''+searchKey+'\' OR PRN_Claim_Status__c like \''+searchKey+'\')';
            
        }
        if(sortedDirection.equalsIgnoreCase('desc') )
        {
            sortedDirection = ' DESC NULLS LAST';
        }
        query = query +' ORDER BY  '+sortedBy+'  '+sortedDirection;
        System.debug('query'+' AND ( Name like \''+searchKey+'\' OR Claim__c like \''+searchKey+'\' OR Program_Manager__c like \''+searchKey+'\' OR Service_Provider__r.Name like \''+searchKey+'\') ');
        list<Managed_Repair_Network__c> mrns = Database.query(query);
        System.debug('mrns'+mrns);
        String response  = JSON.serialize( mrns );
        
        return response;
        
    }
    
    @AuraEnabled
    public static String getSearchedCases(String searchKey)
    {
        searchKey = '%'+searchKey+'%';
        String query = 'SELECT Id,';
        List<Schema.FieldSetMember> fieldSetMemberList =  SafepointController.readFieldSet('Safeoint_list_view','Managed_Repair_Network__c');
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
        }
        query = query.removeEndIgnoreCase(',');
        query = query + ' FROM Managed_Repair_Network__c WHERE Accounts__r.Name=\'Safepoint Insurance Company\'';
        query = query +' AND ( Name like \''+searchKey+'\' OR Claim__c like \''+searchKey+'\' OR Program_Manager__c like \''+searchKey+'\' OR Service_Provider__r.Name like \''+searchKey+'\' OR Claim_Job_Type__c like \''+searchKey+'\' OR PRN_Claim_Status__c like \''+searchKey+'\')';
        
        list<Managed_Repair_Network__c> mrns = Database.query(query);
        System.debug('mrns'+mrns);
        String response  = JSON.serialize( mrns );
        
        return response;
        
    }
    
    @AuraEnabled
    public static String getEnggNotesHistory(String recordId)
    {
        String response = '';
        list<Engineering__c> enggs = [SELECT Id FROM Engineering__c WHERE id=:recordId];
        if(enggs.size()>0)
        {
            Set<Id> recIds= new Set<Id>(); 
            recIds.add(enggs[0].Id); //include all the contact ids for which you need to retrieve content note
            Set<Id> contentDocumentIds = new Set<Id>();
            //get all contentdocumentids so that you can query on contentnote
            for(ContentDocumentLink conDoc : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :recIds]){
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
    public static String getMRNNotesHistory(String recordId)
    {
        String response = '';
        list<Managed_Repair_Network__c> mrns = [SELECT Id FROM Managed_Repair_Network__c WHERE id=:recordId];
        if(mrns.size()>0)
        {
            Set<Id> recIds= new Set<Id>(); 
            recIds.add(mrns[0].Id); //include all the contact ids for which you need to retrieve content note
            Set<Id> contentDocumentIds = new Set<Id>();
            //get all contentdocumentids so that you can query on contentnote
            for(ContentDocumentLink conDoc : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :recIds]){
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
    
    public static List<Schema.FieldSetMember> readFieldSet(String fieldSetName, String ObjectName)
    {
        Map<String, Schema.SObjectType> GlobalDescribeMap = Schema.getGlobalDescribe(); 
        Schema.SObjectType SObjectTypeObj = GlobalDescribeMap.get(ObjectName);
        Schema.DescribeSObjectResult DescribeSObjectResultObj = SObjectTypeObj.getDescribe();
        
        //system.debug('====>' + DescribeSObjectResultObj.FieldSets.getMap().get(fieldSetName));
        
        Schema.FieldSet fieldSetObj = DescribeSObjectResultObj.FieldSets.getMap().get(fieldSetName);
        
        //List<Schema.FieldSetMember> fieldSetMemberList =  fieldSetObj.getFields();
        //system.debug('fieldSetMemberList ====>' + fieldSetMemberList);  
        return fieldSetObj.getFields(); 
    } 
    
    @AuraEnabled
    public static void updateEngg(String records){
        System.debug('records'+records);
        list<Engineering__c> enggs = new list<Engineering__c>();
        list<Object> objs = (list<Object>)JSON.deserializeUntyped(records);
        for(Object obj: objs)
        {
            Map<String,Object> mapOfEngg = (Map<String,Object>) obj;
            Engineering__c engg = new Engineering__c();
            for(String key: mapOfEngg.keySet())
            {
                if( key.equalsIgnoreCase('Safepoint_Manager_Approved__c') ) {
                    engg.put(key,Boolean.valueOf( mapOfEngg.get(key) ));
                }
                else {
                    engg.put(key,String.valueOf( mapOfEngg.get(key) ));
                }
                
            }
            enggs.add(engg);
        }
        System.debug('enggs'+enggs);
        if( enggs.size() >0 ) {
           update enggs; 
        }
        
    }
    
    @AuraEnabled
    public static Boolean isUserAuthorized() {
        Boolean authorized = false;
        String firstName = UserInfo.getFirstName();
        if( firstName.equalsIgnoreCase('Damian') ) {
            authorized = true;
        }
            
        return authorized;
    }
    
    
    
    @AuraEnabled
    public static void addNotes(String recordId, String note, String header )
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
            objCntNote.FirstPublishLocationId = recordId;  // ParentId
            insert objCntNote;
        }
        
    }
    
    
    @AuraEnabled
    public static void updateClaimJobType(String recordId, String jobType ) {
        Managed_Repair_Network__c mrn = new Managed_Repair_Network__c();
        mrn.Id = recordId;
        mrn.Claim_Job_Type__c = jobType;
        update mrn;
    }
    
    
}