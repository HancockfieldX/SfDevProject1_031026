public class IONAPIUserEditService {
    
    @InvocableMethod(label='Update users in ION' description='Accepts a Contact fileds from Flow, processes it, and returns an output.')
    public static List<ResponseParams> processString(List<RequestParams> requestList) {
        
        List<ResponseParams> responseCollection = new List<ResponseParams>();
        ResponseParams response = new ResponseParams();
        
        if(requestList[0].IONUserId == NULL || requestList[0].IONUserId == ''){
            throw new IllegalArgumentException('ContactId cannot be empty.');
        }
        try{
            String validatedPhone = 
                (!String.isBlank(requestList[0].phone) && 
                 Pattern.matches('\\+1\\d{10}', requestList[0].phone)) 
                ? requestList[0].phone 
                : '';
            Map<String, Object> requestBody = new Map<String, Object>();
            requestBody.put('firstName', requestList[0].firstName);
            requestBody.put('lastName', requestList[0].lastName);
            requestBody.put('phoneNumber', validatedPhone);
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:ION_API/api/1.1/users/'+requestList[0].IONUserId); 
            req.setMethod('PUT');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            if(res.getStatusCode() == 200 || res.getStatusCode() == 201){
                response.outputResponse = '<p style="text-align: center;"><strong style="font-size: 14px; background-color: rgb(212, 237, 218);'+ 
                    'color: rgb(21, 87, 36); padding: 10px; border-radius: 5px; display: inline-block;"> Your requested changes have been successfully updated in ION. </strong></p>';
            }else{  
                response.outputResponse = '<p style="text-align: center;"><strong style="font-size: 14px; background-color: #f8d7da;'+
                    ' color: #721c24; padding: 10px; border-radius: 5px; display: inline-block;">' +
                    'Failed: ' + res.getBody() + '</strong></p>';
            }
            
        }catch(Exception e){
            response.outputResponse = 'Failed: '+e.getMessage();
        }
        responseCollection.add(response);
        return responseCollection;
    }
    
    public class RequestParams {
        @InvocableVariable(label='IONUserId' required=true)
        public String IONUserId; 
        @InvocableVariable(label='firstName' required=true)
        public String firstName;
        @InvocableVariable(label='lastName' required=true)
        public String lastName;
        @InvocableVariable(label='phone')
        public String phone;
    }
    
    
    public class ResponseParams {
        @InvocableVariable(label='Response')
        public String outputResponse;
    }
}