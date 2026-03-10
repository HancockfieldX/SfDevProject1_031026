public class XactFileController {
    
    @AuraEnabled(cacheable=true)
    public static String getXact() {
        
        String username = label.XactUsername;
        String password = label.XactPassword;
        String endPoint = label.XactEndpoint;
        String token = EncodingUtil.base64Encode(Blob.valueOf(username +':' + password));
        Map<String,String> mapOftoken = new Map<String,String>();
        mapOftoken.put('token',token);
        mapOftoken.put('endPoint',endPoint);
        
        String response = JSON.serialize(mapOftoken);
        
        
        return response;
    }
    
    @AuraEnabled(cacheable=true)
    public static String getFiles(String  recordId)
    {
        System.debug('recordId'+recordId);
        String response = '';
        list<ContentDocumentLink> cdoclinks = [SELECT Id, LinkedEntityId, ContentDocumentId,ContentDocument.Title,ContentDocument.FileType,
                                               Visibility,ContentDocument.CreatedDate 
                                               FROM ContentDocumentLink 
                                               WHERE LinkedEntityId=:recordId];
        list<String> contentdocIds = new list<String>();
        for(ContentDocumentLink cdl :cdoclinks )
        {
            contentdocIds.add( cdl.ContentDocumentId );
        }
        list<ContentVersion> contVersions = [SELECT Id, Title, FileType,ContentDocumentId, FileExtension, FirstPublishLocationId, Priority__c,
                                             CreatedDate,ContentSize   FROM ContentVersion 
                                             WHERE ContentDocumentId in :contentdocIds ];
        if( contVersions.size()>0 )
        {
            response = JSON.serialize(contVersions);
            System.debug('response'+response);
        }
        
        return response;
        
    } 
    
    
    @AuraEnabled
    public static String updateFileIds(String  recordId,String contentId)
    {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        list<Case> cases =  new list<Case>();
        if(sObjName.equalsIgnoreCase('Case'))
        {
            cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_Xact__c
                     FROM Case WHERE id=:recordId];
            
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_Xact__c
                     FROM Case WHERE Managed_Repair_Network__c=:recordId];
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_Xact__c
                     FROM Case WHERE Engineering_Id__c=:recordId];
        }
        if(cases.size()>0)
        {
            Case cs = cases[0];  
            if(cs.Files_sent_to_Xact__c == null )
            {
                cs.Files_sent_to_Xact__c = ''; 
            }
            String Files_sent_to_Xact =  cs.Files_sent_to_Xact__c+ ','+contentId;
            if(Files_sent_to_Xact.length() <= 255 && !cs.Files_sent_to_Xact__c.containsIgnoreCase(contentId))
            {
                cs.Files_sent_to_Xact__c = Files_sent_to_Xact;
                update cs;
            }
            
        }
        
        
        
        return 'success';
        
    }
    
    
    
    @AuraEnabled(cacheable=true)
    public static String getAccountName(String  recordId)
    {
        ID myId = recordId;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        if(sObjName.equalsIgnoreCase('Case'))
        {
            list<Case> cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_Xact__c,Files_sent_on_email__c,Claim_Number__c,
                                Account_File_Listener__c,Record_Type_Name__c
                                FROM Case WHERE id=:recordId];
            System.debug('cases=>'+cases);
            if(cases.size()>0)
            {
                String response = JSON.serialize( cases[0] );
                return response;
            } 
        }
        else if(sObjName.equalsIgnoreCase('Managed_Repair_Network__c'))
        {
            list<Managed_Repair_Network__c> cases = [SELECT id,Name,Acount_Name__c,Claim__c,MFN__c,case__r.Files_sent_to_Xact__c,
                                                     case__r.Files_sent_on_email__c,case__r.Account_File_Listener__c
                                                     FROM Managed_Repair_Network__c WHERE id=:recordId];
            System.debug('cases=>'+cases);
            if(cases.size()>0)
            {
                String response = JSON.serialize( cases[0] );
                return response;
            }
        }
        else if(sObjName.equalsIgnoreCase('Engineering__c'))
        {
            list<Engineering__c> enggs = [SELECT id,case__c
                                          FROM Engineering__c WHERE id=:recordId];
            System.debug('enggs=>'+enggs);
            if(enggs.size()>0)
            {
                Engineering__c engineering = enggs[0];
                list<Case> cases = [SELECT id,CaseNumber,Account_Name__c,Claim__c,MFN__c,Files_sent_to_Xact__c,Files_sent_on_email__c,Claim_Number__c,
                                    Account_File_Listener__c,Record_Type_Name__c
                                    FROM Case WHERE id=:engineering.case__c];
                System.debug('cases=>'+cases);
                
                String response = JSON.serialize( cases[0] );
                return response;
            }
        }
        
        return null;
    }
    
    @AuraEnabled
    public static void sendFilesToXact(String  recordId,list<String> contentIds) {
        list<ContentVersion> contVersions = [SELECT Id, Title, FileType,ContentDocumentId, FileExtension, FirstPublishLocationId, Priority__c,
                                             CreatedDate,ContentSize   FROM ContentVersion 
                                             WHERE Id in :contentIds ];
        System.debug('contVersions'+contVersions);
        for(ContentVersion  contVersion : contVersions ) {
            XactWebService.sendFileToXact(recordId, contVersion.Id);
        }
        
    }
    
    
    
    
    
    
    
    
    
}