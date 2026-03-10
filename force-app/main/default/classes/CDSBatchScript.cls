global class CDSBatchScript  implements Database.Batchable<Case> , Database.Stateful , Database.AllowsCallouts{
    
    global String credential = '';
    global String serviceAddress = Label.CDSServiceAddress;
    
    global  list<Case> start(Database.BatchableContext bc)  {
        
        CDSWebService.ServiceUser user = CDSWebService.LogUserIn();
        credential = EncodingUtil.base64Encode(Blob.valueOf('ClaimsDistributionSystem' + ':' + user.LoginName +':' + user.SessionToken));
        System.debug('credential=>'+credential);
        
        
        list<Case> cases = [SELECT Id, CaseNumber, MFN__c, Adjuster_Name__c, Adjuster_Email__c, Adjuster_Phone__c 
                            FROM Case  WHERE PRN_Claim_Status__c!='Closed' AND  Status!='Closed'
                            AND ( Adjuster_Email__c=null OR  Adjuster_Email__c='' OR (Adjuster_Email__c='automation@preferredrepairnetwork.com' OR Adjuster_Email__c='automation@hancockclaims.com') )
                            AND mfn__c!=null AND Case_Origins__c='CDS API'  ];
        return cases;
        
    }
    
    global  void execute(Database.BatchableContext BC, list<Case>   cases) {
        if( cases.size() > 0 ) {
            
            Case cs = cases[0];
            if(   cs.MFN__c != null && cs.MFN__c.contains('-')) {
                String mfn = cs.MFN__c;
                String claimId = mfn.split('-')[0];
                String assignId = mfn.split('-')[1];
                String endPoint = serviceAddress + 'api/Accepted/'+assignId;
                HttpRequest httpReq = new HttpRequest();
                HttpResponse httpRes = new HttpResponse();
                Http http1 = new Http();
                httpReq.setMethod('GET');
                httpReq.setEndPoint(endpoint);
                
                httpReq.setHeader('Authorization' , 'Basic ' + credential);
                httpReq.setHeader('Content-Type', 'application/json');
                httpRes = http1.send(httpReq);
                System.debug('httpRes'+httpRes.getStatus());
                if(httpRes.getStatusCode() == 200) {
                    System.debug('httpRes'+httpRes.getBody());
                    String response = httpRes.getBody();
                    Map<String,Object> mapOfResponse = (Map<String,Object>)  JSON.deserializeUntyped(response);
                    String AdjName = String.valueOf( mapOfResponse.get('AdjName') );
                    String AdjEmail = String.valueOf( mapOfResponse.get('AdjEmail') );
                    String AdjPhone = String.valueOf( mapOfResponse.get('AdjPhone') );
                    cs.Adjuster_Name__c = AdjName;
                    cs.Adjuster_Email__c = AdjEmail;
                    cs.Adjuster_Phone__c = AdjPhone;
                    update cs;
                }
            }
            
        }
    }
    
    global  void finish(Database.BatchableContext BC) {
        
    }
    
}