// File: force-app/main/default/classes/ZipJunctionTableController.cls
public with sharing class ZipJunctionTableController {
    public class RowDTO {
        @AuraEnabled public Id Id;
        @AuraEnabled public Id ZipCode;
        @AuraEnabled public String Zip_Name;
        @AuraEnabled public String City;
        @AuraEnabled public String County;
        @AuraEnabled public String State;
        @AuraEnabled public Boolean IsActive;
    }
    public class PageResult {
        @AuraEnabled public List<RowDTO> rows;
        @AuraEnabled public Integer total;
    }

    @AuraEnabled(cacheable=true)
    public static PageResult fetchPage(String parentId, String searchKey, Integer pageSize, Integer pageNumber) {
        if (pageSize == null || pageSize <= 0) pageSize = 50;
        if (pageNumber == null || pageNumber <= 0) pageNumber = 1;

        Integer offsetRows = (pageNumber - 1) * pageSize;
        String likeResult = (searchKey == null || searchKey.trim() == '') ? null : '%' + searchKey.trim() + '%';

        parentId = MyEncodingUtil.decodeString(parentId);

        // Base WHERE pieces
        List<String> whereClauses = new List<String>();
        if (parentId != null) whereClauses.add('Service_Provider__c = :parentId'); // adjust field name if your parent differs
        if (likeResult != null) {
            whereClauses.add(
                '(Zip_Code__r.Name LIKE :likeResult OR ' +
                ' Zip_Code__r.City__c LIKE :likeResult OR ' +
                ' Zip_Code__r.County__c LIKE :likeResult OR ' +
                ' Zip_Code__r.State__c LIKE :likeResult)'
            );
        }
        String whereSoql = whereClauses.isEmpty() ? '' : ' WHERE ' + String.join(whereClauses, ' AND ');

        // Total count (for pagination UI)
        Integer totalRows = (Integer)Database.countQuery(
            'SELECT COUNT() FROM Service_Provider_Zip_Code_Junction__c' + whereSoql
        );

        // Page rows
        List<Service_Provider_Zip_Code_Junction__c> recs = Database.query(
            'SELECT Id, Is_Active__c, Zip_Code__c,' +
            '       Zip_Code__r.Name, Zip_Code__r.City__c, Zip_Code__r.County__c, Zip_Code__r.State__c ' +
            'FROM Service_Provider_Zip_Code_Junction__c' + whereSoql +
            ' ORDER BY Zip_Code__r.Name ' +
            ' LIMIT :pageSize OFFSET :offsetRows'
        );

        List<RowDTO> dto = new List<RowDTO>();
        for (Service_Provider_Zip_Code_Junction__c r : recs) {
            RowDTO d = new RowDTO();
            d.Id = r.Id;
            d.ZipCode = r.Zip_Code__c;
            d.Zip_Name = (r.Zip_Code__r != null) ? r.Zip_Code__r.Name : null;
            d.City = (r.Zip_Code__r != null) ? r.Zip_Code__r.City__c : null;
            d.County = (r.Zip_Code__r != null) ? r.Zip_Code__r.County__c : null;
            d.State = (r.Zip_Code__r != null) ? r.Zip_Code__r.State__c : null;
            d.IsActive = r.Is_Active__c;
            dto.add(d);
        }

        PageResult result = new PageResult();
        result.rows = dto;
        result.total = totalRows;
        return result;
    }

    @AuraEnabled
    public static void updateActives(List<Service_Provider_Zip_Code_Junction__c> updates) {
        if (updates == null || updates.isEmpty()) return;
        Database.update(updates, false);
    }
}