public class TriggerContextUtility {
    
    private static boolean firstRun = true;
    private static boolean allowSecondRun = true;
    public static boolean isFirstRun() {
        return firstRun;
    }
    
    public static void setFirstRunFalse(){
        firstRun = false;
    }
    public static void setFirstRunTrue(){
        firstRun = True;
    }
    public static boolean isSecondRun() {
        return allowSecondRun;
    }
    public static void setSecondRunFalse(){
        allowSecondRun = false;
    }
}