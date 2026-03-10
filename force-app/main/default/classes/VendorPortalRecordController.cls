/**
* @File Name : VendorPortalRecordController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : September 18, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 18, 2025 |   | Initial Version
**/

public class VendorPortalRecordController {

	private without sharing class SystemCall{
        public void RecordOperation(List<SObject> recordList, String dMLOperation){
            if(dMLOperation == 'create'){
                INSERT recordList;
            }else{
                UPDATE recordList;
            }
        }
    }

	@AuraEnabled(cacheable=true)
    public static List<FieldSetMemberWrapper> getFieldSetMembers(String objectName, String fieldSetName, String recordId) {
        List<FieldSetMemberWrapper> wrapperList = new List<FieldSetMemberWrapper>();
        Set<String> fieldList = new Set<String>();
        Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectName);
        Map<String,Schema.SObjectfield> fieldMap = sObjectType.getDescribe().fields.getMap();            
        if (sObjectType != null) {
            Schema.FieldSet fieldSet = sObjectType.getDescribe().fieldsets.getMap().get(fieldSetName);
            if (fieldSet != null) {
                for (Schema.FieldSetMember fsm : fieldSet.getFields()) {
                    fieldList.add(fsm.getFieldPath());
                    wrapperList.add(new FieldSetMemberWrapper(fsm));
                }
            }
        }
        FieldSetMemberWrapper recordTypeDef = new FieldSetMemberWrapper();
        recordTypeDef.fieldPath = 'RecordTypeId';
        recordTypeDef.isHidden = true;
        wrapperList.add(recordTypeDef);
        if(recordId != null){
            System.debug('recordId->'+recordId);
            System.debug('objectName->'+objectName);
            System.debug('fieldList->'+fieldList);
            System.debug('wrapperList->'+wrapperList);
            System.debug('fieldMap->'+fieldMap);
            System.debug('QUERYCHECK'+'SELECT RecordTypeId,'+String.join(fieldList,',') + ' FROM '+objectName + ' WHERE Id=:recordId');
            List<SObject> record = Database.query('SELECT RecordTypeId,'+String.join(fieldList,',') + ' FROM '+objectName + ' WHERE Id=\''+recordId+'\'');
            for(FieldSetMemberWrapper fieldDef: wrapperList){
                fieldDef.value = record[0].get(fieldDef.fieldPath);
                System.debug(fieldMap);
                Schema.DescribeFieldResult fieldDescResult = fieldMap.get(fieldDef.fieldPath).getDescribe();
                if (Auth.CommunitiesUtil.isGuestUser()){
                    fieldDef.isReadOnly = fieldDescResult.isCalculated();
                }else{
                    fieldDef.isReadOnly = !fieldDescResult.isUpdateable();
                }
                if(fieldSetName == 'LadderAssistRequest' && (fieldDef.fieldPath == 'AccountId' || fieldDef.fieldPath == 'Engineering_Contact__c' || fieldDef.fieldPath == 'Date_and_Time_of_Inspection__c')){
                    fieldDef.isHidden = true;
                }               	
                if(fieldDef.type == 'PICKLIST' || fieldDef.type == 'MULTIPICKLIST'){
                List<picklistWrapper> pickValue = new List<picklistWrapper>();
                    for(Schema.PicklistEntry pickEntry : fieldDescResult.getPicklistValues()){
                        pickValue.add(new picklistWrapper(pickEntry.getLabel(),pickEntry.getValue()));
                    }
                    fieldDef.options = pickValue;
                }
                
                if(fieldDef.type == 'REFERENCE')
                fieldDef.objectName = String.valueOf(fieldDescResult?.getReferenceTo()?.get(0));
            }
        }
        return wrapperList;
    }
    
    @AuraEnabled
    public static void updateRecord(SObject record, String dMLOperation){
        try{
            new SystemCall().RecordOperation(new List<SObject>{record}, dMLOperation);
        }catch(DMLException dmlEx){
            throw new AuraHandledException(dmlEx.getMessage());
        }
    }
    
    public class picklistWrapper{
        @AuraEnabled public String label;
        @AuraEnabled public String value;
        public pickListWrapper(String label,String value){
            this.label = label;
            this.value= value;
        }
    }
    
    public class FieldSetMemberWrapper {
        @AuraEnabled public String label;
        @AuraEnabled public String fieldPath;
        @AuraEnabled public String objectName;
        @AuraEnabled public String type;
        @AuraEnabled public List<picklistWrapper> options;
        @AuraEnabled public Integer length;
        @AuraEnabled public Boolean required;
        @AuraEnabled public Boolean isReadOnly;
        @AuraEnabled public Object value;
        @AuraEnabled public Boolean isLookup;
        @AuraEnabled public Boolean isMultipicklist;
        @AuraEnabled public Boolean isTextArea;
        @AuraEnabled public Boolean isDate;
        @AuraEnabled public Boolean isPicklist;
        @AuraEnabled public Boolean isBoolean;
        @AuraEnabled public Boolean isHidden=false;
        
        public FieldSetMemberWrapper(){}
        
        public FieldSetMemberWrapper(Schema.FieldSetMember fsm) {
            this.label = fsm.getLabel();
            this.fieldPath = fsm.getFieldPath();
            this.type = String.valueOf(fsm.getType());
            this.length = fsm.getSObjectfield().getDescribe().getLength();
            this.required = fsm.getRequired();
            getType(String.valueOf(fsm.getType()));
        }
        
        private void getType(String fieldType){
            //String componentType = '';
            SWITCH ON fieldType{
                WHEN 'MULTIPICKLIST'{
                    this.isMultipicklist = true;
                }
                WHEN 'REFERENCE'{
                    this.isLookup = true;
                }
                WHEN 'TEXTAREA'{
                    this.isTextArea = true;
                }
                WHEN 'DATETIME'{
                    this.isDate = true;
                }
                WHEN 'PICKLIST'{
                    this.isPicklist = true;
                }
                WHEN 'BOOLEAN'{
                    this.isBoolean = true;
                }
            }
        }
    }
}