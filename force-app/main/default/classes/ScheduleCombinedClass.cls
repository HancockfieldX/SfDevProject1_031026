global class ScheduleCombinedClass   implements Schedulable {

     global void execute(SchedulableContext sc) 
     {
        //Scheduled to run CDS api 
        CDSWebService.runCDSAPI();
         
         //Schedule Cases Vendors ( to mark Vendor_Assignment_File_Issue_Refresh__c to false )
         CasesVendors();
         
         //Schedule Safepoint Photo Sheet 
         CaseFileEmail();
         
     }
    
    
    
    public static void CasesVendors()
    {
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        list<Case> cases = [SELECT Id,Vendor_Assignment_File_Issue_Refresh__c FROM Case 
                            WHERE RecordTypeId=:mrnRecordTypeId AND Vendor_Assignment_File_Issue_Refresh__c=true Limit 30 for Update];
        for(Case cs:cases)
        {
            cs.Vendor_Assignment_File_Issue_Refresh__c = false;
            
        }
        if(cases.size()>0)
        {
            update cases;
        }
    }
    
    
    
     public static void CaseFileEmail(){
         Integer fileSizeLimit = 25165824;
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        list<Case> cases = [SELECT Id, Send_Photo_Sheet_Scheduler__c,Photos_Sheet_Automation_Document_ID__c,Photos_Sheet_Automation_Master_list__c,
                            Photos_Sheet_Automation_Bad_list__c FROM Case 
                            WHERE RecordTypeId=:mrnRecordTypeId AND Send_Photo_Sheet_Scheduler__c=true Limit 2 FOR UPDATE];
        list<String> contentVersionIds = new list<String>();
        
        System.debug('cases'+cases);
        for(Case cs:cases)
        {
            
            if(cs.Photos_Sheet_Automation_Master_list__c != null )
            {
                list<String> docsIds = cs.Photos_Sheet_Automation_Master_list__c.split(',');
                contentVersionIds.addAll(docsIds);
            }
        }
        System.debug('contentVersionIds'+contentVersionIds);
        Map<ID, Integer> fileSizes = new Map<ID, Integer>();
        list<ContentDocument> contentDocs = [SELECT Id, Title, ContentSize FROM ContentDocument WHERE id in :contentVersionIds];
        for(ContentDocument contentDoc:contentDocs)
        {
            fileSizes.put(contentDoc.Id,contentDoc.ContentSize);
        }
        
        System.debug('fileSizes'+fileSizes);
        
        for(Case cs:cases)
        {
            if(cs.Photos_Sheet_Automation_Master_list__c != null )
            {
                Integer totalFilesize = 0;
                cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.removeEnd(',');
                cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.removeStart(',');
                list<String> docsIds = cs.Photos_Sheet_Automation_Master_list__c.split(',');
                for(String ids:docsIds)
                {
                    if( ids!=null && ids !='' &&  fileSizes.keySet().contains(ids) )
                    {
                        Integer filesize = fileSizes.get(ids);
                        if( filesize == 0 || filesize > fileSizeLimit ) {
                            cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.remove(ids);
                            cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.replaceAll(',,', ',');
                            cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.replaceAll(', ,', ',');
                            if(cs.Photos_Sheet_Automation_Bad_list__c == null)
                            {
                                cs.Photos_Sheet_Automation_Bad_list__c = ids;
                            }
                            else
                            {
                                cs.Photos_Sheet_Automation_Bad_list__c = cs.Photos_Sheet_Automation_Bad_list__c  + ',' +ids;
                            }  
                            
                        }else{
                            totalFilesize = totalFilesize +  filesize;
                            if( totalFilesize < fileSizeLimit )
                            {
                                cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.remove(ids);
                                cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.replaceAll(',,', ',');
                                cs.Photos_Sheet_Automation_Master_list__c = cs.Photos_Sheet_Automation_Master_list__c.replaceAll(', ,', ',');
                                if(cs.Photos_Sheet_Automation_Document_ID__c == null)
                                {
                                    cs.Photos_Sheet_Automation_Document_ID__c = ids;
                                }
                                else
                                {
                                    cs.Photos_Sheet_Automation_Document_ID__c = cs.Photos_Sheet_Automation_Document_ID__c  + ',' +ids;
                                }  
                            }
                            else {
                                totalFilesize = totalFilesize -  filesize;
                            }
                            
                            
                            
                        }
                    }
                }
                if(cs.Photos_Sheet_Automation_Master_list__c.length() < 10)
                {
                    cs.Photos_Sheet_Automation_Master_list__c = null;
                }
            }
            
            if(cs.Photos_Sheet_Automation_Document_ID__c != null  && cs.Photos_Sheet_Automation_Document_ID__c.length() > 10  ) {
                cs.Send_Photo_Sheet_Scheduler__c = false;
            }
            
        }
        
        System.debug('cases'+cases); 
        
        if(cases.size()>0)
        {
            update cases;
        } 
     }


    
}