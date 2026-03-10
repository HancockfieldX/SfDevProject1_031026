/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 08-19-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
public without sharing class ServiceProviderZipUploaderController {
    
    
     /**@description : Jira Ticket#: NSE-1089
     * Processes a list of Zip Codes for a given Service Provider.
     * This  method is controller method of ZipCodeUploader Lightning Web Component, checks whether each Zip Code already has a junction record with the Service Provider.
     * - If it exists and is active → added to "Existing Active".
     * - If it exists but inactive → re-activated and added to "Activated".
     * - If it doesn’t exist → a new junction record is created (if valid Zip_Code__c exists).
     *
     * @param parsedZipCodes   List of Zip Code values (as strings) to be processed.(Parsed from csv file)
     * @param serviceProviderId The Id of the Service Provider for which junctions should be created or updated.
     * @return A Map<String, List<String>> containing categorized results:
     *         - "Newly Created": Zip codes for which new junctions were inserted.
     *         - "Activated": Zip codes for which inactive junctions were reactivated.
     *         - "Existing Active": Zip codes that were already active and required no changes.
     * @throws AuraHandledException if a provided zip code does not exist in the Zip_Code__c object
     *                              and therefore a junction cannot be created.
     * @author C.Jorayev
     */
    @AuraEnabled
    public static Map<String, List<String>> processZipCodes(List<String> parsedZipCodes, Id serviceProviderId) {
        
        // Holds already existing junction records by zip code name
        Map<String, Service_Provider_Zip_Code_Junction__c> existingServiceProviderZipCodeJunctionRecords = new Map<String, Service_Provider_Zip_Code_Junction__c>();
        
        // Query all existing junction records for this Service Provider + provided Zip Codes
        List<Service_Provider_Zip_Code_Junction__c> zipCodeServiceProviderJunctionRecords = [
            SELECT Id, Zip_Code__c, Zip_Code__r.Name, Service_Provider__c, Is_Active__c
            FROM Service_Provider_Zip_Code_Junction__c
            WHERE Service_Provider__c = :serviceProviderId AND Zip_Code__r.Name IN :parsedZipCodes
        ];
        
        // Prepare map from query result to avoid nested for loop
        for (Service_Provider_Zip_Code_Junction__c junction : zipCodeServiceProviderJunctionRecords) {
            existingServiceProviderZipCodeJunctionRecords.put(junction.Zip_Code__r.Name, junction);
        }
        
        //Initialize lists.
        List<String> notExistingZipCodes = new List<String>();
        List<String> existingActiveZipCodes = new List<String>();
        List<String> existingInactiveZipCodes = new List<String>();
        List<String> invalidZipCodes = new List<String>();
        List<String> newlyCreatedRecords = new List<String>();
        List<Service_Provider_Zip_Code_Junction__c> junctionRecordsToActivate = new List<Service_Provider_Zip_Code_Junction__c>();
        List<Service_Provider_Zip_Code_Junction__c> junctionRecordsToCreate = new List<Service_Provider_Zip_Code_Junction__c>();
        Map<Id, String> zipCodeNameById = new Map<Id, String>();
        Map<String, Id> zipCodeIdByName = new Map<String, Id>();
        Map<String, List<String>> result = new Map<String, List<String>>();
        
         // --- Step 1: Categorize provided Zip Codes ---
        for (String zipcode : parsedZipcodes) {
            Service_Provider_Zip_Code_Junction__c spzcj = existingServiceProviderZipCodeJunctionRecords.get(zipcode);
            if (spzcj != null) {
                // Junction record already exists
                system.debug('Found existing junction record for zip code: ' + zipcode);
                
                if (spzcj.Is_Active__c) {
                    // Already active, just add to report
                    existingActiveZipCodes.add(zipcode);
                } else {
                    // Found inactive junction, activate it
                    system.debug('Activating existing inactive junction record for zip code: ' + zipcode);
                    spzcj.Is_Active__c = true;
                    junctionRecordsToActivate.add(spzcj);
                    
                }
            } else {
                // No junction exists → will be candidate for creation
                system.debug('No existing junction record found for zip code: ' + zipcode);
                notExistingZipCodes.add(zipcode);
            }
        }
        
        
        // --- Step 2: Handle non-existing junctions (create new ones if valid Zip_Code__c exists) ---
        if (!notExistingZipCodes.isEmpty()) {
            List<Zip_Code__c> zipCodeRecords = [SELECT Id, Name FROM Zip_Code__c WHERE Name IN :notExistingZipCodes];
            system.debug('Found ' + zipCodeRecords.size() + ' zip code records for new junction creation.');
            if(!zipCodeRecords.isEmpty()) {
                system.debug('Zip code records found: ' + zipCodeRecords);
                for (Zip_Code__c zpc : zipCodeRecords) {
                    zipCodeNameById.put(zpc.Id, zpc.Name);
                    zipCodeIdByName.put(zpc.Name, zpc.Id);
                    
                }
                system.debug('Zip code name by ID map: ' + zipCodeNameById);
                system.debug('Zip code ID by name map: ' + zipCodeIdByName);
                
                for (String zipName : notExistingZipCodes) {
                    if (zipCodeIdByName.containsKey(zipName)) {
                        Service_Provider_Zip_Code_Junction__c zpjrec = new Service_Provider_Zip_Code_Junction__c();
                        zpjrec.Service_Provider__c = serviceProviderId;
                        zpjrec.Zip_Code__c = zipCodeIdByName.get(zipName);
                        zpjrec.Is_Active__c = true;
                        junctionRecordsToCreate.add(zpjrec);
                        system.debug('@@@@@zip code record to create: ' + zpjrec);
                    }
                    
                }
            }
            else 
            {
                system.debug('No zip code records found for new junction creation.');
                throw new AuraHandledException('No zip code records found for the provided zip codes: ' + notExistingZipCodes);
            }
            
        }
        
        // --- Step 3: Perform DML (insert new junctions, update existing inactive ones) ---
        try {
            if (!junctionRecordsToCreate.isEmpty()) {
                insert junctionRecordsToCreate;
                for (Service_Provider_Zip_Code_Junction__c newJunction : junctionRecordsToCreate) {
                    newlyCreatedRecords.add(zipCodeNameById.get(newJunction.Zip_Code__c));
                }
                system.debug('Inserted ' + junctionRecordsToCreate.size() + ' new junction records.');
            }
            if (!junctionRecordsToActivate.isEmpty()) {
                update junctionRecordsToActivate;
                for(Service_Provider_Zip_Code_Junction__c updatedJunction : junctionRecordsToActivate) {
                    existingInactiveZipCodes.add(updatedJunction.Zip_Code__r.Name);
                }
                system.debug('Updated ' + junctionRecordsToActivate.size() + ' existing junction records to active.');
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Cannot create or update records: ' + ex.getMessage());
        }
        
        // --- Step 4: Prepare categorized results ---
        result.put('Newly Created', newlyCreatedRecords);
        result.put('Activated', existingInactiveZipCodes);
        result.put('Existing Active', existingActiveZipCodes);
        
        return result;
    }
    
        /**
        * @description Jira Ticket# : NSE-1081
        * Invocable method that retrieves Zip Code records based on filters provided in the request.
        * 
        * @param requests List of {@ZipCodeRequests} objects containing filter criteria 
        *                 (Zip, County, State, City). 
        * @return List of {@ZipCodeResult}, each containing a list of matching Zip_Code__c records. 
        *         Returns an empty list if no results are found or if the input is null/empty.
        * 
        * Note: 
        * 		We need to build a dynamic query string based on whether parameters are null or not. 
        * 		This level of conditional query construction cannot be achieved directly in Flow, 
        * 		that's why an invocable method is used here.
        * 
        * @author C.Jorayev
        */
    @InvocableMethod(label='get zip codes' description='Pass parameters to get zip code records')
    public static List<ZipCodeResult> getZipCodes(List<ZipCodeRequests>requests)
    {
        // List to hold queried Zip_Code__c records
        List<Zip_Code__c> result = new List<Zip_Code__c>();
        
        // List to hold the response wrapper object
        List<ZipCodeResult> ZipCodeResults = new List<ZipCodeResult>();
        
        // Exit early if no requests were passed
        if(requests==null || requests.isEmpty()) return ZipCodeResults;
        
        // Take the first request (Flow always passes a single record in the list)
        ZipCodeRequests request = requests[0];
        
        // Base SOQL query string to fetch Zip_Code__c records
        String baseQuery ='SELECT Id,Name,City__c,State__c,County__c FROM Zip_Code__c';
        
         // Dynamic WHERE clause conditions
        List<String> whereClauses = new List<String>();
        
         // Map to hold bind variables
        Map<String,Object> binds = new Map<String,Object>();
        
        // Null check filtering parameters to define query string dynamically
        if(String.isNotBlank(request.Zip))
        {
            whereClauses.add('Name=:zip');
            binds.put('zip',request.Zip.trim());
        }
        if(String.isNotBlank(request.County))
        {
            whereClauses.add('County__c=:County');
            binds.put('County',request.County.trim());
        }
        if(String.isNotBlank(request.State))
        {
            whereClauses.add('State__c=:State');
            binds.put('State',request.State.trim());
        }
        if(String.isNotBlank(request.City))
        {
            whereClauses.add('City__c=:City');
            binds.put('City',request.City.trim());
        }
        
        
        // If at least one filter is applied, finalize query and execute
        if(!whereClauses.isEmpty())
        {
            baseQuery+=' WHERE '+String.join(whereClauses,' AND ');
            system.debug('###baseQuery: '+baseQuery);
            
            // Execute query with bind parameters (runs in system mode)
            result = Database.queryWithBinds(baseQuery,binds,AccessLevel.SYSTEM_MODE);
        }
       	system.debug('%%%%return '+result);
        
        
        // Wrap results into ZipCodeResult only if records are found
        if(!result.isEmpty())
        {
            ZipCodeResult zcr = new ZipCodeResult();
            zcr.zipCodes = result;
            ZipCodeResults.add(zcr);
        }
        
        return ZipCodeResults;
    }
    
    /**
     * Request wrapper class used to pass filter criteria into the invocable method.
     */
    public Class ZipCodeRequests
    {
        @InvocableVariable public String Zip;
        @InvocableVariable public String County;
        @InvocableVariable public String City;
        @InvocableVariable public String State;
        

    }
     
    /**
     * Response wrapper class used to return matching Zip_Code__c records from the invocable method.
     */
    public class ZipCodeResult {
         @InvocableVariable public List<Zip_Code__c> zipCodes;
     } 
}