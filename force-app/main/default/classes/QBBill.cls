public class QBBill {
	public Bill Bill{get;set;}
	//public String time{get;set;}
	public class VendorRef{
		public String value{get;set;}
		public String name{get;set;}
        public VendorRef(String name,String value){
            this.name=name;
            this.value=value;
        }
	}
	public class TaxCodeRef{
		public String value{get;set;}
        public TaxCodeRef(String value){
            this.value = value;
        }
	}
	public class SalesTermRef{
		public String value{get;set;}
	}
	public class ProjectRef{
		public String value{get;set;}
	}
	public class MetaData{
		public String CreateTime{get;set;}
		public String LastUpdatedTime{get;set;}
	}
	public class LinkedTxn{
		public String TxnType{get;set;}
		public String TxnId{get;set;}
	}
	public class Line{
		public ProjectRef ProjectRef{get;set;}
		public Decimal Amount{get;set;}
		public String DetailType{get;set;}
		public String Id{get;set;}
		public String Description{get;set;}
		public AccountBasedExpenseLineDetail AccountBasedExpenseLineDetail{get;set;}
        public Line(String detailType,Decimal amount,String id,String description,AccountBasedExpenseLineDetail accountBasedExpenseLineDetail){
            this.detailType = detailType;
            this.Amount = amount;
            this.Id = id;
            this.Description = description;
            this.AccountBasedExpenseLineDetail = accountBasedExpenseLineDetail;
        }
	}
	public class CustomerRef{
		public String value{get;set;}
		public String name{get;set;}
        public CustomerRef(String name, String value){
            this.name=name;
            this.value=value;
        }
	}
	public class CurrencyRef{
		public String value{get;set;}
		public String name{get;set;}
	}
	public class Bill{
		public String DueDate{get;set;}
		public list<LinkedTxn> LinkedTxn{get;set;}
		public CurrencyRef CurrencyRef{get;set;}
		public SalesTermRef SalesTermRef{get;set;}
		public Decimal TotalAmt{get;set;}
		public Boolean sparse{get;set;}
		public String TxnDate{get;set;}
		public VendorRef VendorRef{get;set;}
		public APAccountRef APAccountRef{get;set;}
		public list<Line> Line{get;set;}
		public Integer Balance{get;set;}
		public String Id{get;set;}
		public String domain{get;set;}
		public MetaData MetaData{get;set;}
		public String SyncToken{get;set;}
	}
	public class APAccountRef{
		public String value{get;set;}
		public String name{get;set;}
	}
	public class AccountRef{
		public String name{get;set;}
		public String value{get;set;}
        public AccountRef(String name, String value){
            this.name=name;
            this.value=value;
        }
	}
	public class AccountBasedExpenseLineDetail{
		public TaxCodeRef TaxCodeRef{get;set;}
		public String BillableStatus{get;set;}
		public CustomerRef CustomerRef{get;set;}
		public AccountRef AccountRef{get;set;}
        public AccountBasedExpenseLineDetail(AccountRef accountRef,CustomerRef CustomerRef,TaxCodeRef TaxCodeRef){
            this.AccountRef = accountRef;
            this.CustomerRef = customerRef;
            this.TaxCodeRef = taxCodeRef;
        }
	}
}