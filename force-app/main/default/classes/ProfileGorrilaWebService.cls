@RestResource(urlMapping='/ProfileGorrilaWebService')
global class ProfileGorrilaWebService {
    
    @HttpPost
    global static String doPost() 
    {
        Map<String,String> paramsMap = RestContext.request.params;
        Map<String,String> getHeaders = RestContext.request.headers;
        String body = RestContext.request.requestBody.toString();
        Boolean authenticated = false; //change to false
        if( getHeaders.keySet().contains('Username') )
        {
            if( getHeaders.keySet().contains('Password') )
            {
                String UserName = getHeaders.get('Username');
                String Password = getHeaders.get('Password');
                String originalUserName = label.ProfileGorillaApiUserName;
                String originalPassword = label.ProfileGorillaApiPassword;
                if(UserName == originalUserName && Password == originalPassword )
                {
                    authenticated = true;
                }
                else
                {
                    authenticated = false;
                }
                
            }
            else
            {
                RestContext.response.statuscode = 401;
                return 'Password is missing';
            }
        }
        else
        {
            RestContext.response.statuscode = 401;
            return 'Credentials are missing';
        }
        
        if(authenticated)
        {
            Map<String,Object> mapOfResponse =  (Map<String,Object>) JSON.deserializeUntyped(body);
            String profileId = String.valueOf( mapOfResponse.get('ProfileId') );
            if(profileId!=null)
            {
                list<Profile__c> profiles = [SELECT Id, Name, Profile_Id__c FROM Profile__c WHERE Profile_Id__c=:profileId];
                if(profiles.size()>0)
                {
                    list<String> profilesId = new list<String>();profilesId.add(profiles[0].Id);
                    Database.executeBatch(new ProfileGorillaBatchHelper(profilesId,body));
                    return 'Profile Updated';
                }
                else
                {
                    String profileName = String.valueOf( mapOfResponse.get('ProfileName') );
                    Profile__c profile = new Profile__c();
                    profile.Name = profileName;
                    profile.Profile_Id__c = profileId;
                    insert profile;
                    return 'Profile Created';
                }
                
            }
            else
            {
                RestContext.response.statuscode = 401;
                return 'No Profile Id Found';
            }
        }
        else
        {
            RestContext.response.statuscode = 401;
            return 'Credentials are incorrect';
        }
    }
}