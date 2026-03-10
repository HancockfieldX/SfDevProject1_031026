public class CDSAcceptClaimEntity {
	public Integer AssignmentID{ get; set; }
    public Claim_Data Claim_Data{ get; set; }

    public class Claim_Data {
        public String Company{ get; set; }
		public String ClaimNum{ get; set; }
    }
}