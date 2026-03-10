public class QboExtentionHelper {
    public static string firstType = 'Regular';
    public static string secondType = 'Peer Comp';
    public static string secondSubType = 'Peer Comp Reopened';
    public static string thirdType = 'PRN';
    //public static string fourthType = 'Supplement'; Removed by request of Diana
    //public static string fourthSubType = 'Supplement Update'; Removed by request of Diana
    public static string fifthType = 'Modified Supplement';
    public static string modifyType = 'Modify';
    
    // Code for fourth type and fourth sub (i.e. Supplement and Supplement Update has been removed)

    public static decimal getCalculatedInvoiceAmount(Case caseObj) {
        String invType = getInvoiceType(caseObj);
        if(invType==firstType){
            return qboExtension.getInvoiceAmount(caseObj);
        } else if(invType==secondType || invType==secondSubType) {
            return getSecondTypeAmt(caseObj);
        } else if(invType==thirdType) {
            return getThirdTypeAmt(caseObj);
        } else if(invType==fifthType) {
            return getFifthTypeAmt(caseObj);
        } else if(invType==modifyType) {
            return getModifyTypeAmt(caseObj); 
        }
        return 0;
    }
    
    public static String getInvoiceType(Case caseObj) {
        List<Invoices__c> invoiceList = qboExtension.getInvoiceStatus(caseObj);
        Invoices__c invObj;
        if(invoiceList != null){
            invObj = invoiceList[invoiceList.size()-1];
        }
        if(caseObj.Peer_Comp__c){
            if(caseObj.Peer_Comp_Reopened__c) {
                return secondSubType;
            }
            return secondType;
        } else if (caseObj.PRN_Program_Fee__c != null && caseObj.Apply_Invoice_Fee__c) {
            return thirdType;
        } else if (caseObj.Create_New_Supplement_Invoice__c) {
            return fifthType;
        } else {
            return firstType;
        }
    }
    
    public static decimal getSecondTypeAmt(Case caseObj) {
        Decimal peerCompAmt = caseObj.Peer_Comp_Amount__c==null ? 0:caseObj.Peer_Comp_Amount__c;
        if(caseObj.Peer_Comp_Reopened__c){
            decimal finalInvAmt = qboExtension.getInvoiceAmount(caseObj);
            return finalInvAmt - peerCompAmt;
        } else {
            return peerCompAmt;
        }
    }
    
    public static decimal getThirdTypeAmt(Case caseObj) {
        return (caseObj.PRN_Program_Fee__c/100) * decimal.valueOf(caseObj.Estimate_Amount__c);
        //return (caseObj.PRN_Program_Fee__c/100) * caseObj.Corrected_Estimate_Amount__c;
    }
    
    public static decimal getFifthTypeAmt(Case caseObj) {
        return caseObj.Supplement_Amount__c == null ? 0 : caseObj.Supplement_Amount__c;
    }
    
    public static decimal getModifyTypeAmt(Case caseObj) {
         Decimal revAmt = 0;
            if(caseObj.Apply_Deductible__c==true && caseObj.Deductible_Amount__c!=null){
                revAmt = revAmt - caseObj.Deductible_Amount__c;
            }
            if(caseObj.Depreciation__c!=null) {
                revAmt = revAmt - caseObj.Depreciation__c; 
            }
            if(caseObj.Insurance_Carrier_Already_Paid__c !=null) {
                revAmt = revAmt - caseObj.Insurance_Carrier_Already_Paid__c; 
            }
            return revAmt;
        
    }
    
    public static void updateInvAmtCase(Case caseObj, Decimal amt) {
        caseObj.qb_invoice_amount__c = amt;
       // if(caseObj.Revised_Amount__c!=null) {
            //caseObj.Prev_Revised_Amount__c = caseObj.Old_Revised_Amount__c;
            //caseObj.Old_Revised_Amount__c = caseObj.Revised_Amount__c;
        //}             
        update caseObj;
    }
    
    public static void updateInvAmt(Invoices__c invObj, Decimal amt, String emailTime) {
        invObj.amount__c = amt;
        if(emailTime!=null){
            invObj.QB_Email_Time__c = emailTime;
        }
        update invObj;
    }
}