public without sharing class MRNNoteController {
    
    /*
     * Name : getNotes
     * Des :  get notes records based on their parent Id
     * */
    @AuraEnabled
    public static List<Note> getNotes(String parentId){
        List<Note> notesList = [select Id, Title, Body, ParentId from Note where ParentId = :parentId Order by CreatedDate desc];
        
        return notesList;
    }
    
    /*
     * Name : upsertNote
     * Des : upsert notes record with their title and body field.
     * */
    @AuraEnabled
    public static void upsertNote(String parentId, String noteId, String title, String body){
        Note noteObj = new Note();
        noteObj.ParentId = parentId;
        if(String.isNotBlank(noteId)){
            noteObj.Id = noteId;
        }
        noteObj.Title = title;
        noteObj.Body = body;
        
        upsert noteObj;
    }

}