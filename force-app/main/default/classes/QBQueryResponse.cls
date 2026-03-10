public class QBQueryResponse {
    public QueryResponse QueryResponse{get;set;}
		
    public class QueryResponse{
        public list<Vendor> Vendor{get;set;}
        public list<Item> Item{get;set;}
        public Integer startPosition{get;set;}
        public Integer maxResults{get;set;}
        public list<Department> Department{get;set;}
    }
    public class MetaData{
        public String CreateTime{get;set;}
        public String LastUpdatedTime{get;set;}
    }
    public class Department{
        public String Id{get;set;}
        public String domain{get;set;}
        public Boolean Active{get;set;}
        public Boolean sparse{get;set;}
        public String FullyQualifiedName{get;set;}
        public String SyncToken{get;set;}
        public Boolean SubDepartment{get;set;}
        public MetaData MetaData{get;set;}
        public String Name{get;set;}
    }
    public class Item{
        public String Id{get;set;}
        public String Description{get;set;}
        public Boolean sparse{get;set;}
        public String Name{get;set;}
    }
    public class Vendor{
        public Decimal Balance{get;set;}
        public String Id{get;set;}
        public Boolean Active{get;set;}
        public String PrintOnCheckName{get;set;}
        public String SyncToken{get;set;}
        public Boolean sparse{get;set;}
        public String DisplayName{get;set;}
        public MetaData MetaData{get;set;}
        public String domain{get;set;}
        public Boolean Vendor1099{get;set;}
    }
    
    
}