public without sharing class AuthorityController {
     
    @AuraEnabled
    public static String getCaseId(String recordId)
    {
        System.debug('recordId'+recordId);
        String response = MyEncodingUtil.decodeString(recordId);
        list<Case> cases = [SELECT id FROM Case WHERE id=:response];
        if(cases.size()>0)
        {
             return response;
        }
        else
        {
             return null;
        }
       
    }
    @AuraEnabled
    public static String getCases(String recordId)
    {
        list<Case> cases = [SELECT Id, CaseNumber,Account_Name__c, Claim_Job_type__c, Service_Provider__r.Name,Adjuster_Name__c,
                            Claim__c,Claim_Number__c
                            FROM Case WHERE id=:recordId];
        System.debug('cases'+cases);
        System.debug('recordId'+recordId);
        String response = null;
        if(cases.size()>0)
        {
			response = JSON.serialize(cases[0]);            
        }
        return response;
    }
    
    @AuraEnabled
    public static void approveAuthority(String req)
    {
        Map<String,Object> mapofreq = (Map<String,Object>)JSON.deserializeUntyped(req);
        Case cs = new Case();
        cs.Id = String.valueOf(mapofreq.get('id'));
        cs.Authority_Status__c = 'Authority Accepted';
        cs.Authority_User_Approver_Name__c = String.valueOf(mapofreq.get('approvarName'));
        cs.Date_Authority_Accepted__c = DateTime.now();
        update cs;
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Authority Accepted';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('Authority has been requested');
        objCntNote.Priority__c = 'High';
        objCntNote.Note_Creator__c = String.valueOf(mapofreq.get('approvarName'));
        objCntNote.FirstPublishLocationId = cs.Id;  // ParentId
        insert objCntNote;
    }
    
    @AuraEnabled
    public static void partialApproveAuthority(String req)
    {
        Map<String,Object> mapofreq = (Map<String,Object>)JSON.deserializeUntyped(req);
        System.debug('mapofreq'+mapofreq);
        Case cs = new Case();
        cs.Id = String.valueOf(mapofreq.get('id'));
        cs.Authority_Status__c = 'Authority Partially Accepted';
        cs.Authority_User_Approver_Name__c = String.valueOf(mapofreq.get('approvarName'));
        cs.Authority_Partially_Accepted_Reason__c =  String.valueOf(mapofreq.get('acceptPartialReason'));
        cs.Date_Authority_Partially_Accepted__c = DateTime.now();
        update cs;
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Authority Partially Accepted';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf(cs.Authority_Partially_Accepted_Reason__c);
        objCntNote.Priority__c = 'High';
        objCntNote.Note_Creator__c = String.valueOf(mapofreq.get('approvarName'));
        objCntNote.FirstPublishLocationId = cs.Id;  // ParentId
        insert objCntNote;
    }
    
    @AuraEnabled
    public static void rejectAuthority(String req)
    {
         Map<String,Object> mapofreq = (Map<String,Object>)JSON.deserializeUntyped(req);
        System.debug('mapofreq'+mapofreq);
         Case cs = new Case();
        cs.Id = String.valueOf(mapofreq.get('id'));
        cs.Authority_Status__c = 'Authority Rejected';
        cs.Authority_User_Rejector_Name__c = String.valueOf(mapofreq.get('rejectorName'));
        cs.Authority_Rejected_Reason__c =  String.valueOf(mapofreq.get('rejectReason'));
        cs.Date_Authority_Rejected__c = DateTime.now();
        update cs;
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Authority Rejected';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf(cs.Authority_Rejected_Reason__c);
        objCntNote.Priority__c = 'High';
        objCntNote.Note_Creator__c = String.valueOf(mapofreq.get('rejectorName'));
        objCntNote.FirstPublishLocationId = cs.Id;  // ParentId
        insert objCntNote;
    }
}