@istest
public class CDSServiceHelperTest {
    @isTest
    public static void htmlEncodeTest(){
        String str = CDSServiceHelper.htmlencode('"<Black&White>"');
        System.assert(str == '&quot;&lt;Black&amp;White&gt;&quot;','Encoded value should be &quot;&lt;Black&amp;White&gt;&quot;');
    }
    
    @isTest
    public static void htmlDecodeTest(){
        String str = CDSServiceHelper.htmldecode('&quot;&lt;Black&amp;White&gt;&quot;');
        System.assert(str == '"<Black&White>"','Encoded value should be "<Black&White>"');
    }
}