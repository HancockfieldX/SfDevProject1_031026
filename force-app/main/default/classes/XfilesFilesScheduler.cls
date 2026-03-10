public class XfilesFilesScheduler implements Schedulable {
   String objectName; // For which the file/attachments needs to be processed
    String jobName; // The job name required to abort it after complete process
    
    public XfilesFilesScheduler(String objName,String jobNM){
        this.objectName = objName;
        this.jobName = jobNM;
    }
    
    public void execute(SchedulableContext sc){
        String querycondition=XFILES__xFiles_custom_setting__c.getInstance().Object_Query_Condition__c;
        XfielsProcessAttachmentsAndFilesToOD.processFilesToOneDrive(objectName,querycondition);
    }
}