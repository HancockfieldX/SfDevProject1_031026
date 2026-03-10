public class CDSVClaimDataEntity {
	public String id;
	public Integer AssignmentID;
	public String AssignStatus;
	public String AssignedBy;
	public String AssignedDT;
	public String Specialty;
	public String Comment;
	public Claim_Data Claim_Data;

	public class Claim_Contacts {
		public String id;
		public Integer Claim_Contact_ID;
		public Integer FK_Claim_ID;
		public String Contact_Type;
		public String First_Name;
		public String Last_Name;
		public String Address;
		public String City;
		public String State;
		public String ZIP;
		public String Home_Phone;
		public String Work_Phone;
		public String Cell_Phone;
		public String Email;
		public String Contact_Notes;
		public String Middle_Name;
		public String Claimant_Type;
	}

	public class Claim_Data_Prior_Claims {
        public String id;
		public Integer PriorClaim_ID;
		public Integer FK_Claim_ID;
		public String Prior_Claim_Number;
		public String Prior_Claim_Loss_Description;
		public Double Prior_Claim_Total_Incurred;
		public String Prior_Claim_CatCode;
		public String Prior_Claim_LossDate;
	}

    public class Claim_Data {
		public String id;
		public Integer Claim_ID;
		public String Company;
		public String ClaimNum;
		public String Master_Company;
		public String Policy_Symbol;
		public String Policy_Number;
		public String Policy_Module;
		public String Policy_Location;
		public String Property_Address;
		public String Property_City;
		public String Property_State;
		public String Property_ZIP;
		public String Loss_Date;
		public String Report_Date;
		public String Claim_Added;
		public String Adjuster_Assigned;
		public String Claim_Accepted_Date;
		public String ClAIM_ASSIGN_NOTES_DATETIME;
		public String Loss_Type;
		public String Description;
		public String Catcode;
		public String Claim_Assignment_Status;
		public String XWind;
		public String Loss_Severity;
		public String CLAIM_ASSIGN_NOTES;
		public Integer CLAIM_ASSIGN_NOTES_USERID;
		public Double ReserveAmount;
		public String ReserveChangeNotes;
		public List<Claim_Contacts> Claim_Contacts;
		public List<Claim_Data_Prior_Claims> Claim_Data_Prior_Claims;
		public List<Claim_Data_Prior_Claims> Claim_Notes;
	}

	public static List<CDSVClaimDataEntity> parse(String json) {
		return (List<CDSVClaimDataEntity>) System.JSON.deserialize(json, List<CDSVClaimDataEntity>.class);
	}
}