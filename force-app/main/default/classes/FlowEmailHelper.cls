public class FlowEmailHelper {
    
    @InvocableMethod(label='Create Email Messages' )
    public static  void  invokeService(List<Requests> requestList) {
        
        System.debug('requestList=>'+requestList);
        Map<String,String> mapOfCases = new Map<String,String>();
        
        List<EmailMessage> messages = new List<EmailMessage>();
        
        Set<String> emailTemplateids = new Set<String>();
        Set<String> caseIds = new Set<String>();
        list<String> contactIds = new list<String>();
        String emailBody = '';
        for(Requests  req  :  requestList  )
        {
			mapOfCases.put( req.recordId , req.emailTemplateId );  
            caseIds.add(req.recordId);
            emailTemplateids.add(req.emailTemplateId);
        }
        
        Map<String,Results> mapOfResults = getEmailBody(emailTemplateids,caseIds,mapOfCases);
        
        
        for(Requests  req  :  requestList  ) {
            Results response =  mapOfResults.get(req.recordId);
            EmailMessage message = new EmailMessage();
            message.ToAddress = req.toAddress;
            message.HtmlBody = response.emailBody;
            message.Subject = response.emailSubject;
            message.RelatedToId = req.recordId;
            message.EmailTemplateId = req.emailTemplateId;
            messages.add(message);            
            
        }
        System.debug('messages=>'+messages);
        System.debug('messagesSize=>'+messages.size());
        
        insert messages;
        
    }
    
    
    
    
    
    public static Map<String,Results> getEmailBody(Set<String> emailIds,Set<String> engId,Map<String,String> mapOfCases){
        EmailTemplate EmailTemp = new EmailTemplate();
        Map<ID, EmailTemplate> EmailTempList = new Map<ID, EmailTemplate>([select Id, subject, Body, HtmlValue from EmailTemplate where Id = :emailIds]);
        Map<String,Results> mapOfResults = new Map<String,Results>();
        
        String sObjName = 'Case';
        String endId = '';
        
        // code to get all case fields
        String SobjectApiName = 'Case';
        SObjectType objectType = Schema.getGlobalDescribe().get(SobjectApiName);
        Map<String,Schema.SObjectField> mfields = objectType.getDescribe().fields.getMap();
        
        // this will save the field API Name and the type of the field
        map<string,string> mapFieldDetails = new map<string,string>();
        
        // this will save the list of fields to be queried
        String strFields = '';
        
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Map<String, Schema.SObjectField> fieldMap = schemaMap.get(SobjectApiName).getDescribe().fields.getMap();
        
        // for each fiel
        for(Schema.SObjectField sfield : fieldMap.Values()){
            schema.describefieldresult dfield = sfield.getDescribe();
            
            // saving field api names
            if(strFields == null || strFields == ''){
                strFields = dfield.getname();
            }else{
                strFields = strFields + ' , ' + dfield.getname();
            }
            
            // saving field type
            mapFieldDetails.put(dfield.getname(), string.valueOf(dfield.getType()));
            
            // checking if the field is of reference type then add the name field as well
            if(string.valueOf(dfield.getType()).containsIgnoreCase('reference')){
                if( !(dfield.getName().equalsIgnoreCase('Previous_Reassigned_Case__c') ||  dfield.getName().equalsIgnoreCase('ParentId'))  )
                {
                    if(dfield.getname().indexOf('__c') != -1){
                        strFields += ','+ dfield.getname().replace('__c','__r.Name');
                    }
                    else if(dfield.getname() != 'ParentId'
                            && dfield.getname() != 'MasterRecordId'){
                                strFields += ','+ dfield.getname().replace('Id','.Name');
                            }
                }
                // hanlde custom field Field
                
            }           
        } 
        
        // making query
        String query = 'select ' + strFields + ' from ' + SobjectApiName + ' Where Id in :engId';
        list<Case> caseRecs = Database.query(query);
        for( Case caseRec : caseRecs)
        {
            String EmailTemplateId = mapOfCases.get(caseRec.Id);
            EmailTemp = EmailTempList.get(EmailTemplateId);
            Map<String, Object> fieldsAndValues = caseRec.getPopulatedFieldsAsMap();
            system.debug('\n--fieldsAndValues--'+fieldsAndValues);
            
            Map<String,String> fieldApiNameVsValueMap = new Map<String,String>();
            String plainBody = '';
            string subject = '';
            
            if(!string.isBlank(EmailTemp.HtmlValue)){
                plainBody = EmailTemp.subject + '<br/> <br/>' + EmailTemp.HtmlValue;
            }
            else if(!string.isBlank(EmailTemp.body)){
                plainBody = EmailTemp.subject + '<br/> <br/>' + EmailTemp.body;
            }
            
            // setting the subject
            subject = EmailTemp.subject;
            
            // code for replacing the field value
            if(plainBody != null){
                
                // for each field we will find if the field exist in the message
                for(String fieldName : mfields.keyset()){
                    System.debug('fieldName :- '+ fieldName);
                    // getting field name
                    String str = mfields.get(fieldName)+'';
                    
                    // if plain body contains it
                    if(plainBody.contains(str)){
                        
                        string fieldVal = getFieldValue(fieldsAndValues, mapFieldDetails, str, caseRec);
                        
                        /** Handle classic email Templates ***/
                        
                        if(fieldVal != null
                           && !string.isBlank(fieldVal))
                            plainBody = plainBody.replace('{!Case.'+str+'}', fieldVal);
                        else
                            plainBody = plainBody.replace('{!Case.'+str+'}', '');                   
                        
                        
                        /** Handle lightning email Templates ***/
                        if(fieldVal != null
                           && !string.isBlank(fieldVal))
                            plainBody = plainBody.replace('{{{Case.'+str+'}}}', fieldVal);
                        else
                            plainBody = plainBody.replace('{{{Case.'+str+'}}}', '');
                        
                    }
                    
                    // checking if the subject has the field
                    if(subject.contains(str)){
                        string fieldSubject = getFieldValue(fieldsAndValues, mapFieldDetails, str, caseRec);
                        /** Handle lightning email Templates ***/
                        if(fieldSubject != null
                           && !string.isBlank(fieldSubject))
                            subject = subject.replace('{{{Case.'+str+'}}}', fieldSubject);
                        else
                            subject = subject.replace('{{{Case.'+str+'}}}', '');
                        System.debug('fieldSubject=>'+fieldSubject);
                        System.debug('fieldSubject=>'+subject);
                        System.debug('fieldSubject=>'+str);
                        // code to add the subject line at top
                        //plainBody = subject
                    }
                }
            }
            Results response = new Results();
            response.emailBody = plainBody;
            response.emailSubject = subject;
            mapOfResults.put(caseRec.Id, response);
            
        }
        
        return mapOfResults;
    }
    
      
    public static Map<String,Results> getEmailBody1(Set<String> emailIds,Set<String> engId,Map<String,String> mapOfCases){
        EmailTemplate EmailTemp = new EmailTemplate();
        Map<ID, EmailTemplate> EmailTempList = new Map<ID, EmailTemplate>([select Id, subject, Body, HtmlValue from EmailTemplate where Id = :emailIds]);
        Map<String,Results> mapOfResults = new Map<String,Results>();
        
        String sObjName = 'Case';
        String endId = '';
        
        // code to get all case fields
        String SobjectApiName = 'Case';
        SObjectType objectType = Schema.getGlobalDescribe().get(SobjectApiName);
        Map<String,Schema.SObjectField> mfields = objectType.getDescribe().fields.getMap();
        
        // this will save the field API Name and the type of the field
        map<string,string> mapFieldDetails = new map<string,string>();
        
        // this will save the list of fields to be queried
        String strFields = '';
        
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Map<String, Schema.SObjectField> fieldMap = schemaMap.get(SobjectApiName).getDescribe().fields.getMap();
        
        // for each fiel
        for(Schema.SObjectField sfield : fieldMap.Values()){
            schema.describefieldresult dfield = sfield.getDescribe();
            
            // saving field api names
            if(strFields == null || strFields == ''){
                strFields = dfield.getname();
            }else{
                strFields = strFields + ' , ' + dfield.getname();
            }
            
            // saving field type
            mapFieldDetails.put(dfield.getname(), string.valueOf(dfield.getType()));
            
            // checking if the field is of reference type then add the name field as well
            if(string.valueOf(dfield.getType()).containsIgnoreCase('reference')){
                if( !(dfield.getName().equalsIgnoreCase('Previous_Reassigned_Case__c') ||  dfield.getName().equalsIgnoreCase('ParentId'))  )
                {
                    if(dfield.getname().indexOf('__c') != -1){
                        strFields += ','+ dfield.getname().replace('__c','__r.Name');
                    }
                    else if(dfield.getname() != 'ParentId'
                            && dfield.getname() != 'MasterRecordId'){
                                strFields += ','+ dfield.getname().replace('Id','.Name');
                            }
                }
                // hanlde custom field Field
                
            }           
        } 
        
        // making query
        String query = 'select ' + strFields + ' from ' + SobjectApiName + ' Where Id in :engId';
        list<Case> caseRecs = Database.query(query);
        for( Case caseRec : caseRecs)
        {
            String EmailTemplateId = mapOfCases.get(caseRec.Id);
            EmailTemp = EmailTempList.get(EmailTemplateId);
            Map<String, Object> fieldsAndValues = caseRec.getPopulatedFieldsAsMap();
            system.debug('\n--fieldsAndValues--'+fieldsAndValues);
            
            Map<String,String> fieldApiNameVsValueMap = new Map<String,String>();
            String plainBody = '';
            string subject = '';
            
            if(!string.isBlank(EmailTemp.HtmlValue)){
                plainBody = '<br/><br/><br/><br/><br/>' + EmailTemp.HtmlValue;
            }
            else if(!string.isBlank(EmailTemp.body)){
                plainBody = '<br/><br/><br/><br/><br/>' + EmailTemp.body;
            }
            
            // setting the subject
            subject = EmailTemp.subject;
            
            // code for replacing the field value
            if(plainBody != null){
                
                // for each field we will find if the field exist in the message
                for(String fieldName : mfields.keyset()){
                    System.debug('fieldName :- '+ fieldName);
                    // getting field name
                    String str = mfields.get(fieldName)+'';
                    
                    // if plain body contains it
                    if(plainBody.contains(str)){
                        
                        string fieldVal = getFieldValue(fieldsAndValues, mapFieldDetails, str, caseRec);
                        
                        /** Handle classic email Templates ***/
                        
                        if(fieldVal != null
                           && !string.isBlank(fieldVal))
                            plainBody = plainBody.replace('{!Case.'+str+'}', fieldVal);
                        else
                            plainBody = plainBody.replace('{!Case.'+str+'}', '');                   
                        
                        
                        /** Handle lightning email Templates ***/
                        if(fieldVal != null
                           && !string.isBlank(fieldVal))
                            plainBody = plainBody.replace('{{{Case.'+str+'}}}', fieldVal);
                        else
                            plainBody = plainBody.replace('{{{Case.'+str+'}}}', '');
                        
                    }
                    
                    // checking if the subject has the field
                    if(subject.contains(str)){
                        string fieldSubject = getFieldValue(fieldsAndValues, mapFieldDetails, str, caseRec);
                        /** Handle lightning email Templates ***/
                        if(fieldSubject != null
                           && !string.isBlank(fieldSubject))
                            subject = subject.replace('{{{Case.'+str+'}}}', fieldSubject);
                        else
                            subject = subject.replace('{{{Case.'+str+'}}}', '');
                        System.debug('fieldSubject=>'+fieldSubject);
                        System.debug('fieldSubject=>'+subject);
                        System.debug('fieldSubject=>'+str);
                        // code to add the subject line at top
                        //plainBody = subject
                    }
                }
            }
            Results response = new Results();
            response.emailBody = plainBody;
            response.emailSubject = subject;
            mapOfResults.put(caseRec.Id, response);
            
        }
        
        return mapOfResults;
    }
    
    
    
    
    private static string getFieldValue(Map<String, Object> fieldsAndValues, map<string,string> mapFieldDetails, string str, Case caseRec){
        // getting the value to be replaced
        string fieldVal = '';
        if(fieldsAndValues.get(str) != null){
            fieldVal = string.valueOf(fieldsAndValues.get(str));
        }
        
        // checking if the type of field is reference
        if(mapFieldDetails.containsKey(str)){
            string fieldType = mapFieldDetails.get(str);
            
            // checking if the type is reference
            if(fieldType.containsIgnoreCase('reference')){
                
                // checking if the field have the value
                //fieldVal = (String)fieldsAndValues.get(str);
                
                
                // if the value is not null then get the name
                if(fieldVal != null
                   && !string.isBlank(fieldVal)){
                       
                       
                       // getting reference object
                       string referenceObj = '';
                       if(str.indexOf('__c') != -1){
                           referenceObj += str.replace('__c','__r');
                       }
                       else{
                           referenceObj += str.replace('Id','.Name');
                       }
                       sobject parentobj = caseRec.getSobject(referenceObj);
                       fieldVal = (String)parentobj.get('Name');
                   }                           
            }
            
            // code handle date or date time field
            if(fieldType.containsIgnoreCase('datetime')
               && !string.isBlank(fieldVal)){
                   
                   DateTime myZoneTime = DateTime.valueOf(fieldsAndValues.get(str));
                   
                   TimeZone tz = UserInfo.getTimeZone();
                   
                   DateTime localTime = myZoneTime.AddSeconds(tz.getOffset(myZoneTime)/1000);
                   
                   String dtConverted = myZoneTime.format('MM/dd/yyyy hh:mm a');
                   
                   fieldVal = dtConverted;
                   
                   /*
if(fieldVal.contains('-')){
List<string> dateList = fieldVal.split('-');
if(dateList.size() >= 3){
string datVal = dateList[2];
string mnthVal = dateList[1];
string yearVal = dateList[0];
string timeVal = '';
if(datVal.length() > 2){

datVal = datVal.substring(0,2);
}

if(dateList[2].length() > 8){
timeVal = dateList[2].substring(3,8); 
}
fieldVal = mnthVal+'/'+datVal+'/'+yearVal+' '+timeVal;
// fieldVal = dateList[1]+'/'+dateList[2]+'/'+dateList[0];
}
}  */
                   
               }
            
            // code to handle Date
            if(fieldType.containsIgnoreCase('date')
               && !string.isBlank(fieldVal)){
                   System.debug('enter in my if fieldVal :---' + fieldVal);
                   //fieldVal = date.valueof(fieldVal);
                   if(fieldVal.contains('-') 
                      && fieldVal.length() > 0){
                          List<string> dateList = fieldVal.split('-');
                          if(dateList.size() >= 3){
                              string datVal = dateList[2];
                              string mnthVal = dateList[1];
                              string yearVal = dateList[0];
                              if(datVal.length() > 2){
                                  
                                  datVal = datVal.substring(0,2);
                              }
                              fieldVal = mnthVal+'/'+datVal+'/'+yearVal;
                              // fieldVal = dateList[1]+'/'+dateList[2]+'/'+dateList[0];
                          }
                      }
               }
        }
        return fieldVal;
    }
    
    
    
    
    
    public class Requests {
        @InvocableVariable(label='emailTemplateId'   )
        public String emailTemplateId;
        
        @InvocableVariable(label='recordId'   )
        public String recordId;
        
        @InvocableVariable(label='contactId'  )
        public String contactId;
        
        @InvocableVariable(label='toAddress'  )
        public String toAddress;
        
    }
    
    public class Results {
       
        public String emailBody;
        
        
        public String emailSubject;
    }
    
    
    
}