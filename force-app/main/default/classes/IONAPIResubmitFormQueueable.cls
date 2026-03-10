public class IONAPIResubmitFormQueueable implements Queueable, Database.AllowsCallouts {
    
    private Id managedRepairNetworkId;
    private String proirSPId;
    
    public IONAPIResubmitFormQueueable(Id managedRepairNetworkId, String proirSPId) {
        this.managedRepairNetworkId = managedRepairNetworkId;
        this.proirSPId = proirSPId;
    }  
    
    public void execute(QueueableContext context) {
        
        List<ION_Form__c> UpdateForms_IsDeleted = new List<ION_Form__c>();
        List<Managed_Repair_Network__c> updateMRNList = new List<Managed_Repair_Network__c>();
        try { 
            System.debug('IDSDSDS:: '+managedRepairNetworkId+' DDFDFD '+proirSPId);
            List<ION_Form__c> IONForms = [SELECT Id, Form_Reference_Id__c, Is_Deleted__c FROM ION_Form__c WHERE Managed_Repair_Network__c =: managedRepairNetworkId AND Service_Provider__c =: proirSPId];
            System.debug('ION SIZE::'+IONForms.size());
            if(!IONForms.isEmpty()){
                for(ION_Form__c eachForm : IONForms){
                    
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint('callout:ION_API/api/1.1/data/' + eachForm.Form_Reference_Id__c); 
                    req.setMethod('DELETE');
                    req.setHeader('Content-type', 'application/json');
                    Http http = new Http();
                    HttpResponse res = http.send(req);
                    
                    if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                        System.debug('Tree Removal Form deleted successfully: ' + res.getBody());
                        eachForm.Is_Deleted__c = True;
                        UpdateForms_IsDeleted.add(eachForm);
                    } else {
                        System.debug('ERROR: ' + res.getStatusCode() + ' ::: ' + res.getBody());
                    }
                }
                UPDATE UpdateForms_IsDeleted;
            }
            dispatchNewForm(managedRepairNetworkId);
        }
        catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
    }
    	@future(callout=true)
        public static void dispatchNewForm(Id managedRepairNetworkId){

            List<Managed_Repair_Network__c> mrnList = [SELECT Id, TreeRemovalWorkAuthReceived__c, TreeRemoveCOSReceived__c, Special_Circumstances_Approval_Received__c, Claim__c,
                                                       Service_Provider__r.Company_Name__c, Date_of_Loss__c, Policy_Number__c, Policyholder_Owner_Name__c, 
                                                       Policyholder_Phone__c, Policyholder_Point_of_Contact_Email__c, Street_Address__c, 
                                                       City__c, State__c, County__c, Zip_Code__c, Accounts__c, Accounts__r.Name, Service_Provider__r.ION_GroupId__c
                                                       FROM Managed_Repair_Network__c 
                                                       WHERE Id = :managedRepairNetworkId LIMIT 1];
            System.debug('IDDSD: '+managedRepairNetworkId+' '+mrnList[0].Service_Provider__r.ION_GroupId__c);
            
            IONAPIServiceExecute.dispatchFormFromApex(
                managedRepairNetworkId,
                mrnList[0].Service_Provider__r.ION_GroupId__c,
                'groupId'
            );
        }
}