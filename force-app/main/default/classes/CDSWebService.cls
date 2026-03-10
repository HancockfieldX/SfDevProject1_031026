public class CDSWebService {

    //The service address is the endpoint for the service connections
    static string serviceAddress = Label.CDSServiceAddress;
    //The Authentication Address is where the username and password are send for verification
    static string AuthenticationAddress = Label.CDSAuthenticationAddress;
    //The Authentication server needs to know which application the username/pasword combination is needed for
    static string ApplicationName = 'ClaimsDistributionSystem';
    //The Managed Repair Network record type id for case object
    static Id mrnRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Repair Network').getRecordTypeId();
    //The Engineering record type id for case object
    static Id engineeringRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Engineering').getRecordTypeId();

    @future(callout=true)
    public static void runCDSAPI(){
        ServiceUser user = LogUserIn();
        List<CDSVClaimDataEntity> claimDataList = getClaimData(user);
        //Update or create claims in Salesforce from CDS
        //Method is also responsible for accepting claims in CDS system
        upsertClaims(user, claimDataList);
    }

    
    @future(callout=true)
    public static void uploadAcknowledgmentDocumentCallout(
        String jsonMap, 
        String jsonnotesMap,
        String claim,
        String vendorId,
        String underWritingCompany,
        String caseId,
        String ClaimJobtype
    ){
        //Login in user
        ServiceUser user = LogUserIn();
        Map<String,String> mapOfDocs = (Map<String,String>)JSON.deserialize(jsonMap, Map<String,String>.class);
        Map<String,String> mapOfNotes = (Map<String,String>)JSON.deserialize(jsonnotesMap, Map<String,String>.class); 
        list<ContentVersion> notes = new list<ContentVersion>();
        for(String key:mapOfDocs.keySet()){
            String filedata = mapOfDocs.get(key);
            String note = mapOfNotes.get(key);
            if(filedata!=null){
                ContentVersion contNote =  new ContentVersion(); 
                if(ClaimJobtype != null && ClaimJobtype.equalsIgnoreCase('Managed Repair')) {
                     contNote =  UploadAcknowledgmentNote(user, filedata, key, claim,vendorId,underWritingCompany,note,caseId);
                }
                else {
                     contNote =  UploadAcknowledgmentDocument(user, filedata, key, claim,vendorId,underWritingCompany,note,caseId);
                }
               
                if( contNote != null )
                {
                   notes.add(contNote); 
                }
            }
        }
        if(notes.size()>0)
        {
            insert notes;
        }     
    }
   
    @future(callout=true)
    public static void uploadNoteToCDSCallout(
        String filedata,
        String filename,
        String claim,
        String vendorId,
        String underWritingCompany
    ){
        //Login as authenticated user
        ServiceUser user = LogUserIn();
        uploadNoteToCDS(user, filedata, filename, claim, vendorId, underWritingCompany);
    }
    

    // <summary>
    // This connects to the AuthenticationAddress defined above and submits the username and password listed.
    // </summary>
    // <returns>Upon successful authentication, a ServiceUser object is returned with the security code needed for communication with the webservice</returns>
    public static ServiceUser LogUserIn(){
        String username = 'mbayaa';
        String password = '123456';

        //Build the header, so that way the important information is sent over to the server
        String endPoint = AuthenticationAddress;
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + username +':' + password));
        //set up the HTTP Client to connect to the authentication server
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        //set up the ServiceUser object to be returned upon successful login
        ServiceUser user = new ServiceUser();
        try{
            //Make the login attempt
            httpRes = http.send(httpReq);
            //If the login attempt was successful
            if(httpRes.getStatusCode() == 200){
                //fill the ServiceUser object with the information returned from the server
                user = (ServiceUser) System.JSON.deserialize(httpRes.getBody(), ServiceUser.class);
                // Encrypt the session token
                user.SessionToken = EncodingUtil.base64Encode(Blob.valueOf(user.SessionToken));
            }
        //return error message on unsuccessful attempt to communicate with the CDS authentication server                
        }catch(System.Exception e){
            System.debug(httpRes.getBody());
            String errorMessage = 'Unexpected Error while communicating with CDS API. '
                +'Status '+httpRes.getStatus()+' and Status Code '+httpRes.getStatuscode();
            System.debug(errorMessage);
       }
       //return service user object
       return user;  
    }

    // <summary>
    // Connects to the CDS webservice to download and accept a batch of assigned claims.
    // </summary>
    // <param name="user">A ServiceUser object with a valid LoginName and SessionToken</param>
    public static List<CDSVClaimDataEntity> getClaimData(ServiceUser user){
        if (user == null || user.SessionToken == '')
        {
            System.debug('Error Message: User not authenticatied');
            return null;
        }
        String endPoint = serviceAddress + 'api/AcceptVClaimAssignment'; 
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        //Build the header for the connection to the webservice
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        
        List<CDSVClaimDataEntity> vClaimDataList = new List<CDSVClaimDataEntity>();
        try{
            //Make the login attempt
            //attempt to connect to the webservice, to get a listing of assigned claims
            httpRes = http.send(httpReq);
            //If it's successful, continue processing
            if(httpRes.getStatusCode() == 200){
                vClaimDataList = CDSVClaimDataEntity.parse(httpRes.getBody());
            }
        }catch(System.Exception e){
            String errorMessage = 'Unexpected Error while communicating with CDS API. '
                +'Status '+httpRes.getStatus()+' and Status Code '+httpRes.getStatuscode();
            System.debug(errorMessage);
       }
       return vClaimDataList;  
    }

    public static void upsertClaims(
        ServiceUser user, 
        List<CDSVClaimDataEntity> vClaimDataList
    ){
        //Map of all the waiting to be assigned claims in CDS system
        Map<String, CDSVClaimDataEntity> claimDataMap = new Map<String, CDSVClaimDataEntity>();
        if(vClaimDataList.size() > 0){
            //Get the SFIC account object Id for mapping
            Id accountId = getSFICAccount();
            for(CDSVClaimDataEntity claim : vClaimDataList){
                //Add claims retrieved into a String, Claim Object map where the String is the MFN (unqiue case) number
                claimDataMap.put(String.valueOf(claim.Claim_Data.Claim_ID + '-' + claim.AssignmentID), claim);          
            }
            Map<CDSVClaimDataEntity, Case> casesToUpdateMap = new Map<CDSVClaimDataEntity, Case>();
            Case[] caseList = [
                SELECT
                    Id,
                    MFN__c,
                    Claim__c,
                    Claim_Job_type__c,
                    PRN_Claim_Status__c,
                    AccountId,
                	Case_Origins__c,
                    Underwriting_Company__c,
                    Type_Of_Loss__c,
                    Adjuster_name__c,
                    Adjuster_Email__c,
                    CAT_Code__c,
                    Loss_Severity__c,
                    Description_of_Loss_Area_s_Impacted__c,
                    Policyholder_Owner_Name__c,
                    Secondary_Policyholder_Owner_Name__c,
                    Policyholder_Point_of_Contact_Email__c,
                    Policyholder_Phone__c,
                    Policyholder_Mobile_Phone__c,
                    Street_Address__c,
                    State__c,
                    City__c,
                    Zip_code__c,
                    Assignment_Entered_Queue__c,
                    Reserve_Amount__c,
                    Policy_Type__c,
                    Policy_Number__c,
                    Date_of_Loss__c,
                    Date_of_Report__c
                FROM Case 
                WHERE 
                    PRN_Claim_Status__c != 'Closed' 
                AND 
                    MFN__c IN :claimDataMap.keyset()];
            if(caseList.size() > 0){
                for(Case c : caseList){
                    if(c.MFN__c != null){
                        if(claimDataMap.containsKey(c.MFN__c)){
                            casesToUpdateMap.put(claimDataMap.get(c.MFN__c), c);
                            claimDataMap.remove(c.MFN__c);
                        }
                    }
                }
            }
            //Check if the "new" cases already exists in Salesforce since PRN keyed in the data in Salesforce then sent to CDS
            if(claimDataMap.size() > 0){
                Map<String, CDSVClaimDataEntity> claimNumbersFromCDSClaims = new Map<String, CDSVClaimDataEntity>();
                for(CDSVClaimDataEntity claim : claimDataMap.values()){
                    //Add the claim number from the claim data entity to a list to be queried by Salesforce
                    claimNumbersFromCDSClaims.put(claim.Claim_Data.ClaimNum, claim);
                }
                Case[] casesAlreadyInSalesforce = [
                    SELECT 
                        Id,
                        Claim__c,
                        MFN__c,
                        PRN_Claim_Status__c,
                        Claim_Job_type__c
                    FROM 
                        Case 
                    WHERE
                        MFN__c = ''
                    AND
                        PRN_Claim_Status__c != 'Closed' 
                    AND 
                        Claim__c IN :claimNumbersFromCDSClaims.keySet()];
                //For the cases already in Salesforce without an MFN__c, move them from the casesToInsert list to
                //the casesToUpdateList by removing them from the ClaimDataMap and adding them to the CasesToUpdateMap
                Map<String, Case> casesToRemoveFromInsertMap = new Map<String, Case>();
                if(casesAlreadyInSalesforce.size() > 0){
                    for(Case c : casesAlreadyInSalesforce){
                        if(claimNumbersFromCDSClaims.get(c.Claim__c) != null){
                            CDSVClaimDataEntity claim = claimNumbersFromCDSClaims.get(c.Claim__c);
                            //Check that the claim job type matches
                            String mappedClaimJobType = getClaimjobType(claim.Specialty);
                            if(mappedClaimJobType == c.Claim_Job_type__c){
                                //Add case to update missing MFN number and update fields
                                casesToUpdateMap.put(claim, c);
                                //Remove from the cases to insert map
                                for(String uniqueIdentifier : claimDataMap.keySet()){
                                    if(claimDataMap.get(uniqueIdentifier) == claim){
                                        claimDataMap.remove(uniqueIdentifier);
                                    }
                                }
                            }
                        }
                    }
                }
            }
            List<Case> casesToInsert = new List<Case>();
            if(claimDataMap.size() > 0){
                for(CDSVClaimDataEntity claim : claimDataMap.values()){
                    Case c = new Case();
                    c = mapClaimToCase(claim, c, accountId);
                    casesToInsert.add(c);
                }
            }
            List<Case> casesToUpdate = new List<Case>();
            if(casesToUpdateMap.size() > 0){
                for(CDSVClaimDataEntity claim : casesToUpdateMap.keySet()){
                    Case c = casesToUpdateMap.get(claim);
                    c = mapClaimToCase(claim, c, accountId);
                    casesToUpdate.add(c);
                }
            }
            List<Case> casesToUpsert = new List<Case>();
            casesToUpsert.addAll(casesToInsert);
            casesToUpsert.addAll(casesToUpdate);
            acceptClaim(user, casesToUpsert);
            upsert casesToUpsert;
        }
    }
    
    public static Case mapClaimToCase(CDSVClaimDataEntity claimAssignment, Case c, Id accountId){
        CDSVClaimDataEntity.Claim_Data claim = claimAssignment.Claim_Data;
        //Assign appropriate record type (Engineering/MRN) based on claim speciality mapping
        if(checkIfEngineering(claimAssignment.Specialty) == true){
            c.RecordTypeId = engineeringRecordTypeId;
            c.Claim_Number__c = claim.ClaimNum;
        }else{
            //Default to MRN record case type if the speciality is not engineering
            c.RecordTypeId = mrnRecordTypeId;
            c.Claim__c = claim.ClaimNum;
        }
        //Managed Repair Network case details
        c.Claim__c = claim.ClaimNum;
        c.Case_Origins__c = 'CDS API';
        c.MFN__c = String.valueOf(claim.Claim_ID) + '-' + claimAssignment.AssignmentID;
        c.Claim_Job_type__c = getClaimjobType(claimAssignment.Specialty);
        c.Claim_Subcategory_Job_Type__c = getSubCategoryClaimJobType(claimAssignment.Specialty);
        c.AccountId = accountId;
        c.Type_of_Loss__c = claim.Loss_Type;

        //Summary Details
        c.Underwriting_Company__c = getUnderwritingCompanyName(claim.Company);
        //CDS requested that they don't get adjuster notification by email so changed to PRN address
        c.Adjuster_Email__c = 'automation@hancockclaims.com';
        c.CAT_Code__c = claim.Catcode;
        c.Loss_Severity__c = claim.Loss_Severity;
        c.Description_of_Loss_Area_s_Impacted__c = claim.Description;

        //Policy
        c.Policy_Number__c = claim.Policy_Number;
        c.Policy_Type__c = claim.Policy_Symbol;

        //Financial
        c.Reserve_Amount__c = claim.ReserveAmount;

        //Dates
        c.Date_of_Loss__c = convertStringToDate(claim.Loss_Date);
        c.Date_of_Report__c = convertStringToDate(claim.Report_Date);
        //Bug fix - Clients did not want this field to be populated from CDS
        //c.Assignment_Entered_Queue__c = convertStringToDate(claim.Report_Date); 

        //Contacts
        List<CDSVClaimDataEntity.Claim_Contacts> claimContactsList = claim.Claim_Contacts;
        CDSVClaimDataEntity.Claim_Contacts altContact = new CDSVClaimDataEntity.Claim_Contacts();
        CDSVClaimDataEntity.Claim_Contacts insured = new CDSVClaimDataEntity.Claim_Contacts();
        for(CDSVClaimDataEntity.Claim_Contacts claim_contact : claimContactsList){
            if(claim_contact != null){
                if(claim_contact.Contact_Type == 'Insured'){
                    insured = claim_contact;
                }else if(claim_contact.Contact_Type == 'AltContact'){
                    altContact = claim_contact;
                }
            }
        }
        //Policyholder Information
        c.Policyholder_Owner_Name__c = insured.First_Name + ' ' + insured.Last_Name;
        if(altContact != null){c.Secondary_Policyholder_Owner_Name__c = altContact.First_Name + ' ' + altContact.Last_Name;}
        c.Policyholder_Point_of_Contact_Email__c = insured.Email;
        c.Policyholder_Phone__c = insured.Home_Phone;
        c.Policyholder_Mobile_Phone__c = insured.Cell_Phone;
        c.Street_Address__c = claim.Property_Address;
        c.State__c = claim.Property_State;
        c.City__c = claim.Property_City;
        c.Zip_code__c = claim.Property_ZIP;
		
        if( claimAssignment.Comment != null  ) {
            String comment = claimAssignment.Comment;
            if(comment.length() >255) {
                comment = comment.substring(0, 254);
            }
            c.CDS_Comments__c = comment;
        }
        
        return c;
    }
    
    public static void acceptClaim(ServiceUser user, List<Case> caseList){
        List<CDSAcceptClaimEntity> casesToPush = new List<CDSAcceptClaimEntity>();
        for(Case c : caseList){
            CDSAcceptClaimEntity acceptClaim = new CDSAcceptClaimEntity();
            CDSAcceptClaimEntity.Claim_Data claimData = new CDSAcceptClaimEntity.Claim_Data();
            acceptClaim.AssignmentID = Integer.valueOf(c.MFN__c.substringAfter('-'));
            claimData.Company = getAcroynmFromUnderwritingCompany(c.Underwriting_Company__c);
            claimData.ClaimNum = c.Claim__c;
            acceptClaim.Claim_Data = claimData;
            casesToPush.add(acceptClaim);
        }
        string acceptClaimJson = System.JSON.serialize(casesToPush);
        System.debug(acceptClaimJson);

        String endPoint = serviceAddress + 'api/AcceptVClaimAssignment'; 
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        //Build the header for the connection to the webservice
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http = new Http();
        httpReq.setMethod('PUT');
        httpReq.setEndPoint(endPoint);
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setBody(acceptClaimJson);
        try{

            httpRes = http.send(httpReq);
            //If it's successful, continue processing
            if(httpRes.getStatusCode() == 200){
                System.debug('working');
            }
        }catch(System.Exception e){
            String errorMessage = 'Unexpected Error while communicating with CDS API. '
                +'Status '+httpRes.getStatus()+' and Status Code '+httpRes.getStatuscode();
            System.debug(errorMessage);
       }
    }

    private static Id getSFICAccount(){
        Account[] accountList = [SELECT Id, name FROM Account WHERE name = 'Southern Fidelity Insurance'];
        if(accountList.size() > 0){return accountList[0].Id;}
        return null;
    } 

    private static String getUnderwritingCompanyName(String companyName){
        String fullCompanyName = '';
        if(companyName != null && companyName != ''){
            if(companyName == 'SFPC'){
                fullCompanyName = 'Southern Fidelity Property & Casualty';
            }else if(companyName == 'SFIC'){
                fullCompanyName = 'Southern Fidelity Insurance Company';
            }else if(companyName == 'CPIC'){
                fullCompanyName = 'Capitol Preferred Insurance Company';
            }
        }
        return fullCompanyName;
    }

    private static String getAcroynmFromUnderwritingCompany(String companyName){
        String acroynm = '';
        if(companyName != null && companyName != ''){
            if(companyName == 'Southern Fidelity Property & Casualty'){
                acroynm = 'SFPC';
            }else if(companyName == 'Southern Fidelity Insurance Company'){
                acroynm = 'SFIC';
            }else if(companyName == 'Capitol Preferred Insurance Company'){
                acroynm = 'CPIC';
            }
        }
        return acroynm;
    }

    public static String getSubCategoryClaimJobType(String Specialty)
    {
        Map<String,String> mapOfJobType = new Map<String,String>{
                'Plumbing'=> 'Plumbing', 
                'Mold Testing'=> 'Industrial Hygienist', 
                'Air Quality Testing'=> 'Industrial Hygienist', 
                'Roofing'=> 'Roofing', 
                'Restoration - Fire'=> 'Restoration - Fire', 
                'Restoration - Water'=> 'Water Restoration', 
                'Drywall'=> 'Drywall', 
                'Sinkhole Stabilization'=> 'Sinkhole Repair', 
                'Furniture'=> 'Cleaning', 
                'Pools'=> 'Pool Repair', 
                'Roofing - Tile'=> 'Roofing - Tile', 
                'Electrical'=> 'Electrician', 
                'Handyman'=> 'Handyman', 
                'Industrial Hygienist'=> 'Industrial Hygienist', 
                'Gutters'=> 'Gutters', 
                'Appliance Repair'=> 'Appliance Repair', 
                'Engineer - Structural'=> 'Structural', 
                'Bio-Hazard'=> 'Bio-Hazard Clean-up', 
                'Cabinetry'=> 'Cabinetry', 
                'Fire - Cause and Origin'=> 'Origin and Cause', 
                'Roof Engineer'=> 'Structrual Roofing', 
                'Flooring'=> 'Flooring', 
                'Engineer - Sinkhole'=> 'Sinkhole', 
                'Explosion Engineer'=> 'Explosion', 
                'Sewage'=> 'Sewage Backup', 
                'Contents Cleaning'=> 'Cleaning', 
                'Electrical Engineer'=> 'Electrical', 
                'Wind/Hail Damage Inspection & Repair'=> 'Roofing', 
                'Sewer/Cast Iron Repair'=> 'Plumbing - Cast Iron', 
                'Visual/Camera Inspections'=> 'Plumbing(inspection)', 
                'Art/Document Restoration'=> 'Art/Document Restoration', 
                'Cause of Loss Inspections'=> 'Origin and Cause', 
                'Interior/Exterior Repairs'=> 'Repairs',
                'Repair Program' => 'Invoke'
            };
            if( Specialty!= null && mapOfJobType.keySet().contains(Specialty) ){
                String claimjobType = mapOfJobType.get(Specialty);
                return claimjobType;
            } else{
                return null;
            }
    }
    
    public static String getClaimjobType(String Specialty)
    {
        Map<String,String> mapOfJobType = new Map<String,String>{ 
            'Plumbing'=>'Single Trade',  
            'Mold Remediation'=>'Mold Remediation',
            'Mold Testing'=>'Mold Remediation',  
            'Air Quality Testing'=>'Mold Remediation',
            'Electronics'=>'Electronics',  
            'Tree Services'=>'Tree Removal', 
            'Roofing'=>'Managed Repair', 
            'Contents'=>'Packout/Cleaning',
            'General Contractor'=>'General Contractor',
            'Water Mitigation'=>'EMS Water',
            'EMS - Water'=> 'EMS Water',
            'Restoration'=>'Managed Repair', 
            'Restoration - Fire'=>'Managed Repair',
            'Restoration - Water'=>'Managed Repair',  
            'Drywall'=>'Single Trade',
            'Sinkhole Stabilization'=>'Managed Repair', 
            'Furniture'=>'Contents',
            'Air Conditioning/Heat'=>'HVAC', 
            'Pools'=>'Single Trade',  
            'Roofing - Tile'=>'Managed Repair',
            'Electrical'=>'Single Trade',
            'Handyman'=>'Single Trade',
            'Industrial Hygienist'=>'Mold Remediation', 
            'Gutters'=>'Single Trade', 
            'Appliance Repair'=>'Electronics', 
            'Engineer'=>'Engineering',
            'Engineer - Structural'=>'Engineering', 
            'Bio-Hazard'=>'EMS Structural', 
            'Cabinetry'=>'Single Trade',
            'Fire - Cause and Origin'=>'Engineering',
            'Mold Engineer'=>'Engineering',
            'Water Engineer'=>'Engineering', 
            'Roof Engineer'=>'Engineering',  
            'Tarping'=>'EMS Board/Tarp',
            'Water'=>'EMS Water',
            'Flooring'=>'Single Trade',
            'Engineer - Sinkhole'=> 'Engineering',
            'Explosion Engineer'=>'Engineering',  
            'Sewage'=>'EMS Water',
            'Contents Cleaning'=>'Packout/Cleaning',
            'Electrical Engineer'=>'Engineering', 
            'Peer Review'=>'Water EMS estimate review',
            'Housing'=>'ALE',
            'Wind/Hail Damage Inspection & Repair'=>'Managed Repair', 
            'Smoke/Soot/Odor Removal'=>'EMS Fire',
            'Sewer/Cast Iron Repair'=>'Single Trade', 
            'Leak Detection'=>'Leak detection', 
            'Visual/Camera Inspections'=>'Single Trade', 
            'Art/Document Restoration'=>'Contents',
            'Computer/Equipment Restoration'=>'Electronics',
            'Textiles'=>'Textiles', 
            'Tree Removal'=>'Tree Removal',
            'Ladder Assist'=>'Ladder Assist', 
            'Cause of Loss Inspections'=>'Engineering', 
            'Interior/Exterior Repairs'=>'General Contractor',
            'Repair Program' => 'Managed Repair'
            };
            if(Specialty!= null && mapOfJobType.keySet().contains(Specialty)){
                String claimjobType = mapOfJobType.get(Specialty);
                return claimjobType;
            } else{
                return null;
            }  
    }

    private static Boolean checkIfEngineering(String speciality){
        if(speciality != null){
            if(
                speciality == 'Engineer' ||
                speciality == 'Engineer - Structural' ||
                speciality == 'Fire - Cause and Origin' ||
                speciality == 'Mold Engineer' ||
                speciality == 'Water Engineer' ||
                speciality == 'Roof Engineer' ||
                speciality == 'Engineer - Sinkhole' ||
                speciality == 'Explosion Engineer' ||
                speciality == 'Electrical Engineer' ||
                speciality == 'Cause of Loss Inspections' ||
                speciality == 'Leak Detection'
            ){
                return true;
            }
        }
        return false;
    }
    
      private static ContentVersion UploadAcknowledgmentNote(
        ServiceUser user,
         String filedata,
        String filename,
        String claim,
        String vendorId,
        String underWritingCompany,
        String note,
        String caseId
    )
    {
        
        filedata = EncodingUtil.base64Decode(filedata).toString();
        
        String company = getAcroynmFromUnderwritingCompany(underWritingCompany);
        
        String endPoint = serviceAddress + 'api/ClaimVendorRPNote'; 
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        if(vendorId == null)
        {
            vendorId = '';
        }
        
        Map<String,String> mapOfNote = new Map<String,String>();
        mapOfNote.put('ClaimNumber',claim);
        mapOfNote.put('AssignmentID',vendorId);
        mapOfNote.put('NoteBody',filedata);
        mapOfNote.put('NoteBy',UserInfo.getName());
        
        String reqBody = JSON.serialize(mapOfNote);
        System.debug('reqBody=>'+reqBody);
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endpoint);
        
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setbody(reqBody);   
        httpReq.setTimeout(120000);
        System.debug('http1'+http1);
        if(!Test.isRunningTest())
        {
            httpRes = http1.send(httpReq);
        }
        User usr = [SELECT id,Name,IsPortalEnabled FROM User WHERE id=:UserInfo.getUserId()];
         System.debug('httpRes'+httpRes);
        //If it's successful, continue processing
        if(httpRes.getStatusCode() == 200){
            System.debug('httpRes'+httpRes);
            if( caseId != null )
            {
                ContentVersion objCntNote = new ContentVersion();
                objCntNote.Title = 'CDS API';
                objCntNote.PathOnClient = objCntNote.Title + '.snote';
                objCntNote.VersionData = Blob.valueOf(note);
                objCntNote.FirstPublishLocationId = caseId;  // ParentId
                if( usr.IsPortalEnabled ) {
                    
                    list<NetworkMember> memberships = [SELECT NetworkID, MemberID FROM NetworkMember
                                                       WHERE memberID = :UserInfo.getUserId()];
                    if( memberships.size()>0 ) {
                        objCntNote.NetworkID =  memberships[0].NetworkID;
                    }
                }
                return objCntNote;        
            }
            
        } 
        return null; 
    } 
    
    
    
    
     private static ContentVersion UploadAcknowledgmentDocument(
        ServiceUser user, 
        String filedata, 
        String filename,
        String claim,
        String vendorId,
        String underWritingCompany,
        String note,
        String caseId
    )
    {
        String company = getAcroynmFromUnderwritingCompany(underWritingCompany);
        String filelength =  String.valueof( filedata.length());
        String endPoint = serviceAddress + 'api/DocReceiver'; 
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        if(vendorId == null)
        {
             vendorId = '';
        }
        // Build the multipart/form data using the vNHttpFormBuilder class
        string contentType = vNHttpFormBuilder.GetContentType();
        string form64 = '';
        form64 += vNHttpFormBuilder.WriteBoundary();
        form64 += vNHttpFormBuilder.WriteBodyParameter('file', 'test.xml');
        form64 += vNHttpFormBuilder.WriteBoundary();
        String body= '<XMLDocPackage  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"  xmlns:xsd="http://www.w3.org/2001/XMLSchema"><Document><Company>'+company+'</Company><SubmissionType>CDSVendorClaimAcknowledgement</SubmissionType><KeyField>'+claim+'</KeyField><Content><Details><FILENAME>'+filename+'</FILENAME><DOCTYPE></DOCTYPE><VENDORASSIGNMENTID>'+vendorId+'</VENDORASSIGNMENTID></Details><Attachment> <FileName>'+filename+'</FileName><MimeType>application/pdf</MimeType><FileLength>'+filelength+'</FileLength><FileData>'+filedata+'</FileData></Attachment></Content></Document></XMLDocPackage>';
        vNHttpFormBuilder.WriteFileResult result = vNHttpFormBuilder.WriteFile('file', 'test.xml', 'text/xml', Blob.valueOf(body));     
        form64 += result.Content;
        form64 += vNHttpFormBuilder.WriteBoundary(result.EndingType);
        blob formBlob = EncodingUtil.base64Decode(form64);
        string contentLength = string.valueOf(formBlob.size());

        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endpoint);
        
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', contentType);
        httpReq.setHeader('Accept', 'application/json');
        httpReq.setbodyAsBlob(formBlob);   
        httpReq.setTimeout(120000);
        System.debug('http1'+http1);
        if(!Test.isRunningTest())
        {
            httpRes = http1.send(httpReq);
        }
        User usr = [SELECT id,Name,IsPortalEnabled FROM User WHERE id=:UserInfo.getUserId()];
        
        //If it's successful, continue processing
        if(httpRes.getStatusCode() == 200){
            System.debug('httpRes'+httpRes);
            if( caseId != null )
            {
                ContentVersion objCntNote = new ContentVersion();
                objCntNote.Title = 'CDS API';
                objCntNote.PathOnClient = objCntNote.Title + '.snote';
                objCntNote.VersionData = Blob.valueOf(note);
                objCntNote.FirstPublishLocationId = caseId;  // ParentId
                if( usr.IsPortalEnabled ) {
                    
                    list<NetworkMember> memberships = [SELECT NetworkID, MemberID FROM NetworkMember
                                                       WHERE memberID = :UserInfo.getUserId()];
                    if( memberships.size()>0 ) {
                        objCntNote.NetworkID =  memberships[0].NetworkID;
                    }
                }
                return objCntNote;        
            }
            
        } 
        return null; 
    } 
    
    private static void uploadNoteToCDS(
        ServiceUser user, 
        String filedata, 
        String filename,
        String claim,
        String vendorId,
        String underWritingCompany
    ){
        
        String company = getAcroynmFromUnderwritingCompany(underWritingCompany);
        String filelength =  String.valueof( filedata.length());
        String endPoint = serviceAddress + 'api/ClaimVendorRPNote'; 
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        if(vendorId == null)
        {
            vendorId = '';
        }
        System.debug('test4');
        
        Map<String,String> mapOfNote = new Map<String,String>();
        mapOfNote.put('ClaimNumber',claim);
        mapOfNote.put('AssignmentID',vendorId);
        mapOfNote.put('NoteBody',filedata);
        mapOfNote.put('NoteBy',UserInfo.getName());
        
        String reqBody = JSON.serialize(mapOfNote);
        System.debug('reqBody=>'+reqBody);
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endpoint);
        
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setbody(reqBody);   
        httpReq.setTimeout(120000);
        System.debug('http1'+http1);
        if(!Test.isRunningTest())
        {
            httpRes = http1.send(httpReq);
        }
        
        //If it's successful, continue processing
        if(httpRes.getStatusCode() == 200){
            System.debug('CDS Comment Posted');
        }
    }
    
    @future(callout=true)
    public static void updateClaimToCDS(
        String UpdateClaimDates
    ){
        
        ServiceUser user = LogUserIn();
		
        String endPoint = serviceAddress + 'api/ClaimVendorProgressTracking';
        System.debug('endPoint'+endPoint); 
        System.debug('UpdateClaimDates'+UpdateClaimDates);   
        //Note the difference here as compared to the login attempt: The header is similar, but we're using the token, not the password
        String credential = EncodingUtil.base64Encode(Blob.valueOf(ApplicationName + ':' + user.LoginName +':' + user.SessionToken));
        System.debug('credential'+credential);  
        
        HttpRequest httpReq = new HttpRequest();
        HttpResponse httpRes = new HttpResponse();
        Http http1 = new Http();
        httpReq.setMethod('POST');
        httpReq.setEndPoint(endpoint);
        httpReq.setHeader('Authorization' , 'Basic ' + credential);
        httpReq.setHeader('Content-Type', 'application/json');
        httpReq.setHeader('Accept', 'application/json');
        httpReq.setbody(UpdateClaimDates);   
        httpReq.setTimeout(120000);
        if(!Test.isRunningTest()){
            httpRes = http1.send(httpReq);
        }
         System.debug('getBody'+httpRes.getBody());  
        //If it's successful, continue processing
        if(httpRes.getStatusCode() == 200){
            System.debug('CDS Field Updated');
        }
    }
    
    
    private static Date convertStringToDate(String dateString){
        if(dateString != '' && dateString != null){
            String[] dateArray = dateString.split('/');
            String newDateFormat = '';
            if(dateArray.size() == 3){
                //[0] - Month [1] - Day [2] - Year
                newDateFormat = dateArray[2] + '-' + dateArray[0]  + '-' + dateArray[1];
            }
            return Date.valueOf(newDateFormat);
        }
        return null;
    }

        /// An object to hold the important information that is returned from the Authentication server upon a successful login
        public class ServiceUser
        {
            public string ObjectType = 'ServiceUser';
            public Integer UserID { get; set; }
            public string LoginName { get; set; }
            public string FirstName { get; set; }
            public string LastName { get; set; }
            public DateTime LastLogin { get; set; }
            public Integer CompanyID { get; set; }
            public string Password { get; set; }
            public Boolean IsAdmin { get; set; }
            public string EmailAddress { get; set; }
            public string PhoneNumber { get; set; }
            public string CellNumber { get; set; }
            public string FaxNumber { get; set; }
            public string SessionToken { get; set; }
            public string[] ApplicationRoles { get; set; }
            public Boolean AccountSuspended { get; set; }
            public string ApprovedApplication { get; set; }
            public string Account_Type { get; set; }
        }
    
    public class UpdateClaimDates {
        public String ClaimNumber;
        public Integer AssignmentId;
        public String  ProgressDateType;
        public String  Progress_Date;

    }
    
    
}