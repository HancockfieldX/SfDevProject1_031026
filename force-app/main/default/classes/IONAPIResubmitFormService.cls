public class IONAPIResubmitFormService implements Database.AllowsCallouts{
    
    @InvocableMethod(label='Redispatch to ION' description='Send API request to ION for a MRN record.')
    public static void dispatchForm(List<RequestParams> requestParamsList) {
        
        if (requestParamsList.isEmpty()){
            throw new IllegalArgumentException('Request parameters cannot be empty.');
        }
        if (requestParamsList[0].ManagedRepairNetworkId == null || requestParamsList[0].PriorSPId == null) {
            throw new IllegalArgumentException('ManagedRepairNetworkId, GroupId are required.');
        }
        try{
            System.enqueueJob(new IONAPIResubmitFormQueueable(requestParamsList[0].ManagedRepairNetworkId, requestParamsList[0].PriorSPId));
        }
        catch(Exception e){   
            System.debug('GETEXCEPTION:: '+e.getMessage());
        }
    }
    
    public class RequestParams {
        @InvocableVariable(label='MRN Id' required=true)
        public Id ManagedRepairNetworkId;
        
        // @InvocableVariable(label='GroupId' required=true)
        // public String GroupId;
        
        @InvocableVariable(label='PriorServiceProvider' required=true)
        public String PriorSPId;
    }
}