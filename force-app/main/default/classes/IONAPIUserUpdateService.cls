public class IONAPIUserUpdateService {
    
    @InvocableMethod(label='Update group in ION' description='Accepts a Contact fileds from Flow, processes it, and returns an output.')
    public static void processString(List<RequestParams> requestList) {
        
        if(requestList[0].IONUserId == NULL || requestList[0].IONUserId == ''){
            throw new IllegalArgumentException('ContactId cannot be empty.');
        }
        if(requestList[0].groupId == NULL || requestList[0].groupId == ''){
            throw new IllegalArgumentException('groupId cannot be empty.');
        }
        
       UpdateGroupId(requestList[0].IONUserId,requestList[0].groupId);
    }
    
    @future(callout=true)
    public static void UpdateGroupId(String userId, String groupId){
         try{
             Map<String, Object> requestBody = new Map<String, Object>();
            Set<String> groupIds = new Set<String>{groupId};
            requestBody.put('groupIds', groupIds);
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:ION_API/api/1.1/users/'+userId); 
            req.setMethod('PUT');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            if(res.getStatusCode() == 200 || res.getStatusCode() == 201){
                System.debug('SUCESS::'+res.getStatusCode()+' Description'+res.getBody());
            }else{
                System.debug('FAILED::'+res.getStatusCode()+' Description'+res.getBody());
            }
            
        }catch(Exception e){
            System.debug('Failed: '+e.getMessage());
        }
    }
    
    public class RequestParams {
        @InvocableVariable(label='IONUserId' required=true)
        public String IONUserId; 
        @InvocableVariable(label='GroupId' required=true)
        public String groupId;
    }
}