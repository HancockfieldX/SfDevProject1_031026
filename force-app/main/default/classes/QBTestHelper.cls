public class QBTestHelper {
    public static QB_Credential__mdt getCredential() {
        QB_Credential__mdt c = new QB_Credential__mdt();
        c.MinorVersion__c = '65';
        c.Realm_Id__c = '1234567890';
        return c;
    }
}