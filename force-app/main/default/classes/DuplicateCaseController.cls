public class DuplicateCaseController {

    
    @AuraEnabled     
    public static void setDuplicateTrue(String recordId)
    {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('case'))
        {
            Case  cs = new Case();
            cs.Id = myId;
            cs.Duplicate_Confirmed__c = true;
            update cs;
            list<Managed_Repair_Network__c> mrns = [SELECT Id, Name, Case__c FROM Managed_Repair_Network__c WHERE Case__c=:recordId];
            if(mrns.size()>0)
            {
                Managed_Repair_Network__c  mrn = mrns[0];
                mrn.Duplicate_Confirmed__c = true;
                update mrn;
            }
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            Managed_Repair_Network__c  mrn = new Managed_Repair_Network__c();
            mrn.Id = myId;
            mrn.Duplicate_Confirmed__c = true; update mrn;
            list<Case> cases = [SELECT Id, CaseNumber, Managed_Repair_Network__c FROM Case WHERE Managed_Repair_Network__c=:recordId];
            if(cases.size()>0)
            {
                Case  cs = cases[0];cs.Duplicate_Confirmed__c = true;
                update cs;
            }
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            Engineering__c engg = new Engineering__c();
            engg.Id = myId;
            engg.Duplicate_Confirmed__c = true;
            update engg;
        }
    }
    
     @AuraEnabled     
    public static String getCaseDuplicateRecord(String recordId)
    {
        String response = '';
        Boolean isNew = false;
        Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
        
       Case cs = [SELECT Id, CaseNumber,Claim_Number__c, claim__c, PRN_Claim_Status__c,CreatedDate,Duplicate_Confirmed__c,RecordTypeId FROM Case 
                  WHERE id=:recordId];
        DateTime createdDate = cs.CreatedDate;
        DateTime currentime = DateTime.now();
        
        String query = 'SELECT Id, CaseNumber, claim__c,Claim_Number__c, Claim_Job_type__c, PRN_Claim_Status__c, Service_Provider__r.Name, CreatedDate,Date_and_Time_Cancelled__c, Date_and_Time_Rejected__c,Cancelled_Reason_Note__c,Rejected_Reason_Note__c FROM Case ';
        query = query + ' WHERE  id != \''+  cs.Id +'\' AND ';
        if( cs.RecordTypeId == mrnRecordTypeId) {
            if(cs.claim__c == null  ) {
                response = 'No Cases';   
                return response;
            }
            else {
                 query = query + '  ( claim__c=\''+  cs.claim__c +'\' OR   Claim_Number__c=\''+  cs.claim__c +'\'  ) ';
            }
        }
        else {
            if(cs.Claim_Number__c == null  ) {
                response = 'No Cases';   
                return response;
            }
            else {
                query = query + '  ( claim__c=\''+  cs.Claim_Number__c +'\' OR   Claim_Number__c=\''+  cs.Claim_Number__c +'\'  ) ';
            }
        }
       
      
        System.debug('query=>'+query);
        
        list<Case> cases = Database.query(query);
            
        Wrapper wrap = new Wrapper();
        wrap.cases = cases;
        wrap.isNew = cs.Duplicate_Confirmed__c;
        if(cases.size()>0)
        {
            response = JSON.serialize(wrap);
        }
        else
        {
            response = 'No Cases'; 
        }
        return response;
    }
    
      @AuraEnabled     
    public static String getMRNDuplicateRecord(String recordId)
    {
        String response = '';
        Boolean isNew = false;
       Managed_Repair_Network__c mrn = [SELECT Id, claim__c, PRN_Claim_Status__c,CreatedDate,Duplicate_Confirmed__c FROM Managed_Repair_Network__c 
                  WHERE id=:recordId];
        DateTime createdDate = mrn.CreatedDate;
        DateTime currentime = DateTime.now();
        
        list<Managed_Repair_Network__c> mrns = [SELECT Id, Name, claim__c, Claim_Job_type__c, PRN_Claim_Status__c, Service_Provider__r.Name, CreatedDate,Date_and_Time_Cancelled__c,
                            Date_and_Time_Rejected__c,Cancelled_Reason_Note__c,Rejected_Reason_Note__c
                            FROM Managed_Repair_Network__c  WHERE claim__c=:mrn.claim__c AND id != :mrn.Id];
        
        list<Engineering__c> enggs = [SELECT Id, Name, Claim__c, Claim_Number__c,Status__c, Vendor_Services_Requested__c, CreatedDate,Rejected_Reason__c FROM Engineering__c
                                     WHERE Claim_Number__c=:mrn.claim__c ];
        
        
        Wrapper1 wrap = new Wrapper1();
        wrap.mrns = mrns;
        wrap.enggs = enggs;
        wrap.isNew = mrn.Duplicate_Confirmed__c;
        if(mrns.size()>0 || enggs.size()>0)
        {
            response = JSON.serialize(wrap);
        }
        else
        {
            response = 'No MRN'; 
        }
        return response;
    }
    
     @AuraEnabled     
    public static String getEnggDuplicateRecord(String recordId)
    {
        String response = '';
        Boolean isNew = false;
       Engineering__c engg = [SELECT Id, Name, Claim__c, Claim_Number__c, Vendor_Services_Requested__c, CreatedDate,Duplicate_Confirmed__c
                              FROM Engineering__c 
                  WHERE id=:recordId];
        DateTime createdDate = engg.CreatedDate;
        DateTime currentime = DateTime.now();
        
        list<Engineering__c> enggs = [SELECT Id, Name, Claim__c, Claim_Number__c, Vendor_Services_Requested__c, CreatedDate FROM Engineering__c
                                     WHERE Claim_Number__c=:engg.Claim_Number__c AND id != :engg.Id];
        
        list<Managed_Repair_Network__c> mrns = [SELECT Id, Name, claim__c, Claim_Job_type__c, PRN_Claim_Status__c, Service_Provider__r.Name, CreatedDate,Date_and_Time_Cancelled__c,
                            Date_and_Time_Rejected__c,Cancelled_Reason_Note__c,Rejected_Reason_Note__c
                            FROM Managed_Repair_Network__c  WHERE claim__c=:engg.Claim_Number__c ];
        
        
        Wrapper2 wrap = new Wrapper2();
        wrap.mrns = mrns;
        wrap.enggs = enggs;
        wrap.isNew = engg.Duplicate_Confirmed__c;
        if(enggs.size()>0 || mrns.size()>0)
        {
            response = JSON.serialize(wrap);
        }
        else
        {
            response = 'No Engg'; 
        }
        return response;
    }
    
    public class Wrapper
    {
        list<Case> cases = new list<Case>();
        Boolean isNew = false;
    }
    
    public class Wrapper1
    {
        list<Managed_Repair_Network__c> mrns = new list<Managed_Repair_Network__c>();
        list<Engineering__c> enggs = new list<Engineering__c>();
        Boolean isNew = false;
    }
    
    public class Wrapper2
    {
        list<Engineering__c> enggs = new list<Engineering__c>();
        list<Managed_Repair_Network__c> mrns = new list<Managed_Repair_Network__c>();
        Boolean isNew = false;
    }
}