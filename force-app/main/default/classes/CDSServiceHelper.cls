public class CDSServiceHelper {
    
    //Returns html encoded value of the passed in String
    //Example "<Black&White>" will be returned as &quot;&lt;Black&amp;White&gt;&quot;
    public static String htmlEncode(String str){
        if(str != null && str != ''){
            str = str.escapeHtml4();
        }
        return str;
    }
    
    //Returns html decoded value of the passed in String
    //Example &quot;&lt;Black&amp;White&gt;&quot; will be returned as "<Black&White>"
    public static String htmlDecode(String str){
        if(str != null && str != ''){
            str = str.unescapeHtml4();
        }
        return str;
    }
    
}