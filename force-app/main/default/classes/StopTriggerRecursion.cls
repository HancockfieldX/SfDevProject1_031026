public class StopTriggerRecursion {
    
    /* These variable will be use to stop Case trigger recursion  */
    public static boolean insertCaseRec = true;
    public static boolean updateCaseRec = true;
    public static boolean deleteCaseRec = true;
    
    
     /* These variable will be use to stop Case trigger recursion for MRN records */
    public static boolean insertCaseRecMRN = true;
    public static boolean updateCaseRecMRN = true;
    /* These variable will be use to stop Engineering trigger recursion  */
    public static boolean insertEngRec = true;
    public static boolean updateEngRec = true;
    public static boolean deleteEngRec = true;
    
    public static boolean updatePM = true;
    
    /* These variable will be use to stop Engineering trigger recursion  */
    public static boolean insertMRNRec = true;
    public static boolean updateMRNRec = true;

    
    /* These variable will be use to stop Community Notes trigger recursion  */
    public static boolean insertCommunityNotesRec = true;
    public static boolean updateCommunityNotesRec = true;
    public static boolean deleteCommunityNotesRec = true;
    
     /* These variable will be use to stop Content Notes trigger recursion  */
    public static boolean insertContentNotesRec = true;
    public static boolean updateContentNotesRec = true;
    public static boolean deleteContentNotesRec = true;
    
     /* These variable will be use to stop ContentDocumentLink trigger recursion  */
    public static boolean stopCaseConDocLink = true;
    public static boolean stopMrnEngConDocLik = true;
    
    /* These variable will be use to stop feedItem trigger recursion  */
    public static boolean stopFeedItem = true;
    
    Public static Boolean firstcall=true;
    Public static Boolean updateXactServiceProvider = true;
    Public static Boolean updateJobTypeToXact = true;
    
    Public static Boolean insertCreateRIM = true;
    Public static Boolean updateReporting = true;
    
    Public static Boolean checkforPRNJobCompleted = true;
    
    Public static Boolean updateduplicate = true;
    
    public static Boolean sentCaseToHancockOnCreate = true; 
    public static Boolean sentCaseToHancockOnUpdate = true;
    public static Boolean isCancelXactCase = true;
    public static Boolean isSentToQBO = true;
    
    
    public static Boolean createNoteFromListView = true;
    
}