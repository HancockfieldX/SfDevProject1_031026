public class OpenlyExportController {

    
    public  static Map<String,Wrapper> mapWrapper {get;set;} 
    public  static Boolean isMRN {get;set;} 
    
    public OpenlyExportController()
    {
        String casetype= Apexpages.currentPage().getParameters().get('type');
        if( casetype.equalsIgnoreCase('mrn') )
        {
            isMRN = true;
            list<String> fieldHeaders = new list<String>();
            String query = 'SELECT Id,';
            
            List<Schema.FieldSetMember> fieldSetMemberList =  SafepointMRNController.readFieldSet('Openy_MRN_Export','Managed_Repair_Network__c');
            for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
            {
                fieldHeaders.add( String.valueOf(fieldSetMemberObj.getLabel()) );
                query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
                system.debug('API Name ====>' + fieldSetMemberObj.getFieldPath()); //api name
                system.debug('Label ====>' + fieldSetMemberObj.getLabel());
                system.debug('Required ====>' + fieldSetMemberObj.getRequired());
                system.debug('DbRequired ====>' + fieldSetMemberObj.getDbRequired());
                system.debug('Type ====>' + fieldSetMemberObj.getType());   //type - STRING,PICKLIST
            }
            query = query.removeEndIgnoreCase(',');
            query = query + ' FROM Managed_Repair_Network__c WHERE Accounts__r.Name like \'Openly Inc%\'';
            System.debug('query=>'+query);
            list<sObject> objs = Database.query(query);
            System.debug('objs'+objs.size() );
            
            
            Map<String,Wrapper> mapOfWrapper = new Map<String,Wrapper>();
            for(sObject obj : objs)
            {
                Managed_Repair_Network__c mrn = (Managed_Repair_Network__c)obj;
                Wrapper wrap = new Wrapper();
                wrap.Id = mrn.Id; wrap.Name = mrn.Name;  wrap.MFN = mrn.MFN__c;
                wrap.Claim = mrn.Claim__c; wrap.Program_Manager = mrn.Program_Manager__c;
                wrap.PRN_Claim_Status = mrn.PRN_Claim_Status__c;
                wrap.Claim_Job_Type = mrn.Claim_Job_Type__c;
                wrap.Type_of_Loss = mrn.Type_of_Loss__c;
                wrap.Service_Provider = mrn.Service_Provider__r.Name;
                wrap.Work_Plan = mrn.Work_Plan__c;
                wrap.Date_of_Loss = String.valueOf( mrn.Date_of_Loss__c ) ;
                wrap.CreatedDate = String.valueOf( Date.valueOf( mrn.Created_Date__c) );
                wrap.Adjuster_Name =  mrn.Adjuster_Name__c;
                wrap.Date_and_Time_Vendor_Accepted = String.valueOf(  Date.valueOf(mrn.Date_and_Time_Vendor_Accepted__c));
                wrap.Estimate_Amount = mrn.Estimate_Amount__c;
                wrap.Requestor_Name = mrn.Requestor_Name__c;
                wrap.Requestor_Detail = mrn.Requestor_Detail__c;
                mapOfWrapper.put( wrap.Id,wrap );
            }
            mapWrapper = mapOfWrapper;  
        }
        else if( casetype.equalsIgnoreCase('engineering') )
        {
            isMRN = false;
            list<String> fieldHeaders = new list<String>();
            String query = 'SELECT Id,';
            
            List<Schema.FieldSetMember> fieldSetMemberList =  SafepointMRNController.readFieldSet('Openly_Engineering_Export','Engineering__c');
            for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
            {
                fieldHeaders.add( String.valueOf(fieldSetMemberObj.getLabel()) );
                query = query +  String.valueOf(fieldSetMemberObj.getFieldPath()) + ',';
                system.debug('API Name ====>' + fieldSetMemberObj.getFieldPath()); //api name
                system.debug('Label ====>' + fieldSetMemberObj.getLabel());
                system.debug('Required ====>' + fieldSetMemberObj.getRequired());
                system.debug('DbRequired ====>' + fieldSetMemberObj.getDbRequired());
                system.debug('Type ====>' + fieldSetMemberObj.getType());   //type - STRING,PICKLIST
            }
            query = query.removeEndIgnoreCase(',');
            query = query + ' FROM Engineering__c WHERE Account_Name__r.Name like \'Openly Inc%\'';
            System.debug('query=>'+query);
            list<sObject> objs = Database.query(query);
            System.debug('objs'+objs[0]);
            
            
            Map<String,Wrapper> mapOfWrapper = new Map<String,Wrapper>();
            for(sObject obj : objs)
            {
                Engineering__c engg = (Engineering__c)obj;
                Wrapper wrap = new Wrapper();
                wrap.Id = engg.Id;
                wrap.Name = engg.Name;
                wrap.Claim = engg.Claim_Number__c;
                wrap.Policyholder_Owner_Name = engg.Policyholder_Owner_Name__c;
                wrap.Service_Requested = engg.Service_Requested__c;
                wrap.Selected_Engineering_Firm = engg.Selected_Engineering_Firm__r.Name;
                wrap.CreatedDate = String.valueOf( engg.CreatedDate ) ;
                wrap.Adjuster_Name =  engg.Adjuster_Name__c;
                wrap.Program_Manager = engg.Case__r.Program_Manager__c;
                wrap.Status = engg.Status__c;
                wrap.DateReceivedFromCarrier =  String.valueOf(   engg.Date_Received_From_Carrier__c);
                wrap.Date_and_Time_Assigned_to_Engineer = String.valueOf(Date.valueOf(engg.Date_and_Time_Assigned_to_Engineer__c)  );
                wrap.Date_and_Time_Engineer_Accepted = String.valueOf( Date.valueOf(engg.Date_and_Time_Engineer_Accepted__c)  );
                wrap.Date_and_Time_Inspection_Set = String.valueOf(Date.valueOf(engg.Date_and_Time_Inspection_Set__c)  );
                wrap.Date_and_Time_of_Inspection = String.valueOf(Date.valueOf(engg.Date_and_Time_of_Inspection__c)  );
                wrap.Date_and_Time_Report_Received = String.valueOf(Date.valueOf(engg.Date_and_Time_Report_Received__c)  );
                wrap.Rate = String.valueOf(  engg.Rate__c );
                wrap.Safepoint_Approval_Status = String.valueOf(engg.Safepoint_Manager_Approved__c) ;
                wrap.Note_ListView_Creation = engg.Note_ListView_Creation__c;
                wrap.Requestor_Name = engg.Requestor_Name__c;
                wrap.Requestor_Detail = engg.Requestor_Detail__c;
                mapOfWrapper.put( wrap.Id,wrap );
            }
            mapWrapper = mapOfWrapper;  
        }
        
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
    
    
    
    public class Wrapper
    {
        public String Id{set;get;}
        public String Name{set;get;}
        public String MFN{set;get;}
        public String Claim{set;get;}
        public String Program_Manager{set;get;}
        public String Task_Owner{set;get;}
        public String Policyholder_Owner_Name{set;get;}
        public String Service_Requested{set;get;}
        public String Selected_Engineering_Firm{set;get;}
        public String CreatedDate{set;get;}
        public String Adjuster_Name{set;get;}
        public String Status{set;get;}
        public String DateReceivedFromCarrier{set;get;}
        public String Date_and_Time_Assigned_to_Engineer{set;get;}
        public String Date_and_Time_Engineer_Accepted{set;get;}
        public String Date_and_Time_Inspection_Set{set;get;}
        public String Date_and_Time_of_Inspection{set;get;}
        public String Date_and_Time_Report_Received{set;get;}
        public String Rate{set;get;}
        public String PRN_Claim_Status{set;get;}
        public String Type_of_Loss{set;get;}
        public String Service_Provider{set;get;}
        public String Work_Plan{set;get;}
        public String Date_of_Loss{set;get;}
        public String Date_and_Time_Vendor_Accepted{set;get;}
        public String Estimate_Amount{set;get;}
        public String Claim_Job_Type{set;get;}
        public String Safepoint_Approval_Status{set;get;}
        public String Note_ListView_Creation{set;get;}
        public String Requestor_Name{set;get;}
        public String Requestor_Detail{set;get;}
    }
}