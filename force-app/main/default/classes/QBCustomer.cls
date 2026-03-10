public class QBCustomer {
		@AuraEnabled
        public Boolean Taxable;
		@AuraEnabled
        public Boolean Job;
		@AuraEnabled
        public Boolean BillWithParent;
		@AuraEnabled
        public Decimal Balance;
		@AuraEnabled
        public Decimal BalanceWithJobs;
		@AuraEnabled
        public CurrencyRef CurrencyRef;
		@AuraEnabled
        public String PreferredDeliveryMethod;
		@AuraEnabled
        public Boolean IsProject;
		@AuraEnabled
        public String domain;
		@AuraEnabled
        public Boolean sparse;
        @AuraEnabled
		public Integer Id;
		@AuraEnabled
        public String SyncToken;
		@AuraEnabled
        public MetaData MetaData;
		@AuraEnabled
        public String GivenName;
        @AuraEnabled
		public String FamilyName;
		@AuraEnabled
        public String FullyQualifiedName;
        @AuraEnabled
		public String CompanyName;
		@AuraEnabled
        public String DisplayName;
		@AuraEnabled
        public String PrintOnCheckName;
		@AuraEnabled
        public Boolean Active;
		@AuraEnabled
        public PrimaryEmailAddr PrimaryEmailAddr;
		@AuraEnabled
        public DefaultTaxCodeRef DefaultTaxCodeRef;
    
    public class MetaData {
		@AuraEnabled
        public String CreateTime;
		@AuraEnabled
        public String LastUpdatedTime;
	}

    public class DefaultTaxCodeRef {
		@AuraEnabled
        public String value;
	}

	public class PrimaryEmailAddr {
		@AuraEnabled
        public String Address;
	}
    public class CurrencyRef {
		@AuraEnabled
        public String value;
		@AuraEnabled
        public String name;
	}
	}