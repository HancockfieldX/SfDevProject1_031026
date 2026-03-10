public class DuplicateInvoiceController {
    
    @AuraEnabled     
    public static void setDuplicateTrue(String recordId)
    {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('case'))
        {
            Case  cs = new Case();
            cs.Id = myId;
            cs.Duplicate_Invoice_Confirmed__c = true;
            update cs;
            list<Engineering__c> enggs = [SELECT Id, Name, Case__c FROM Engineering__c WHERE Case__c=:recordId];
            if(enggs.size()>0)
            {
                Engineering__c engg = enggs[0];
                engg.Duplicate_Invoice_Confirmed__c = true;
                update engg;
            }
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            Engineering__c engg = new Engineering__c();
            engg.Id = myId;
            engg.Duplicate_Invoice_Confirmed__c = true;
            update engg;
            list<Case> cases = [SELECT Id, CaseNumber, Engineering_Id__c FROM Case WHERE Engineering_Id__c=:recordId];
            if(cases.size()>0)
            {
                Case  cs = cases[0];
                cs.Duplicate_Invoice_Confirmed__c = true;
                update cs;
            }
        }
    }
    
    @AuraEnabled     
    public static String getCaseDuplicateRecord(String recordId)
    {
        String response = '';
        Boolean isNew = false;
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        Case cs = new  Case();
        if(sObjName.equalsIgnoreCase('case')) {
            cs = [SELECT Id, CaseNumber,Claim_Number__c, claim__c, Vendor_Invoice_Number__c,CreatedDate,Duplicate_Invoice_Confirmed__c,RecordTypeId FROM Case 
                  WHERE id=:recordId];
        }
        else if(  sObjName.equalsIgnoreCase('Engineering__c')  ) {
            cs = [SELECT Id, CaseNumber,Claim_Number__c, claim__c, Vendor_Invoice_Number__c,CreatedDate,Duplicate_Invoice_Confirmed__c,RecordTypeId FROM Case 
                  WHERE Engineering_Id__c=:recordId];
        }
        
        
        
        if( cs.Vendor_Invoice_Number__c != null &&  cs.Vendor_Invoice_Number__c != '' ) {
            String VendorInvoiceNumber = cs.Vendor_Invoice_Number__c;
            String query = '';
            
            query = 'SELECT Id, Name,Vendor_Services_Requested__c, Claim_Number__c, Status__c,   Selected_Engineering_Firm__c,Selected_Engineering_Firm__r.Name, CreatedDate  FROM Engineering__c  ';
            query = query + ' WHERE  Case__c != \''+  cs.Id +'\' AND ';
            query = query + '  ( Vendor_Invoice_Number__c=\''+ VendorInvoiceNumber +'\'   ) ';
            
            
            System.debug('query=>'+query);
            
            list<Engineering__c> cases = Database.query(query);
            Wrapper wrap = new Wrapper();
            wrap.cases = cases;
            wrap.isNew = cs.Duplicate_Invoice_Confirmed__c;
            if(cases.size()>0)
            {
                response = JSON.serialize(wrap);
            }
            else
            {
                response = 'No Cases'; 
            }
            
            
        }
        else {
            response = 'No Cases'; 
        }
        
        
        
        
        
        return response;
    }
    
    public class Wrapper
    {
        list<Engineering__c> cases = new list<Engineering__c>();
        Boolean isNew = false;
    }
    
}