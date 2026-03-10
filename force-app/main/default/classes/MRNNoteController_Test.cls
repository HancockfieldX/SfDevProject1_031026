@IsTest
public class MRNNoteController_Test {
    
    @IsTest
    public static void notes_Test(){
        
        Account A = new Account();
        A.Name = 'American Integrity';
        insert A;
        Account M = new Account();
        M.Name = 'Maison Insurance';
        insert M;
        Account S = new Account();
        S.Name = 'Swyfft';
        insert S;
        Account O = new Account();
        O.Name = 'Olympus Insurance';
        insert O;
        
        Managed_Repair_Network__c mRN = new Managed_Repair_Network__c();
        mRN.Claim__c = 'Test';
        insert mRN;
        
        Note nt = new note();
        nt.ParentId = mRN.Id;
        nt.Body = 'Test Body';
        nt.Title = 'Test Title';
        insert nt;
        
        MRNNoteController.getNotes(mRN.Id);
        MRNNoteController.upsertNote(mRN.Id, nt.Id, 'title', 'bdy');
    }
}