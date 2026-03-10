@RestResource(urlMapping='/creatHRNClaimWebService/*')
global class creatHRNClaimWebService {    
    @HttpPost
    global static void doPost(){
        RestResponse res = RestContext.Response;
        Hancock_API_History__c history = new Hancock_API_History__c();
        history.Request_Name__c = 'Exemplar API Request';
                
        try {
            Boolean isError = false;
            String Msg = '';
            String body = RestContext.request.requestBody.toString();
            history.API_Request__c = body;
            HRNClaimAssignmentWrapper assignwrp = (HRNClaimAssignmentWrapper) JSON.deserialize(body,HRNClaimAssignmentWrapper.class);
            String claimtype = assignwrp.claimtype != '' && assignwrp.claimtype != Null ? assignwrp.claimtype : 'Managed Repair Network';
            Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(claimtype).getRecordTypeId();
            Case cs = New Case();
            cs.RecordTypeId = recordTypeId;
            if (checkBlank(assignwrp.mfnid)) {
                Msg = getErrorMsg(Msg, 'MFN Id');
                isError = true;
            } else {
                cs.MFN__c = assignwrp.mfnid;
            }
            if (checkBlank(assignwrp.claimnumber)) {
                Msg = getErrorMsg(Msg, 'Claim Number');
                isError = true;
            }
            cs.Claim__c = assignwrp.claimnumber;
            cs.Claim_Number__c = assignwrp.claimnumber;
            cs.Policy_Number__c = assignwrp.policynumber;
            cs.Insurance_Carrier__c = assignwrp.insurancecarrier;
            cs.Service_Requested__c = assignwrp.servicesrequested;
            cs.Other_Loss_Type__c = assignwrp.causeofloss;
            cs.Date_of_Loss__c = assignwrp.dateofloss;
            cs.Description_of_Loss_Area_s_Impacted__c = assignwrp.descriptionofdamageareasimpacted;
            cs.Emergency__c = assignwrp.emergencyresponseneeded;
            cs.Deductible_Amount__c = assignwrp.deductibleamount;
            cs.Is_this_a_CAT_Claim__c = assignwrp.isthisaCATclaim;
            cs.Adjuster_Name__c = assignwrp.adjustername;
            cs.Adjuster_Phone__c = assignwrp.adjusterphonenumber;
            cs.Adjuster_Email__c = assignwrp.adjusteremailaddress;
            cs.Is_Public_Adjuster_involved_in_the_claim__c = assignwrp.isthereapublicadjusterinvolvedinthisclaim == 'Yes' ? true : false;
            if (checkBlank(assignwrp.policyholdername)) {
                Msg = getErrorMsg(Msg, 'Policy Holder Name');
                isError = true;
            } else {
                cs.Policyholder_Owner_Name__c = assignwrp.policyholdername;
            }
            if (checkBlank(assignwrp.policyholderemail) && checkBlank(assignwrp.policyholderprimaryphone)) {
                Msg = getErrorMsg(Msg, 'Policy Holder Email or Phone');
                isError = true;
            }
            cs.Policyholder_Point_of_Contact_Email__c = assignwrp.policyholderemail;
            cs.Policyholder_Point_of_Contact_Phone_Numb__c =  assignwrp.policyholderprimaryphone;
            cs.Policyholder_Phone__c =  assignwrp.policyholdersecondaryphone;
            if (checkBlank(assignwrp.policyholdercity)) {
                Msg = getErrorMsg(Msg, 'Policy Holder City');
                isError = true;
            }
            cs.City__c = assignwrp.policyholdercity;
            if (checkBlank(assignwrp.policyholderzip)) {
                Msg = getErrorMsg(Msg, 'Policy Holder Zip');
                isError = true;
            }
            cs.Zip_code__c = assignwrp.policyholderzip;
            if (checkBlank(assignwrp.policyholderstate)) {
                Msg = getErrorMsg(Msg, 'Policy Holder State');
                isError = true;
            }
            cs.State__c = assignwrp.policyholderstate;
            if (checkBlank(assignwrp.policyholderstreet)) {
                Msg = getErrorMsg(Msg, 'Policy Holder Street');
                isError = true;
            }
            cs.Street_Address__c = assignwrp.policyholderstreet;
            if (checkBlank(assignwrp.account)) {
                Msg = getErrorMsg(Msg, 'Account');
                isError = true;
            } else {
                List<Account> accList = [Select Id From Account Where Exemplar_Account_Id__c =: assignwrp.account Limit 1];
                if (accList?.size() > 0) {
                    cs.AccountId = accList[0].Id;
                } else {
                    cs.AccountId = Label.Other_Account_Id;
                }
            }
            /*if (checkBlank(assignwrp.claimjobtype)) {
                Msg = getErrorMsg(Msg, 'Claim Job Type');
                isError = true;
            }*/
            if (!checkBlank(assignwrp.claimjobtype)) {
                List<Claim_Job_Type__mdt> cttmdt = [Select Id, Claim_Job_Type_Id__c, Claim_Job_Type__c From Claim_Job_Type__mdt Where Claim_Job_Type_Id__c =:assignwrp.claimjobtype Limit 1];
                if (cttmdt?.size() > 0) {
                    cs.Claim_Job_type__c = cttmdt[0].Claim_Job_Type__c;
                }
            }
            if (checkBlank(assignwrp.projectnumber)) {
                Msg = getErrorMsg(Msg, 'Project Number');
                isError = true;
            }
            cs.Exemplar_Project_Number__c = assignwrp.projectnumber;
            if (checkBlank(assignwrp.billingpointcontactemail)) {
                Msg = getErrorMsg(Msg, 'Billing Point of Contact Email');
                isError = true;
            }
            cs.Billing_Point_of_Contact_Email_Address__c = assignwrp.billingpointcontactemail;
            if (checkBlank(assignwrp.billingpointcontactname)) {
                Msg = getErrorMsg(Msg, 'Billing Point of Contact Name');
                isError = true;
            }
            cs.Billing_Point_of_Contact_Name__c = assignwrp.billingpointcontactname;
            cs.Billing_Point_of_Contact_Phone_Number__c = assignwrp.billingpointcontactphonenumber;
            cs.Case_Origins__c = assignwrp.claimorigin;
            cs.link_to_claim_system__c = assignwrp.linktoclaimsystem;
             if (checkBlank(assignwrp.exemplarprojectId)) {
                Msg = getErrorMsg(Msg, 'Exemplar ProjectId');
                isError = true;
            }
            cs.Exemplar_Project_Id__c = assignwrp.exemplarprojectId;
            if (isError) {
                res.statusCode = 400;
                res.responsebody = Blob.valueOf('{"message" : "'+Msg+' fields are Mandatory."}');
                
                history.Status_Code__c = String.valueOf(res.statusCode);
                history.API_Response__c = '{"message" : "'+Msg+' fields are Mandatory."}';
                insert history;
                return;
            }
            Upsert cs MFN__c;
            history.Case_Id__c = cs.Id;
            if (assignwrp.addresscomments != Null && assignwrp.addresscomments != '') {
                ContentNote contentNote = new ContentNote();
                contentNote.Title = 'Address comments from Exemplar';
                contentNote.Content = Blob.valueOf(assignwrp.addresscomments);
                insert contentNote;              
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.LinkedEntityId = cs.Id;
                cdl.ContentDocumentId = contentNote.Id;
                cdl.ShareType = 'V';
                insert cdl;
            }
            res.statusCode = 200;
            Msg = '{"message" : "Case Created Successfully. "';
            Msg += ',"CaseId" :"'+cs.Id+'"';
            if (claimtype == 'Managed Repair Network') {
                List<Managed_Repair_Network__c> mrnList = [Select Id, Name From Managed_Repair_Network__c Where Case__c =: cs.Id Limit 1];
                if (mrnList?.size() > 0) {
                    Msg += ',"MRNId" : "'+mrnList[0].Id +'"';
                    Msg += ',"MRN" : "'+mrnList[0].Name +'"';
                }
            }
            if (claimtype == 'Engineering') {
                List<Engineering__c> engList = [Select Id, Name From Engineering__c Where Case__c =: cs.Id Limit 1];
                if (engList?.size() > 0) {
                    Msg += ',"EngId" : "'+engList[0].Id +'"';
                    Msg += ',"Eng" : "'+engList[0].Name +'"';
                }
            }
            Msg += '}';
            res.responsebody = Blob.valueOf(Msg);
			history.API_Response__c = Msg;
        } catch( Exception e) {
            res.statusCode = 400;
            res.responsebody = Blob.valueOf('{"message" : "Error at Line No.'+e.getLineNumber()+' | Error Message :'+e.getMessage()+'"}');
            history.API_Response__c = '{"message" : "Error at Line No.'+e.getLineNumber()+' | Error Message :'+e.getMessage()+'"}';
        }
        history.Status_Code__c = String.valueOf(res.statusCode);
        insert history;
    }
    public static boolean checkBlank(String value) {
        if (value == null || value == ''){
            return true;
        } else {
            return false;
        }
    }
    public static String getErrorMsg(String msg, String field) {
        if (msg == null || msg == ''){
            return field;
        } else {
            return msg+', '+field;
        }
    }
}