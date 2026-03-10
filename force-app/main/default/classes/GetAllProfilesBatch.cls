global  class GetAllProfilesBatch  implements Database.Batchable<Profile__c> , Database.Stateful , Database.AllowsCallouts
{
    global list<String> profilesIds;
    global GetAllProfilesBatch(list<String> profilesIds1)
    {
        profilesIds = profilesIds1;
    }

    global  list<Profile__c> start(Database.BatchableContext bc) 
    {
        list<Profile__c> profiles = [SELECT id,Name,Profile_Id__c,CIR_AfterHoursBusinessEmail__c,CIR_PrimaryCredentialingContactEmail__c,
                                     CIR_AfterHoursBusinessPhone__c,CIR_BusinessPhoneNumber__c,CIR_DBA__c,CIR_NewAssignmentsEmail__c,Verified_Zip_Codes_1__c,
                                     Verified_Zip_Codes_2__c
                                     FROM Profile__c WHERE id in :profilesIds AND Profile_Id__c!=null];
        return profiles;
    }
    
    global  void execute(Database.BatchableContext BC, list<Profile__c>  profiles)
    {
        Boolean flag = false;
        String emailRegex = '([a-zA-Z0-9_\\-\\.]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})'; 
        Pattern MyPattern = Pattern.compile(emailRegex);
        
        list<CTS_ComplianceActivityLog__c>  cts_activityLogs = new list<CTS_ComplianceActivityLog__c>();
        list<CTSP_SharingandSyncing__c>  ctsp_SharingandSyncings = new list<CTSP_SharingandSyncing__c>();
        list<PC_Certs_Table__c>  pccts = new list<PC_Certs_Table__c>();
        list<PBLRL_Table__c>  pblrls = new list<PBLRL_Table__c>();
        list<STR_Service_Territory__c>  strsts = new list<STR_Service_Territory__c>();
        list<OwnerandPersonnelRequiredPersonnelTable__c>  oprpts = new list<OwnerandPersonnelRequiredPersonnelTable__c>();
        list<Rating_Review_Table__c>  rrts = new list<Rating_Review_Table__c>();
        list<References_Required_References_Table__c>  rrrts = new list<References_Required_References_Table__c>();
        list<CSPR_InsuranceCertificates__c>  csprics = new list<CSPR_InsuranceCertificates__c>();
        for(Profile__c  profile:profiles)
        {
            String url = 'https://app.profilegorilla.com/api/profile/getbyid?profileid='+profile.Profile_Id__c;
            String response = Callouts.callGet(url);
            Map<String,Object> response1 = (Map<String,Object>) JSON.deserializeUntyped(response);
            if(response1.keyset().contains('data'))
            {
                String responseString = String.valueOf( response1.get('data') );
                if(responseString.contains('Profile Not Found') )
                {
                    profile.Profile_error__c = responseString; 
                }
                else
                {
                    Map<String,Object> response2 = (Map<String,Object>) response1.get('data');
                    if(response2!=null)
                    {
                        profile.Name = String.valueOf(response2.get('ProfileName'));
                        profile.Profile_Description__c = String.valueOf(response2.get('ProfileDescription'));
                        profile.Profile_Status__c = String.valueOf(response2.get('ProfileStatus'));
                        profile.Profile_Template__c = String.valueOf(response2.get('ProfileTemplate'));
                        profile.CTS_Insurance_Status__c = String.valueOf(response2.get('ComplianceTrackingSensitiveInsuranceStatus'));
                        profile.CTS_W9_Status__c = String.valueOf(response2.get('ComplianceTrackingSensitiveW9Status'));
                        profile.CTS_Financial_Screen_Status__c = String.valueOf(response2.get('ComplianceTrackingSensitiveFinancialScreenStatus'));
                        profile.CTS_Background_Check_Status__c = String.valueOf(response2.get('ComplianceTrackingSensitiveBackgroundCheckStatus'));
                        profile.CTS_BackgroundCheckLevel__c = String.valueOf(response2.get('ComplianceTrackingSensitiveBackgroundCheckLevel'));
                        profile.CTS_BackgroundCheckSource__c = String.valueOf(response2.get('ComplianceTrackingSensitiveBackgroundCheckSource'));
                        profile.CTS_License_Status__c = String.valueOf(response2.get('ComplianceTrackingSensitiveLicenseStatus'));
                        profile.CTS_Certifications_Status__c = String.valueOf(response2.get('ComplianceTrackingSensitiveCertificationsStatus'));
                        profile.CTS_ReviewsandRatingsAverage__c = String.valueOf(response2.get('ComplianceTrackingSensitiveReviewsandRatingsAverage'));
                        profile.CTS_LicenseTypesSubmitted__c = String.valueOf(response2.get('ComplianceTrackingSensitiveLicenseTypesSubmitted'));
                        profile.CTS_CertificationTypesSubmitted__c = String.valueOf(response2.get('ComplianceTrackingSensitiveCertificationTypesSubmitted'));
                        profile.CTS_AccountIssueDate__c = String.valueOf(response2.get('ComplianceTrackingSensitiveAccountIssueDate'));
                        
                        profile.CTS_ParentChildSyncSelected__c = String.valueOf(response2.get('ComplianceTrackingSensitiveParentChildSyncSelected'));
                        profile.CIR_LegalCompanyName__c = String.valueOf(response2.get('CompanyInformationRequiredLegalCompanyName'));
                        profile.CIR_DBA__c = String.valueOf(response2.get('CompanyInformationRequiredDBA'));
                        profile.CIR_CompanyType__c = String.valueOf(response2.get('CompanyInformationRequiredCompanyType'));
                        profile.CIR_YearFounded__c = String.valueOf(response2.get('CompanyInformationRequiredYearFounded'));
                        profile.CIRNumberofEmployees__c    = String.valueOf(response2.get('CompanyInformationRequiredNumberofEmployees'));
                        
                        
                        profile.CIR_CompanyLogo__c = String.valueOf(response2.get('CompanyInformationRequiredCompanyLogo'));
                        profile.CIR_Website__c = String.valueOf(response2.get('CompanyInformationRequiredWebsite'));
                        profile.CIR_BusinessPhoneNumber__c = String.valueOf(response2.get('CompanyInformationRequiredBusinessPhoneNumber'));
                        profile.CIR_AfterHoursBusinessPhone__c = String.valueOf(response2.get('CompanyInformationRequiredAfterHoursBusinessPhone'));
                        profile.CIR_PrimaryCredentialingContactEmail__c = String.valueOf(response2.get('CompanyInformationRequiredPrimaryCredentialingContactEmail'));
                        //profile.CIR_NewAssignmentsEmail__c = String.valueOf(response2.get('CompanyInformationRequiredNewAssignmentsEmail'));
                        String email = String.valueOf(response2.get('CompanyInformationRequiredNewAssignmentsEmail'));
                        Matcher MyMatcher = MyPattern.matcher(email);
                        if(MyMatcher!=null &&  MyMatcher.matches())
                        {
                            profile.CIR_NewAssignmentsEmail__c = email;
                        }
                        else if(email.length() < 256)
                        {
                            profile.CIR_NewAssignmentsEmail_Incorrect__C = email;
                        }
                        //profile.CIR_AfterHoursBusinessEmail__c = String.valueOf(response2.get('CompanyInformationRequiredAfterHoursBusinessEmail'));
                        email = String.valueOf(response2.get('CompanyInformationRequiredAfterHoursBusinessEmail'));
                        MyMatcher = MyPattern.matcher(email);
                        if(MyMatcher!=null &&  MyMatcher.matches())
                        {
                            profile.CIR_AfterHoursBusinessEmail__c = email;
                        }
                        else if(email.length() < 256)
                        {
                            profile.CIR_AfterHoursBusinessEmail_Incorrect__c = email;
                        }
                        //profile.CIR_AfterHoursBusinessPhone__c = String.valueOf(response2.get('CompanyInformationRequiredAfterHoursBusinessPhone'));
                        profile.CIRDoyouofferaWarranty__c = String.valueOf(response2.get('CompanyInformationRequiredDoyouofferaWarranty'));
                        profile.CIR_DoyouhaveQualityAssuranceProgram__c = String.valueOf(response2.get('CompanyInformationRequiredDoyouhaveQualityAssuranceProgram'));
                        profile.CIRDYSGE_FriendlyRestorationPractices__c = String.valueOf(response2.get('CompanyInformationRequiredDoyouspecializeinGreenEnvironmentallyFriendlyRestorationPractices'));
                        profile.CIRDYCP_CommunityServiceProjects__c = String.valueOf(response2.get('CompanyInformationRequiredDoesyourCompanyparticipateinCommunityServiceProjects'));
                        
                        profile.PBLAR_Address__c = String.valueOf(response2.get('PhysicalBusinessLocationAddressRequiredAddress'));
                        profile.PBLAR_FloorSuiteBldgNumber__c = String.valueOf(response2.get('PhysicalBusinessLocationAddressRequiredFloorSuiteBldgNumber'));
                        profile.PBLAR_City__c = String.valueOf(response2.get('PhysicalBusinessLocationAddressRequiredCity'));
                        profile.PBLAR_StateProvince__c = String.valueOf(response2.get('PhysicalBusinessLocationAddressRequiredStateProvince'));
                        profile.PBLAR_ZipPostalCode__c = String.valueOf(response2.get('PhysicalBusinessLocationAddressRequiredZipPostalCode'));
                        profile.PBLAR_LocationZonedforCommercialUse__c = String.valueOf(response2.get('PhysicalBusinessLocationAddressRequiredLocationZonedforCommercialUse'));
                        profile.MAR_Address__c = String.valueOf(response2.get('MailingAddressRequiredAddress'));
                        profile.MAR_FloorSuiteBldgNumber__c = String.valueOf(response2.get('MailingAddressRequiredFloorSuiteBldgNumber'));
                        profile.MAR_City__c = String.valueOf(response2.get('MailingAddressRequiredCity'));
                        profile.MAR_StateProvince__c = String.valueOf(response2.get('MailingAddressRequiredStateProvince'));
                        profile.MAR_ZipPostalCode__c = String.valueOf(response2.get('MailingAddressRequiredZipPostalCode'));
                        profile.FIR_TaxIDNumber__c = String.valueOf(response2.get('FinancialInformationRequiredTaxIDNumber'));
                        profile.FIR_UploadSignedW9__c = String.valueOf(response2.get('FinancialInformationRequiredUploadSignedW9'));
                        profile.FIR_W9ExpDate__c = String.valueOf(response2.get('FinancialInformationRequiredW9ExpDate'));
                        profile.FIR_UploadFinancialScreenReport__c = String.valueOf(response2.get('FinancialInformationRequiredUploadFinancialScreenReport'));
                        profile.IPTS_GLPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveGLPolicyLimits'));
                        profile.IPTS_GLExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveGLExpDate'));
                        profile.IPTS_ALPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveALPolicyLimits'));
                        profile.IPTS_ALExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveALExpDate'));
                        profile.IPTS_ULPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveULPolicyLimits'));
                        profile.IPTS_ULExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveULExpDate'));
                        profile.IPTS_WCELPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveWCELPolicyLimits'));
                        profile.IPTS_WCELExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveWCELExpDate'));
                        profile.IPTS_CPLPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveCPLPolicyLimits'));
                        profile.IPTS_CPLExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveCPLExpDate'));
                        profile.IPTS_BaileesPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveBaileesPolicyLimits'));
                        profile.IPTS_BaileesExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveBaileesExpDate'));
                        profile.IPTS_PLPPolicyLimits__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitivePLPolicyLimits'));
                        profile.IPTS_PLExpDate__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitivePLExpDate'));
                        profile.IPTSGLCPLEndorsementsonFile__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveGLCPLEndorsementsonFile'));
                        profile.IPTSWaiverofSubrogation__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveWaiverofSubrogation'));
                        profile.IPTSCompanyOwnedVehicles__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveCompanyOwnedVehicles'));
                        profile.IPTSWorkersCompExclusions__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveWorkersCompExclusions'));
                        profile.IPTSBaileesInTransitLimitShown__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveBaileesInTransitLimitShown'));
                        profile.IPTSOpsLanguageStatus__c = String.valueOf(response2.get('InsurancePolicyTrackingSensitiveOpsLanguageStatus'));
                        profile.OPR_BackgroundCheckAttestationUpload__c = String.valueOf(response2.get('OwnerandPersonnelRequiredBackgroundCheckAttestationUpload'));
                        profile.SPR_ServicesPerformed__c = String.valueOf(response2.get('ServicesPerformedRequiredServicesPerformed'));
                        profile.SPR_FireSmokeRestorationQualifier__c = String.valueOf(response2.get('ServicesPerformedRequiredFireSmokeRestorationQualifier'));
                        profile.SPR_MoldQualifier__c = String.valueOf(response2.get('ServicesPerformedRequiredMoldQualifier'));
                        profile.SPR_RoofingQualifier__c = String.valueOf(response2.get('ServicesPerformedRequiredRoofingQualifier'));
                        profile.SPR_TraumaBioHazardQualifier__c = String.valueOf(response2.get('ServicesPerformedRequiredTraumaBioHazardQualifier'));
                        profile.STR_XactimateAddress__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredXactimateAddress'));
                        profile.STR_XactimateVersion__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredXactimateVersion'));
                        profile.STR_DoyouuseXactAnalysis__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseXactAnalysis'));
                        profile.STR_SymbilityID__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredSymbilityID'));
                        profile.STR_DoyouuseSymbilityMobileClaims__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseSymbilityMobileClaims'));
                        profile.STR_DoyouuseEagleView__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseEagleView'));
                        profile.STR_DoyouuseHOVER__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseHOVER'));
                        profile.STR_DoyouuseDrones__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseDrones'));
                        profile.STR_DoyouuseMatterport__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseMatterport'));
                        profile.STR_DoyouuseMICA__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseMICA'));
                        profile.STR_DoyouuseMoistureMapper__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseMoistureMapper'));
                        profile.STR_DoyouusePrimeContractor__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouusePrimeContractor'));
                        profile.STR_InHouseIICRCS500DryingSoftwareName__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredInHouseIICRCS500DryingSoftwareName'));
                        profile.STR_DoyouuseQualityAssist__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseQualityAssist'));
                        profile.STR_DoyouuseSettleAssist__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseSettleAssist'));
                        profile.STR_DoyouuseEncircle__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseEncircle'));
                        profile.STR_DoyouuseDocuSketch__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseDocuSketch'));
                        profile.STR_DoyouuseITELNow__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseITELNow'));
                        profile.STR_DoyouuseLivegenic__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseLivegenic'));
                        profile.STR_DoyouuseLibrestream__c = String.valueOf(response2.get('SoftwareandTechnologyRequiredDoyouuseLibrestream'));
                        profile.POAR_HowwouldyoudescribeyourCompanyStruc__c = String.valueOf(response2.get('ParentOrganizationAffiliationRequiredHowwouldyoudescribeyourCompanyStructure'));
                        profile.POARH_wouldyoudescribethisspecificLocati__c = String.valueOf(response2.get('ParentOrganizationAffiliationRequiredHowwouldyoudescribethisspecificLocation'));
                        profile.POARH_doyoureceiveAssignments__c = String.valueOf(response2.get('ParentOrganizationAffiliationRequiredHowdoyoureceiveAssignments'));
                        profile.POAR_WTCNOY_CorporateHeadquartersorFranc__c = String.valueOf(response2.get('ParentOrganizationAffiliationRequiredWhatistheCompanyNameofyourCorporateHeadquartersorFranchisor'));
                        profile.POAR_HeadquartersProfileGUID__c = String.valueOf(response2.get('ParentOrganizationAffiliationRequiredHeadquartersProfileGUID'));
                        profile.BPUP_streetViewofBusinesswithSignage__c = String.valueOf(response2.get('BusinessPhotosUploadPhotoStreetViewofBusinesswithSignage'));
                        profile.BPUP_PublicEntrancewithDoorSign__c = String.valueOf(response2.get('BusinessPhotosUploadPhotoPublicEntrancewithDoorSign'));
                        profile.BPUP_ReceptionArea__c = String.valueOf(response2.get('BusinessPhotosUploadPhotoReceptionArea'));
                        profile.BPUP_ProductShowRoom__c = String.valueOf(response2.get('BusinessPhotosUploadPhotoProductShowRoom'));
                        profile.BPUP_Warehouse__c = String.valueOf(response2.get('BusinessPhotosUploadPhotoWarehouse'));
                        profile.BPUP_CompanyMarkedVehicle__c = String.valueOf(response2.get('BusinessPhotosUploadPhotoCompanyMarkedVehicle'));
                        profile.BADDO_8aCertifiedBusiness__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptional8aCertifiedBusiness'));
                        profile.BADDO_HUBZoneCertifiedBusinessHUB__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalHUBZoneCertifiedBusinessHUB'));
                        profile.Baddo_SmallCertifiedBusinessSB__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalSmallCertifiedBusinessSB'));
                        profile.BADDO_SmallDisadvantagedBusinessSDB__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalSmallDisadvantagedBusinessSDB'));
                        profile.BADDO_DisadvantagedBusinessEnterpriseDBE__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalDisadvantagedBusinessEnterpriseDBE'));
                        profile.BADDO_MinorityBusinessEnterpriseMBE__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalMinorityBusinessEnterpriseMBE'));
                        profile.BADDO_WomenOwnedSmallBusinessWOSB__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalWomenOwnedSmallBusinessWOSB'));
                        profile.BADDO_WomanBusinessEnterpriseWBE__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalWomanBusinessEnterpriseWBE'));
                        profile.BADDO_VeteranOwnedBusinessVOB__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalVeteranOwnedBusinessVOB'));
                        profile.BADDO_ServiceDisabledVeteranOwnedSmallBu__c = String.valueOf(response2.get('BusinessandDiversityDesignationsOptionalServiceDisabledVeteranOwnedSmallBusinessSDVOSB'));
                        profile.Cspr_PreQualManaged__c = String.valueOf(response2.get('ClientSectionPreferredRepairPreQualManaged'));
                        profile.CSPR_ClientNotes__c = String.valueOf(response2.get('ClientSectionPreferredRepairClientNotes'));
                        profile.CSPR_ClientComplianceStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairClientComplianceStatus'));
                        profile.CSPR_ClientInsuranceStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairClientInsuranceStatus'));
                        profile.CSPR_GLStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairGLStatus'));
                        profile.CSPR_ALStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairALStatus'));
                        profile.CSPR_ULStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairULStatus'));
                        profile.CSPR_WCELStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairWCELStatus'));
                        profile.CSPR_CPLStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairCPLStatus'));
                        profile.CSPR_BaileesStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairBaileesStatus'));
                        profile.CSPR_PLStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairPLStatus'));
                        profile.CSPR_AddtInsdCertHolderStatus__c = String.valueOf(response2.get('ClientSectionPreferredRepairAddtInsdCertHolderStatus'));
                        String serviceProviderId =  String.valueOf(response2.get('ClientSectionPreferredRepairPRNUniqueID'));
                        
                        if(profile.CSPR_ClientComplianceStatus__c != null){
                            profile.Profile_Status__c = profile.CSPR_ClientComplianceStatus__c.replace(';','');
                        }
                        
                        Service_Provider_Questionnaire__c serviceProvider = new Service_Provider_Questionnaire__c();
                        
                        list<Service_Provider_Questionnaire__c> serviceProviders = [SELECT Id, Name,Zip_Codes__c,Verified_Zip_Codes_1__c,Verified_Zip_Codes_2__c
                                                                                    FROM Service_Provider_Questionnaire__c WHERE id=:serviceProviderId];
                        if(  serviceProviders.size()>0 )
                        {
                            serviceProvider = serviceProviders[0];
                            profile.Service_Provider__c = serviceProvider.Id;
                            serviceProvider.Name = String.valueOf(response2.get('ProfileName'));
                            String ServicesPerformed =  String.valueOf(response2.get('ServicesPerformedRequiredServicesPerformed'));
                            if(ServicesPerformed != null)
                            {
                                serviceProvider.Services_Performed__c = ServicesPerformed;
                                list<String> ServicesPerformedList = ServicesPerformed.split(';');
                                if(ServicesPerformedList.contains('Contractor - Commercial')) {  serviceProvider.Contractor_Commercial__c = 'Yes';     } else{  serviceProvider.Contractor_Commercial__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Construction Expert'))  { serviceProvider.Contractor_Construction_Expert__c = 'Yes';  }else{  serviceProvider.Contractor_Construction_Expert__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Contractor Referral')) { serviceProvider.Contractor_Contractor_Referral__c = 'Yes'; }else{  serviceProvider.Contractor_Contractor_Referral__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - GC'))  { serviceProvider.General_Contractor__c = 'Yes';  }else{  serviceProvider.General_Contractor__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Pool Enclosures'))  { serviceProvider.Contractor_Pool_Enclosures__c = 'Yes';  }else{  serviceProvider.Contractor_Pool_Enclosures__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Residential'))  { serviceProvider.Contractor_Residential__c = 'Yes';   }else{  serviceProvider.Contractor_Residential__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Fire')) {  serviceProvider.FireSmoke_Cleaning__c = 'Yes';   }else{  serviceProvider.FireSmoke_Cleaning__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Hail Damage'))  { serviceProvider.Contractor_Restoration_Hail_Damage__c = 'Yes'; }else{  serviceProvider.Contractor_Restoration_Hail_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Ice Damage')) { serviceProvider.Contractor_Restoration_Ice_Damage__c = 'Yes'; }else{  serviceProvider.Contractor_Restoration_Ice_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Lightning Damage')) {  serviceProvider.LightningSurge_Damage__c = 'Yes';  }else{  serviceProvider.LightningSurge_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Mold Damage')) { serviceProvider.Contractor_Restoration_Mold_Damage__c = 'Yes';  }else{  serviceProvider.Contractor_Restoration_Mold_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Smoke'))   {   serviceProvider.Contractor_Restoration_Smoke__c = 'Yes';  }else{  serviceProvider.Contractor_Restoration_Smoke__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Structural Damage by Vehicle')) {  serviceProvider.Contractor_Restoration_Structural_Damage__c = 'Yes';  }else{  serviceProvider.Contractor_Restoration_Structural_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Terrorism Damage')) { serviceProvider.Contractor_Restoration_Terrorism_Damage__c = 'Yes'; }else{  serviceProvider.Contractor_Restoration_Terrorism_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Water Damage'))  { serviceProvider.Water_Mitigation__c = 'Yes';  }else{  serviceProvider.Water_Mitigation__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Restoration - Wind Damage'))  { serviceProvider.Contractor_Restoration_Wind_Damage__c = 'Yes';  }else{  serviceProvider.Contractor_Restoration_Wind_Damage__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Asphalt Repair'))  { serviceProvider.Contractor_Single_Trade_Asphalt_Repa__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Asphalt_Repa__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Carpentry'))  { serviceProvider.Contractor_Single_Trade_Carpentry__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Carpentry__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Concrete Repair'))  { serviceProvider.Contractor_Single_Trade_Concrete_Repair__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Concrete_Repair__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Countertops'))  { serviceProvider.Contractor_Single_Trade_Countertops__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Countertops__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Drywall'))  { serviceProvider.Contractor_Single_Trade_Drywall__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Drywall__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Fencing'))  { serviceProvider.Contractor_Single_Trade_Fencing__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Fencing__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Flooring'))  { serviceProvider.Flooring__c = 'Yes';  }else{  serviceProvider.Flooring__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Garage Door'))  { serviceProvider.Contractor_Single_Trade_Garage_Door__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Garage_Door__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - HVAC'))  { serviceProvider.HVAC__c = 'Yes';  }else{  serviceProvider.HVAC__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Insulation'))  { serviceProvider.Contractor_Single_Trade_Insulation__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Insulation__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Masonry'))  { serviceProvider.Contractor_Single_Trade_Masonry__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Masonry__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Paint'))  { serviceProvider.Contractor_Single_Trade_Paint__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Paint__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Plumbing'))  { serviceProvider.Plumbing__c = 'Yes';  }else{  serviceProvider.Plumbing__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Roofing'))  { serviceProvider.Contractor_Single_Trade_Roofing__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Roofing__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Single Trade - Siding'))  { serviceProvider.Contractor_Single_Trade_Siding__c = 'Yes';  }else{  serviceProvider.Contractor_Single_Trade_Siding__c = 'No'; }
                                if(ServicesPerformedList.contains('Contractor - Water Mitigation'))  { serviceProvider.Contractor_Water_Mitigation__c = 'Yes';  }else{  serviceProvider.Contractor_Water_Mitigation__c = 'No'; }
                                if(ServicesPerformedList.contains('Engineering - Cause/Origin'))  { serviceProvider.Origin_and_Causation__c = 'Yes';  }else{  serviceProvider.Origin_and_Causation__c = 'No'; }
                                if(ServicesPerformedList.contains('Engineering - Electrical'))  { serviceProvider.Electrical__c = 'Yes';  }else{  serviceProvider.Electrical__c = 'No'; }
                                if(ServicesPerformedList.contains('Engineering - Envinronmental'))  { serviceProvider.Engineering_Envinronmental__c = 'Yes';  } else{  serviceProvider.Engineering_Envinronmental__c = 'No'; }
                                if(ServicesPerformedList.contains('Engineering - Geotechnical'))  { serviceProvider.Geo_Technical_Engineering_Services__c = 'Yes';  } else{  serviceProvider.Geo_Technical_Engineering_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Engineering - Structural'))  { serviceProvider.Structural_Engineering__c = 'Yes';  } else{  serviceProvider.Structural_Engineering__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Abatement - Asbestos'))  { serviceProvider.Expert_Services_Abatement_Asbestos__c = 'Yes';  } else{  serviceProvider.Expert_Services_Abatement_Asbestos__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Abatement - Lead'))  { serviceProvider.Expert_Services_Abatement_Lead__c = 'Yes';  } else{  serviceProvider.Expert_Services_Abatement_Lead__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Abatement - Mold'))  { serviceProvider.Expert_Services_Abatement_Mold__c = 'Yes';  } else{  serviceProvider.Expert_Services_Abatement_Mold__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Appliance Repair'))  { serviceProvider.Expert_Services_Appliance_Repair__c = 'Yes';  } else{  serviceProvider.Expert_Services_Appliance_Repair__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Cabinet/Furniture Restoration'))  { serviceProvider.Furniture_Refinishing__c = 'Yes';  } else{  serviceProvider.Furniture_Refinishing__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Cleaning - Carpet'))  { serviceProvider.Expert_Services_Cleaning_Carpet__c = 'Yes';  } else{  serviceProvider.Expert_Services_Cleaning_Carpet__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Cleaning - Contents'))  { serviceProvider.Content_Cleaning__c = 'Yes';  }  else{  serviceProvider.Content_Cleaning__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Cleaning - Structural'))  { serviceProvider.Expert_Services_Cleaning_Structural__c = 'Yes';  }  else{  serviceProvider.Expert_Services_Cleaning_Structural__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Cleaning - Structural Smoke / Fire'))  { serviceProvider.Expert_Services_Cleaning_Structural_Fire__c = 'Yes';  }  else{  serviceProvider.Expert_Services_Cleaning_Structural_Fire__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Cleaning - Textile'))  { serviceProvider.Textile_Restoration__c = 'Yes';  }  else{  serviceProvider.Textile_Restoration__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Contents Pack - out'))  { serviceProvider.Expert_Services_Contents_Pack_out__c = 'Yes';  }  else{  serviceProvider.Expert_Services_Contents_Pack_out__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Disinfecting Services'))  { serviceProvider.Expert_Services_Disinfecting_Services__c = 'Yes';  }  else{  serviceProvider.Expert_Services_Disinfecting_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Drones'))  { serviceProvider.Expert_Services_Drones__c = 'Yes';  }  else{  serviceProvider.Expert_Services_Drones__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Electronics & Documents Restoration'))  { serviceProvider.Expert_Services_Electronics_Document__c = 'Yes';  } else{  serviceProvider.Expert_Services_Electronics_Document__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Emergency Board - up'))  { serviceProvider.Emergency_Board_up_Tarping__c = 'Yes';  } else{  serviceProvider.Emergency_Board_up_Tarping__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Home Inspection'))  { serviceProvider.Expert_Services_Home_Inspection__c = 'Yes';  } else{  serviceProvider.Expert_Services_Home_Inspection__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Indoor Air Quality'))  { serviceProvider.Expert_Services_Indoor_Air_Quality__c = 'Yes';  } else{  serviceProvider.Expert_Services_Indoor_Air_Quality__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Leak & Line Detection'))  { serviceProvider.Leak_Line_Detection__c = 'Yes';  } else{  serviceProvider.Leak_Line_Detection__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Loss of Use Support'))  { serviceProvider.Expert_Services_Loss_of_Use_Supporta__c = 'Yes';  } else{  serviceProvider.Expert_Services_Loss_of_Use_Supporta__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Mold Assessment'))  { serviceProvider.Expert_Services_Mold_Assessment__c = 'Yes';  } else{  serviceProvider.Expert_Services_Mold_Assessment__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Sanitizing Services'))  { serviceProvider.Expert_Services_Sanitizing_Services__c = 'Yes';  } else{  serviceProvider.Expert_Services_Sanitizing_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Snow / Ice Removal'))  { serviceProvider.Expert_Services_Snow_Ice_Removal__c = 'Yes';  } else{  serviceProvider.Expert_Services_Snow_Ice_Removal__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Tarping'))  { serviceProvider.Tarping__c = 'Yes';  } else{  serviceProvider.Tarping__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Temporary Housing and Hotels'))  { serviceProvider.Temporary_Housing__c = 'Yes';  } else{  serviceProvider.Temporary_Housing__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Testing Services'))  { serviceProvider.Testing_Services__c = 'Yes';  } else{  serviceProvider.Testing_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Trauma/Bio - Hazard'))  { serviceProvider.Trauma_Bio_Hazard_Clean_up__c = 'Yes';  } else{  serviceProvider.Trauma_Bio_Hazard_Clean_up__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Services - Tree Removal'))  { serviceProvider.Tree_Removal__c = 'Yes';  } else{  serviceProvider.Tree_Removal__c = 'No'; }
                                if(ServicesPerformedList.contains('Animal Removal'))  { serviceProvider.Animal_Removal__c = 'Yes';  }else{  serviceProvider.Animal_Removal__c = 'No'; }
                                if(ServicesPerformedList.contains('Board-up'))  { serviceProvider.Board_up__c = 'Yes';  } else{  serviceProvider.Board_up__c = 'No'; }
                                if(ServicesPerformedList.contains('Cabinet Repair'))  { serviceProvider.Cabinet_Repair__c = 'Yes';  } else{  serviceProvider.Cabinet_Repair__c = 'No'; }
                                if(ServicesPerformedList.contains('Cabinetry Repair'))  { serviceProvider.Cabinetry_Repair__c = 'Yes';  } else{  serviceProvider.Cabinetry_Repair__c = 'No'; }
                                if(ServicesPerformedList.contains('Demolition'))  { serviceProvider.Demolition__c = 'Yes';  } else{  serviceProvider.Demolition__c = 'No'; }
                                if(ServicesPerformedList.contains('Drone Inspections'))  { serviceProvider.Drone_Inspections__c = 'Yes';  } else{  serviceProvider.Drone_Inspections__c = 'No'; }
                                if(ServicesPerformedList.contains('Electrical System Assessments'))  { serviceProvider.Electrical_System_Assessments__c = 'Yes';  } else{  serviceProvider.Electrical_System_Assessments__c = 'No'; }
                                if(ServicesPerformedList.contains('Electrician'))  { serviceProvider.Electrician__c = 'Yes';  } else{  serviceProvider.Electrician__c = 'No'; }
                                if(ServicesPerformedList.contains('Electronics Restoration'))  { serviceProvider.Electronics_Restoration__c = 'Yes';  } else{  serviceProvider.Electronics_Restoration__c = 'No'; }
                                if(ServicesPerformedList.contains('Emergency Response - Fire'))  { serviceProvider.Emergency_Response_Fire__c = 'Yes';  } else{  serviceProvider.Emergency_Response_Fire__c = 'No'; }
                                if(ServicesPerformedList.contains('Emergency Service Fees') || ServicesPerformedList.contains('Emergency Services'))  { serviceProvider.Emergency_Services__c = 'Yes';  } else{  serviceProvider.Emergency_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Equipment Damage Evaluations'))  { serviceProvider.Equipment_Damage_Evaluations__c = 'Yes';  } else{  serviceProvider.Equipment_Damage_Evaluations__c = 'No'; }
                                if(ServicesPerformedList.contains('Expert Roofing Assessments'))  { serviceProvider.Expert_Roofing_Assessments__c = 'Yes';  } else{  serviceProvider.Expert_Roofing_Assessments__c = 'No'; }
                                if(ServicesPerformedList.contains('Explosions'))  { serviceProvider.Explosions__c = 'Yes';  } else{  serviceProvider.Explosions__c = 'No'; }
                                if(ServicesPerformedList.contains('Flooring Assessments'))  { serviceProvider.Flooring_Assessments__c = 'Yes';  } else{  serviceProvider.Flooring_Assessments__c = 'No'; }
                                if(ServicesPerformedList.contains('Identify/Design Load-Bearing Walls'))  { serviceProvider.IdentifyDesign_Load_Bearing_Walls__c = 'Yes';  } else{  serviceProvider.IdentifyDesign_Load_Bearing_Walls__c = 'No'; }
                                if(ServicesPerformedList.contains('Indoor Air Quality Assessments'))  { serviceProvider.Indoor_Air_Quality_Assessments__c = 'Yes';  } else{  serviceProvider.Indoor_Air_Quality_Assessments__c = 'No'; }
                                if(ServicesPerformedList.contains('Indoor Air Quality Investigations'))  { serviceProvider.Indoor_Air_Quality_Investigations__c = 'Yes';  } else{  serviceProvider.Indoor_Air_Quality_Investigations__c = 'No'; }
                                if(ServicesPerformedList.contains('Industrial Hygiene and Toxicology'))  { serviceProvider.Industrial_Hygiene_and_Toxicology__c = 'Yes';  } else{  serviceProvider.Industrial_Hygiene_and_Toxicology__c = 'No'; }
                                if(ServicesPerformedList.contains('Laboratory Services'))  { serviceProvider.Laboratory_Services__c = 'Yes';  } else{  serviceProvider.Laboratory_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Ladder Assist'))  { serviceProvider.Ladder_Assist__c = 'Yes';  } else{  serviceProvider.Ladder_Assist__c = 'No'; }
                                if(ServicesPerformedList.contains('Mechanical and HVAC Systems'))  { serviceProvider.Mechanical_and_HVAC_Systems__c = 'Yes';  } else{  serviceProvider.Mechanical_and_HVAC_Systems__c = 'No'; }
                                if(ServicesPerformedList.contains('Ozone/Hydroxyl'))  { serviceProvider.OzoneHydroxyl__c = 'Yes';  } else{  serviceProvider.OzoneHydroxyl__c = 'No'; }
                                if(ServicesPerformedList.contains('Pack-out'))  { serviceProvider.Pack_out__c = 'Yes';  } else{  serviceProvider.Pack_out__c = 'No'; }
                                if(ServicesPerformedList.contains('Pack-out/Moving Storage'))  { serviceProvider.Pack_outMoving_Storage__c = 'Yes';  } else{  serviceProvider.Pack_outMoving_Storage__c = 'No'; }
                                if(ServicesPerformedList.contains('Please attach coverage zipcodes list in'))  { serviceProvider.Please_attach_coverage_zipcodes_list_in__c = 'Yes';  } else{  serviceProvider.Please_attach_coverage_zipcodes_list_in__c = 'No'; }
                                if(ServicesPerformedList.contains('Plumbing Repair'))  { serviceProvider.Plumbing_Repair__c = 'Yes';  } else{  serviceProvider.Plumbing_Repair__c = 'No'; }
                                if(ServicesPerformedList.contains('Plumbing System Evaluations'))  { serviceProvider.Plumbing_System_Evaluations__c = 'Yes';  } else{  serviceProvider.Plumbing_System_Evaluations__c = 'No'; }
                                if(ServicesPerformedList.contains('Roof Design Evaluations'))  { serviceProvider.Roof_Design_Evaluations__c = 'Yes';  } else{  serviceProvider.Roof_Design_Evaluations__c = 'No'; }
                                if(ServicesPerformedList.contains('Structural Repair Recommendations'))  { serviceProvider.Structural_Repair_Recommendations__c = 'Yes';  } else{  serviceProvider.Structural_Repair_Recommendations__c = 'No'; }
                                if(ServicesPerformedList.contains('Subrogation/Recovery'))  { serviceProvider.SubrogationRecovery__c = 'Yes';  } else{  serviceProvider.SubrogationRecovery__c = 'No'; }
                                if(ServicesPerformedList.contains('Tree Removal/Crane Services'))  { serviceProvider.Tree_RemovalCrane_Services__c = 'Yes';  } else{  serviceProvider.Tree_RemovalCrane_Services__c = 'No'; }
                                if(ServicesPerformedList.contains('Window and Door Replacement'))  { serviceProvider.Window_and_Door_Replacement__c = 'Yes';  } else{  serviceProvider.Window_and_Door_Replacement__c = 'No'; }
                               // if(ServicesPerformedList.contains('Company Name'))  { serviceProvider.Company_Name__c = 'Yes';  } else{  serviceProvider.Company_Name__c = 'No'; }
                                if(ServicesPerformedList.contains('Off-Site Storage'))  { serviceProvider.Off_Site_Storage__c = 'Yes';  } else{  serviceProvider.Off_Site_Storage__c = 'No'; }
                                if(ServicesPerformedList.contains('Production Status'))  { serviceProvider.Production_Status__c = 'Yes';  } else{  serviceProvider.Production_Status__c = 'No'; }
                                
                                if(ServicesPerformedList.contains('Suspended'))  { serviceProvider.Suspended__c = 'Yes';  } else{  serviceProvider.Suspended__c = 'No'; }
                                if(ServicesPerformedList.contains('Remediation - Asbestos'))  { serviceProvider.Remediation_Asbestos__c = 'Yes';  } else{  serviceProvider.Remediation_Asbestos__c = 'No'; }
                                if(ServicesPerformedList.contains('Remediation - Lead'))  { serviceProvider.Remediation_Lead__c = 'Yes';  } else{  serviceProvider.Remediation_Lead__c = 'No'; }
                                if(ServicesPerformedList.contains('Remediation - Mold'))  { serviceProvider.Remediation_Mold__c = 'Yes';  } else{  serviceProvider.Remediation_Mold__c = 'No'; }
                                
                            }
                            serviceProvider.profile_Status__c =  profile.Profile_Status__c;
                            //58346 - Removing Status update
                            /*if(profile.Profile_Status__c == 'Compliant'){
                                serviceProvider.Status__c = 'Active';
                            }*/
                            serviceProvider.Email__c =  profile.CIR_PrimaryCredentialingContactEmail__c;
                            serviceProvider.CIR_AfterHoursBusinessEmail__c =  profile.CIR_AfterHoursBusinessEmail__c;
                            serviceProvider.CIR_AfterHoursBusinessPhone__c =  profile.CIR_AfterHoursBusinessPhone__c;
                            serviceProvider.Phone_Number__c =  profile.CIR_BusinessPhoneNumber__c;
                            serviceProvider.DBA__c =  profile.CIR_DBA__c;
                            serviceProvider.Assignment_E_mail__c =  profile.CIR_NewAssignmentsEmail__c;
                            serviceProvider.Symbility_ID__c =  String.valueOf(response2.get('SoftwareandTechnologyRequiredSymbilityID'));
                            serviceProvider.Xactnet_Address__c =  String.valueOf(response2.get('SoftwareandTechnologyRequiredXactimateAddress'));
                            serviceProvider.Legal_Company_Name__c = String.valueOf(response2.get('CompanyInformationRequiredLegalCompanyName'));
                            serviceProvider.Profile__c = profile.Id;
                        }
                        
                        if(response2.keySet().contains('ComplianceTrackingSensitiveComplianceActivityLog'))
                        {
                            list<Object> objs = (list<Object>)response2.get('ComplianceTrackingSensitiveComplianceActivityLog');
                            for(Object obj:objs)
                            {
                                CTS_ComplianceActivityLog__c  cts_activityLog = new CTS_ComplianceActivityLog__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                if(response3.get('ComplianceTrackingSensitiveComplianceActivityLogUpdateDate') != null && response3.get('ComplianceTrackingSensitiveComplianceActivityLogUpdateDate')!='')
                                {
                                    cts_activityLog.CTS_ComplianceActivityLogUpdateDate__c = Date.valueOf( String.valueOf(  response3.get('ComplianceTrackingSensitiveComplianceActivityLogUpdateDate')  ));   
                                }
                                cts_activityLog.CTS_ComplianceActivityLogUpdateNote__c = String.valueof(response3.get('ComplianceTrackingSensitiveComplianceActivityLogUpdateNote'));
                                cts_activityLog.CTSC_ActivityLogTableRowUniqueIdentifier__c = String.valueOf(response3.get('ComplianceTrackingSensitiveComplianceActivityLogTableRowUniqueIdentifier'));
                                cts_activityLog.profile__c = profile.Id;
                                cts_activityLogs.add(cts_activityLog);
                            }
                        }
                        
                        if(response2.keySet().contains('ComplianceTrackingSensitiveProfileSharingandSyncing'))
                        {
                            list<Object> objs1 = (list<Object>)response2.get('ComplianceTrackingSensitiveProfileSharingandSyncing');
                            for(Object obj:objs1)
                            {
                                CTSP_SharingandSyncing__c  ctsp  = new CTSP_SharingandSyncing__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                ctsp.CTSP_SharingandSyncingProfileName__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingProfileName'));
                                ctsp.CTSP_SharingandSyncingProfileLink__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingProfileLink'));
                                ctsp.CTSP_SharingandSyncingFinancialInfo__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingFinancialInfo'));
                                ctsp.CTSP_SharingandSyncingInsurance__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingInsurance'));
                                ctsp.CTSP_SharingandSyncingLicenses__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingLicenses'));
                                ctsp.CTSP_SharingandSyncingCerts__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingCerts'));
                                ctsp.CTSP_SharingandSyncingPersonnel__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingPersonnel'));
                                ctsp.CTSP_SharingandSyncingClients__c = String.valueOf(response3.get('ComplianceTrackingSensitiveProfileSharingandSyncingClients'));
                                ctsp.Profile__c = profile.Id;
                                ctsp_SharingandSyncings.add(ctsp);
                            }
                            
                        }
                        
                        
                        if(response2.keySet().contains('ProfessionalandBusinessLicensesRequiredLicenseTable'))
                        {
                            list<Object> objs2 = (list<Object>)response2.get('ProfessionalandBusinessLicensesRequiredLicenseTable');
                            for(Object obj:objs2)
                            {
                                PBLRL_Table__c  pblrl = new PBLRL_Table__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                pblrl.PBLRL_TableLicenseState__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseState'));
                                pblrl.PBLRL_TableLicenseUpload__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseUpload'));
                                pblrl.PBLRL_Table_LicenseNumber__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseNumber'));
                                pblrl.PBLRL_TableLicenseVerificationLink__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseVerificationLink'));
                                pblrl.PBLRL_TableLicenseType__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseType'));
                                if(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseExpDate') != null && response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseExpDate')!='')
                                {
                                    pblrl.PBLRL_TableLicenseExpDate__c = Date.valueOf(String.valueOf( response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseExpDate') ) ); 
                                }
                                pblrl.PBLRL_TableLicenseStatus__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseStatus'));
                                pblrl.PBLRL_Table_LicenseHolderName__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseHolderName'));
                                pblrl.PBLRL_TableLicenseNotes__c = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableLicenseNotes'));
                                pblrl.Name = String.valueOf(response3.get('ProfessionalandBusinessLicensesRequiredLicenseTableTableRowUniqueIdentifier'));
                                pblrl.Profile__c = profile.Id;
                                pblrls.add(pblrl);
                            }
                        } 
                        
                        if(response2.keySet().contains('ProfessionalCertificationsCertsTable'))
                        {
                            list<Object> objs3 = (list<Object>)response2.get('ProfessionalCertificationsCertsTable');
                            for(Object obj:objs3)
                            {
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                PC_Certs_Table__c  certTables = new PC_Certs_Table__c();
                                certTables.Name = String.valueOf(response3.get('ProfessionalCertificationsCertsTableTableRowUniqueIdentifier'));
                                certTables.PCCT_CertIssuingEntity__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableCertIssuingEntity'));
                                certTables.PCCT_CertholderName__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableCertholderName'));
                                certTables.CertNumber__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableCertNumber'));
                                certTables.Upload_Certificate__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableUploadCertificate'));
                                certTables.Cert_Type__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableCertType'));
                                if(response3.get('ProfessionalCertificationsCertsTableCertExpirationDate') != null && response3.get('ProfessionalCertificationsCertsTableCertExpirationDate')!='')
                                {
                                    certTables.Cert_Expiration_Date__c = Date.valueOf( String.valueOf( response3.get('ProfessionalCertificationsCertsTableCertExpirationDate')  ) );
                                }
                                
                                certTables.Cert_Status__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableCertStatus'));
                                certTables.Cert_Notes__c = String.valueOf(response3.get('ProfessionalCertificationsCertsTableCertNotes'));
                                certTables.Profile__c  = profile.Id;
                                pccts.add(certTables);
                            }
                            
                        }
                        
                        
                        if(response2.keySet().contains('OwnerandPersonnelRequiredPersonnelTable'))
                        {
                            list<Object> objs4 = (list<Object>)response2.get('OwnerandPersonnelRequiredPersonnelTable');
                            for(Object obj:objs4)
                            {
                                OwnerandPersonnelRequiredPersonnelTable__c  oprpt = new OwnerandPersonnelRequiredPersonnelTable__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                oprpt.Name = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableTableRowUniqueIdentifier'));
                                oprpt.OPRPT_LegalLastName__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableLegalLastName'));
                                oprpt.OPRPT_LegalFirstName__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableLegalFirstName'));
                                email = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableEmailAddress'));
                                MyMatcher = MyPattern.matcher(email);
                                if(MyMatcher!=null &&  MyMatcher.matches())
                                {
                                    oprpt.OPRPT_EmailAddress__c = email;
                                }
                                else if(email.length() < 256)
                                {
                                    oprpt.OPRPT_EmailAddress_Incorrect__c = email;
                                }
                                oprpt.OPRPT_PhoneNumber__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTablePhoneNumber'));
                                oprpt.OPRPT_PrimaryRole__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTablePrimaryRole'));
                                oprpt.OPRPT_BGCResults__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableBGCResults'));
                                oprpt.OPRPT_BGCStatus__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableBGCStatus'));
                                oprpt.OPRPT_BGCOrderDate__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableBGCOrderDate'));
                                oprpt.OPRPT_BGCCompleteDate__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableBGCCompleteDate'));
                                oprpt.OPRPT_BGCExpDate__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableBGCExpDate'));
                                oprpt.OPRPT_BGCCompany__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableBGCCompany'));
                                oprpt.OPRPT_Package__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTablePackage'));
                                oprpt.OPRPT_VCCExpDate__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableVCCExpDate'));
                                oprpt.OPRPT_TableRowUniqueIdentifier__c = String.valueOf(response3.get('OwnerandPersonnelRequiredPersonnelTableTableRowUniqueIdentifier'));
                                oprpt.profile__c = profile.Id;
                                oprpts.add(oprpt);
                            }
                        }
                        
                     if(response2.keySet().contains('ServiceTerritoryRequiredServiceTerritory'))
                        {
                            list<Object> objs5 = (list<Object>)response2.get('ServiceTerritoryRequiredServiceTerritory');
                            for(Object obj:objs5)
                            {
                                STR_Service_Territory__c  strst = new STR_Service_Territory__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                strst.Name = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryTableRowUniqueIdentifier'));
                                strst.ServiceTerritoryPostal__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryPostal'));
                                //strst.ServiceTerritoryZip__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryZip'));
                                String ServiceTerritoryZip = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryZip'));
                              /*  if(ServiceTerritoryZip.length() > 130000)
                                {
                                    strst.ServiceTerritoryZip__c = '';
                                    list<String> parts = ServiceTerritoryZip.split(';');
                                    String part1 = ''; String part2 = '';
                                    for(Integer i = 0;i<20000;i++)
                                    {
                                        part1 = part1 +parts[i]+';';
                                    }
                                    for(Integer i = 20000;i<parts.size();i++)
                                    {
                                        part2 = part2 +parts[i]+';';
                                    }
                                    strst.ServiceTerritoryZip__c = part1;
                                    strst.ServiceTerritoryZip2__c =part2;
                                }
                                else
                                {
                                    strst.ServiceTerritoryZip__c = ServiceTerritoryZip;
                                     strst.ServiceTerritoryZip2__c = null;
                                }*/
                                
                                if(ServiceTerritoryZip.length() > 130000)
                                {
                                    String part1 = ServiceTerritoryZip.substring(0, 120000);
                                    String part2 = ServiceTerritoryZip.substring(120000, ServiceTerritoryZip.length() );
                                    strst.ServiceTerritoryZip__c = part1;
                                    strst.ServiceTerritoryZip2__c = part2;
                                }
                                else
                                {
                                    strst.ServiceTerritoryZip__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryZip'));
                                     strst.ServiceTerritoryZip2__c = null;
                                }
                                strst.ServiceTerritoryCounty__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryCounty'));
                                strst.Territory_County_By_Zip__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryCountyByZip'));
                                strst.Territory_City__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryCity'));
                                strst.Territory_City_By_Zip__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryCityByZip'));
                                strst.Territory_State_By_County__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryStateByCounty'));
                                //strst.Territory_State_By_Zip__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryStateByZip'));
                                String Territory_State_By_Zip = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryStateByZip'));
                                if(Territory_State_By_Zip.length() > 130000)
                                {
                                    strst.Territory_State_By_Zip__c = '';
                                    list<String> parts = Territory_State_By_Zip.split(';');
                                    String part1 = ''; String part2 = '';
                                    for(Integer i = 0;i<20000;i++)
                                    {
                                        part1 = part1 +parts[i]+';';
                                    }
                                    for(Integer i = 20000;i<parts.size();i++)
                                    {
                                        part2 = part2 +parts[i]+';';
                                    }
                                    strst.Territory_State_By_Zip__c = part1;
                                    strst.Territory_State_By_Zip2__c =part2;
                                }
                                else
                                {
                                    strst.Territory_State_By_Zip__c = String.valueOf(response3.get('ServiceTerritoryRequiredServiceTerritoryStateByZip'));
                                    strst.Territory_State_By_Zip2__c =null;
                                }
                                strst.profile__c = profile.Id;
                                System.debug('strst'+strst);
                                strsts.add(strst); 
                                String allZip = '';
                                
                                ServiceTerritoryZip = ServiceTerritoryZip.replaceAll(';', ',');
                                ServiceTerritoryZip = ServiceTerritoryZip.replaceAll(' ', '');
                                ServiceTerritoryZip = ServiceTerritoryZip.removeEnd(',');
                                ServiceTerritoryZip = ServiceTerritoryZip.removeStart(',');
                                if( ServiceTerritoryZip.length()  > 120000 ) {
                                    list<String> zipList = ServiceTerritoryZip.split(',');
                                    String part1 = ''; String part2 = '';
                                    for(Integer i = 0;i<20000;i++)
                                    {
                                        part1 = part1 +zipList[i]+',';
                                    }
                                    for(Integer i = 20000;i<zipList.size();i++)
                                    {
                                        part2 = part2 + zipList[i] +',';
                                    }
                                    serviceProvider.Unverified_Zip_Codes_1__c  = part1; 
                                    serviceProvider.Unverified_Zip_Codes_2__c  = part2;
                                    serviceProvider.Service_Territory_Zip__c  = part1; 
                                    serviceProvider.Service_Territory_Zip2__c  = part2;
                                }
                                else
                                {
                                    serviceProvider.Unverified_Zip_Codes_1__c  = ServiceTerritoryZip; 
                                    serviceProvider.Unverified_Zip_Codes_2__c  = null;
                                    serviceProvider.Service_Territory_Zip__c  = ServiceTerritoryZip; 
                                    serviceProvider.Service_Territory_Zip2__c  = null;
                                }
                                
                                
                                serviceProvider.ServiceTerritoryCounty__c =  strst.ServiceTerritoryCounty__c;
                                serviceProvider.ServiceTerritoryPostal__c =  strst.ServiceTerritoryPostal__c;
                            }
                        }

                        
                        if(response2.keySet().contains('ReferencesRequiredReferencesTable'))
                        {
                            list<Object> objs6 = (list<Object>)response2.get('ReferencesRequiredReferencesTable');
                            for(Object obj:objs6)
                            {
                                References_Required_References_Table__c  rrrt = new References_Required_References_Table__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                rrrt.Name = String.valueOf(response3.get('ReferencesRequiredReferencesTableTableRowUniqueIdentifier'));
                                rrrt.Reference_Type__c = String.valueOf(response3.get('ReferencesRequiredReferencesTableReferenceType'));
                                rrrt.Company_Name__c = String.valueOf(response3.get('ReferencesRequiredReferencesTableCompanyName'));
                                rrrt.Contact_Name__c = String.valueOf(response3.get('ReferencesRequiredReferencesTableContactName'));
                                rrrt.Contact_Phone__c = String.valueOf(response3.get('ReferencesRequiredReferencesTableContactPhone'));
                                email = String.valueOf(response3.get('ReferencesRequiredReferencesTableContactEmail'));
                                MyMatcher = MyPattern.matcher(email);
                                if(MyMatcher!=null && MyMatcher.matches())
                                {
                                    rrrt.Contact_Email__c = email;
                                }                                
                                else if(email.length() < 256)
                                {
                                    rrrt.Contact_Email_Incorrcet__c = email;
                                }
                                
                                rrrt.Notes__c = String.valueOf(response3.get('ReferencesRequiredReferencesTableNotes'));
                                rrrt.profile__c = profile.Id;
                                rrrts.add(rrrt);
                            }
                        }
                        
                        
                        if(response2.keySet().contains('RatingsandReviewsSensitiveRatingandReviewTable'))
                        {
                            
                            list<Object> objs7 = (list<Object>)response2.get('RatingsandReviewsSensitiveRatingandReviewTable');
                            for(Object obj:objs7)
                            {
                                Rating_Review_Table__c  rrt = new Rating_Review_Table__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                rrt.Name = String.valueOf(response3.get('RatingsandReviewsSensitiveRatingandReviewTableTableRowUniqueIdentifier'));
                                rrt.ReviewSite__c = String.valueOf(response3.get('RatingsandReviewsSensitiveRatingandReviewTableReviewSite'));
                                rrt.AvgRating__c = String.valueOf(response3.get('RatingsandReviewsSensitiveRatingandReviewTableAvgRating'));
                                rrt.ReviewSiteLink__c = String.valueOf(response3.get('RatingsandReviewsSensitiveRatingandReviewTableReviewSiteLink'));
                                rrt.Notes__c = String.valueOf(response3.get('RatingsandReviewsSensitiveRatingandReviewTableNotes'));
                                rrt.profile__c = profile.id;
                                rrts.add(rrt);
                            }
                        }
                        
                        if(response2.keySet().contains('ClientSectionPreferredRepairInsuranceCertificates'))
                        {
                            list<Object> objs8 = (list<Object>)response2.get('ClientSectionPreferredRepairInsuranceCertificates');
                            for(Object obj:objs8)
                            {
                                CSPR_InsuranceCertificates__c  cspric = new CSPR_InsuranceCertificates__c();
                                Map<String,Object> response3 = (Map<String,Object>) obj;
                                cspric.Name = String.valueOf(response3.get('ClientSectionPreferredRepairInsuranceCertificatesTableRowUniqueIdentifier'));
                                cspric.Certificate_Upload__c = String.valueOf(response3.get('ClientSectionPreferredRepairInsuranceCertificatesTableRowUniqueIdentifier'));
                                cspric.CoverageTypes__c = String.valueOf(response3.get('ClientSectionPreferredRepairInsuranceCertificatesTableRowUniqueIdentifier'));
                                cspric.profile__c = profile.Id;
                                csprics.add(cspric);
                            }
                        }
                        profile.Updated_at__c = DateTime.now();
                        
                        if(serviceProvider.Id != null)
                        {
                            update serviceProvider;
                        }
                        
                        
                        
                        
                    }
                }
                
            }
            
            
            
        }
        
        
        update profiles;
        
        list<CTSP_SharingandSyncing__c>  old_ctsp_SharingandSyncings = [SELECT id FROM CTSP_SharingandSyncing__c WHERE profile__c in :profiles];       
        list<CTS_ComplianceActivityLog__c>  old_cts_activityLogs = [SELECT id FROM CTS_ComplianceActivityLog__c WHERE profile__c in :profiles];
        list<PC_Certs_Table__c>  old_pccts = [SELECT id FROM PC_Certs_Table__c WHERE profile__c in :profiles];
        list<PBLRL_Table__c>  old_pblrls = [SELECT id FROM PBLRL_Table__c WHERE profile__c in :profiles];
        list<STR_Service_Territory__c>  old_strsts = [SELECT id FROM STR_Service_Territory__c WHERE profile__c in :profiles];
        list<OwnerandPersonnelRequiredPersonnelTable__c>  old_oprpts = [SELECT id FROM OwnerandPersonnelRequiredPersonnelTable__c WHERE profile__c in :profiles];
        list<Rating_Review_Table__c>  old_rrts = [SELECT id FROM Rating_Review_Table__c WHERE profile__c in :profiles];
        list<References_Required_References_Table__c>  old_rrrts = [SELECT id FROM References_Required_References_Table__c WHERE profile__c in :profiles];
        list<CSPR_InsuranceCertificates__c>  old_csprics = [SELECT id FROM CSPR_InsuranceCertificates__c WHERE profile__c in :profiles];
        
        if(old_ctsp_SharingandSyncings.size()>0) { delete old_ctsp_SharingandSyncings;
                                                 }
        if(old_cts_activityLogs.size()>0) { delete old_cts_activityLogs;
                                          }
        if(old_pccts.size()>0) { delete old_pccts;
                               }
        if(old_pblrls.size()>0) { delete old_pblrls;
                                }
        if(old_strsts.size()>0) { delete old_strsts;
                                }
        if(old_oprpts.size()>0) { delete old_oprpts;
                                }
        if(old_rrts.size()>0) { delete old_rrts;
                              }
        if(old_rrrts.size()>0) { delete old_rrrts;
                               }
        if(old_csprics.size()>0) { delete old_csprics;
                                 }
        
        if(cts_activityLogs.size()>0) { insert cts_activityLogs;
                                      }
        if(ctsp_SharingandSyncings.size()>0) {  insert ctsp_SharingandSyncings;
                                             }
        if(pccts.size()>0) { insert pccts;
                           }
        if(pblrls.size()>0){insert pblrls;
                           }
        if(strsts.size()>0){ insert strsts;
                           }
        if(oprpts.size()>0)  {  insert oprpts;
                             }
        if(rrts.size()>0) {  insert rrts;
                          }
        if(rrrts.size()>0) { insert rrrts;
                           }
        if(csprics.size()>0)  { insert csprics;
                              }
        
    }
    
    global  void finish(Database.BatchableContext BC)
    {
       /* list<String> listOfIds = new list<String>();
        list<String> listOfIds1 = new list<String>();
        for(String str:profilesIds )
        {
            if(listOfIds.size()<250)
            {
                listOfIds.add(str); 
            }
            else
            {
                listOfIds1.add(str); 
            }
            
        } */
        Database.executeBatch(new UpdateZipCodeJunctionBatch(profilesIds), 1);
        //Database.executeBatch(new UpdateZipCodeJunctionBatch(listOfIds1), 1);
    }
    
    
}