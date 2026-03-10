public class QBVendor {
		public Vendor Vendor{get;set;}
		//public String time{get;set;}
	public class WebAddr{
		public String URI{get;set;}
	}
	public class Vendor{
		public String FamilyName{get;set;}
		public String PrintOnCheckName{get;set;}
		public String SyncToken{get;set;}
		public String AcctNum{get;set;}
		public String CompanyName{get;set;}
		public PrimaryPhone PrimaryPhone{get;set;}
		public WebAddr WebAddr{get;set;}
		public BillAddr BillAddr{get;set;}
		public Boolean sparse{get;set;}
		public String DisplayName{get;set;}
		public Boolean Active{get;set;}
		public String GivenName{get;set;}
		public Integer Balance{get;set;}
		public String domain{get;set;}
		public String Id{get;set;}
		public Boolean Vendor1099{get;set;}
		public MetaData MetaData{get;set;}
		public PrimaryEmailAddr PrimaryEmailAddr{get;set;}
	}
	public class PrimaryPhone{
		public String FreeFormNumber{get;set;}
	}
	public class PrimaryEmailAddr{
		public String Address{get;set;}
	}
	public class MetaData{
		public String LastUpdatedTime{get;set;}
		public String CreateTime{get;set;}
	}
	public class BillAddr{
		public String CountrySubDivisionCode{get;set;}
		public String Lat{get;set;}
		public String PostalCode{get;set;}
		//public String Long{get;set;}
		public String Line1{get;set;}
		public String Id{get;set;}
		public String City{get;set;}
	}
}