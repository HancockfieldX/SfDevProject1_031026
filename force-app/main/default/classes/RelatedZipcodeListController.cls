public class RelatedZipcodeListController {
    @AuraEnabled(cacheable=true)
    public static List<Service_Provider_Zip_Code_Junction__c> getZipcodes(
      String recordId,
      Integer pageNumber,
      Integer pageSize,
      String searchKey,
      Boolean showInActiveOnly
    ) {
      Integer offset = (pageNumber - 1) * pageSize;
      String search = '%' + (searchKey != null ? searchKey : '') + '%';
  
      String query =
        'SELECT Id, Is_Active__c, Zip_Code__c, ' +
        'Zip_Code__r.Name, Zip_Code__r.City__c, ' +
        'Zip_Code__r.County__c, Zip_Code__r.State__c ' +
        'FROM Service_Provider_Zip_Code_Junction__c ' +
        'WHERE Service_Provider__c = :recordId ';
  
      if (showInActiveOnly != null && showInActiveOnly) {
        query += 'AND Is_Active__c = false ';
      }
  
      query +=
        'AND (Zip_Code__r.Name LIKE :search OR ' +
        'Zip_Code__r.City__c LIKE :search OR ' +
        'Zip_Code__r.County__c LIKE :search OR ' +
        'Zip_Code__r.State__c LIKE :search) ' +
        'ORDER BY Zip_Code__r.Name ASC ' +
        'LIMIT :pageSize OFFSET :offset';
  
      return Database.query(query);
    }
  
    @AuraEnabled(cacheable=true)
    public static Integer getZipcodesCount(
      String recordId,
      String searchKey,
      Boolean showInActiveOnly
    ) {
      String search = '%' + (searchKey != null ? searchKey : '') + '%';
  
      String query =
        'SELECT COUNT() ' +
        'FROM Service_Provider_Zip_Code_Junction__c ' +
        'WHERE Service_Provider__c = :recordId ';
  
      if (showInActiveOnly != null && showInActiveOnly) {
        query += 'AND Is_Active__c = false ';
      }
  
      query +=
        'AND (Zip_Code__r.Name LIKE :search OR ' +
        'Zip_Code__r.City__c LIKE :search OR ' +
        'Zip_Code__r.County__c LIKE :search OR ' +
        'Zip_Code__r.State__c LIKE :search)';
  
      return Database.countQuery(query);
    }
  
    @AuraEnabled
    public static void updateZipcodes(List<Service_Provider_Zip_Code_Junction__c> zipCodeJunctions) {
        UPDATE zipCodeJunctions;
    }
  
  }