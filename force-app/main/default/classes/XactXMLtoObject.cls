/* 
An utility class to parse XML and create the equivalent JSON
@author - Naval Sharma
*/
public class XactXMLtoObject {
    
    // To find the root element so that we can enclose it in the curly braces 
    public static String rootElementName; 
    
    /* Method which is parsing the XML content into JSON 
* @param xml : XML String 
* return     : JSON String
*/
    
    public static XactAssignmentWrapper xmlToJson(String xml) {
        
        // Load the xml in the document
        Dom.Document doc = new Dom.Document();
        xml = xml.replaceAll('\'', '"');
        xml = xml.replaceAll('\r\n', '');
        if(xml.contains('<?xml version="1.0" encoding="UTF-8" ?>') )
        {
            xml = '<?xml version="1.0" encoding="UTF-8" ?>'+xml.substringAfterLast('<?xml version="1.0" encoding="UTF-8" ?>');
        }
        else if(xml.contains('<?xml version="1.0" encoding="utf-8" ?>') )
        {
            xml = '<?xml version="1.0" encoding="utf-8" ?>'+xml.substringAfterLast('<?xml version="1.0" encoding="utf-8" ?>');
        }
        else if(xml.contains('<?xml version="1.0" encoding="UTF-8"?>') )
        {
            xml = '<?xml version="1.0" encoding="UTF-8"?>'+xml.substringAfterLast('<?xml version="1.0" encoding="UTF-8"?>');
        }
        else if(xml.contains('<?xml version="1.0" encoding="utf-8"?>') )
        {
            xml = '<?xml version="1.0" encoding="utf-8"?>'+xml.substringAfterLast('<?xml version="1.0" encoding="utf-8"?>');
        }
        if(xml.containsIgnoreCase('----MIME_boundary--') )
        {
            xml = xml.removeEnd('----MIME_boundary--');
        }
        
        doc.load(xml);
        Dom.XMLNode root = doc.getRootElement();
        XactAssignmentWrapper  assign = new XactAssignmentWrapper();
        
        for (Dom.XmlNode node : doc.getRootElement().getChildElements()) {
            String nodeName =  node.getName();
            System.debug('nodeName='+nodeName);
            if( nodeName == 'XACTNET_INFO')
            {
                assign.assignmentType = node.getAttributeValue('assignmentType', '');
                assign.carrierId = node.getAttributeValue('carrierId', '');
                assign.createdByEdi = node.getAttributeValue('createdByEdi', '');
                assign.emergency = node.getAttributeValue('emergency', '');
                assign.profileCode = node.getAttributeValue('profileCode', '');
                assign.recipientsXM8UserId = node.getAttribute('recipientsXM8UserId', '');
                assign.recipientsXNAddress = node.getAttributeValue('recipientsXNAddress', '');
                assign.senderId = node.getAttributeValue('senderId', '');
                assign.sendersXNAddress = node.getAttributeValue('sendersXNAddress', '');
                assign.transactionId = node.getAttributeValue('transactionId', '');
                assign.claimjobtype = node.getAttributeValue('rotationTrade', '');
                for (Dom.XmlNode child : node.getChildElements())
                {
                    String childName =  child.getName();
                    if( childName == 'CONTROL_POINTS')
                    {
                        for (Dom.XmlNode controlPoint: child.getChildElements())
                        {
                            String controlPointName =  controlPoint.getName();
                            if( controlPointName == 'CONTROL_POINT')
                            {
                                String claimStatus = controlPoint.getAttributeValue('type', '');
                                assign.claimStatus = claimStatus;
                                String stamp = controlPoint.getAttributeValue('stamp', '');
                                if(stamp!= null)
                                {
                                    stamp = stamp.replace('T', ' ');
                                assign.stamp = stamp;
                                }
                            }
                            
                        }
                    }
                }
            }
            if( nodeName == 'ADM')
            {
                assign.dateOfLoss = node.getAttributeValue('dateOfLoss', '');
                assign.dateReceived = node.getAttributeValue('dateReceived', '');
                for (Dom.XmlNode child : node.getChildElements())
                {
                    String childName =  child.getName();
                    if( childName == 'COVERAGE_LOSS')
                    {
                        assign.claimNumber = child.getAttributeValue('claimNumber', '');
                        assign.isCommercial = child.getAttributeValue('isCommercial', '');
                        assign.policyNumber = child.getAttributeValue('policyNumber', '');
                        assign.catcode = child.getAttributeValue('catastrophe', '');
                        for (Dom.XmlNode child2 : child.getChildElements())
                        {
                            String childName2 =  child2.getName();
                            if(childName2 == 'COVERAGES' )
                            {
                                for (Dom.XmlNode coverage : child2.getChildElements())
                                {
                                    String coverageName =  coverage.getName();
                                    if(coverageName == 'COVERAGE' )
                                    {
                                        assign.covName = coverage.getAttributeValue('covName', '');
                                        assign.deductible = coverage.getAttributeValue('deductible', '');
                                        assign.policyLimit = coverage.getAttributeValue('policyLimit', '');
                                    }
                                }
                            }
                            if(childName2 == 'TOL')
                            {
                                assign.code = child2.getAttributeValue('code', '');
                            }
                            
                            
                        }
                        
                        
                        
                        
                        
                    }
                }
            }
            if( nodeName == 'CLAIM_INFO')
            {
                
                for (Dom.XmlNode childs : node.getChildElements())
                {
                    String childsName =  childs.getName();
                    if( childsName == 'ADMIN_INFO')
                    {
                        for (Dom.XmlNode child : childs.getChildElements())
                        {
                            String childName =  child.getName();
                            if( childName == 'INSURANCE_CLIENT')
                            {
                                for (Dom.XmlNode child2 : child.getChildElements())
                                {
                                    String childName2 =  child2.getName();
                                    if( childName2 == 'ADDRESSES')
                                    {
                                        for (Dom.XmlNode child3 : child2.getChildElements())
                                        {
                                            String childName3 =  child3.getName();
                                            if( childName3 == 'ADDRESS')
                                            {
                                                assign.contractorCity = child3.getAttributeValue('city', '');
                                                assign.contractorcountry = child3.getAttributeValue('country', '');
                                                assign.contractorpostal = child3.getAttributeValue('postal', '');
                                                assign.contractortype = child3.getAttributeValue('type', '');
                                            }
                                        }
                                        System.debug('childName2'+child2);
                                    }
                                    if( childName2 == 'CONTACTMETHODS')
                                    {
                                        for (Dom.XmlNode child3 : child2.getChildElements())
                                        {
                                            String childName3 =  child3.getName();
                                            if( childName3 == 'EMAIL')
                                            {
                                                assign.contractorEmail = child3.getAttributeValue('address', '');
                                            }
                                             if( childName3 == 'PHONE')
                                            {
                                                assign.contractorPhone = child3.getAttributeValue('number', '');
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                
                System.debug('admin_info'+node.getChildElements());
                
                
                
            }
            if( nodeName == 'CONTACTS')
            {
                for (Dom.XmlNode childs : node.getChildElements())
                {
                    String childsName =  childs.getName();
                    if( childsName == 'CONTACT')
                    {
                        String conType =  childs.getAttributeValue('type', '');
                        if(conType == 'Client')
                        {
                            assign.policyHolderOwnerName = childs.getAttributeValue('name', '');
                            for (Dom.XmlNode child1 : childs.getChildElements())
                            {
                                String childName1 =  child1.getName();
                                if(childName1 == 'ADDRESSES')
                                {
                                    for (Dom.XmlNode child2: child1.getChildElements())
                                    {
                                        String childName2 =  child2.getName();
                                        if(childName2 == 'ADDRESS')
                                        {
                                          String addressType =   child2.getAttributeValue('type', '');
                                            if(addressType == 'Home')
                                            {
                                               assign.policyHoldercity = child2.getAttributeValue('city', '');
                                               assign.policyHoldercountry = child2.getAttributeValue('country', '');
                                               assign.policyHolderpostal = child2.getAttributeValue('postal', '');
                                               assign.policyHolderstate = child2.getAttributeValue('state', '');
                                               assign.policyHolderstreet = child2.getAttributeValue('street', '');
                                            }
                                            else if( addressType == 'Property' )
                                            {
                                               assign.loss_addresscity = child2.getAttributeValue('city', '');
                                               assign.loss_addresscountry = child2.getAttributeValue('country', '');
                                               assign.loss_addresspostal = child2.getAttributeValue('postal', '');
                                               assign.loss_addressstate = child2.getAttributeValue('state', '');
                                               assign.loss_addressstreet = child2.getAttributeValue('street', '');
                                                
                                            }
                                            
                                            
                                        }                                        
                                    }
                                    
                                    
                                }
                                else if(childName1 == 'CONTACTMETHODS')
                                {
                                     for (Dom.XmlNode child2: child1.getChildElements())
                                     {
                                         String childName2 =  child2.getName();
                                        if(childName2 == 'PHONE')
                                        {
                                          String phoneType =   child2.getAttributeValue('type', '');
                                            if(phoneType.equalsIgnoreCase('Home'))
                                            {
                                                assign.policyHolderPhone = child2.getAttributeValue('number', '');
                                            }
                                            else if(phoneType.equalsIgnoreCase('Business'))
                                            {
                                                assign.policyHolderBusinessPhone = child2.getAttributeValue('number', '');
                                            }
                                            else if(phoneType.equalsIgnoreCase('Cell'))
                                            { 
                                                assign.policyHolderCellPhone = child2.getAttributeValue('number', '');
                                            }
                                            else if(phoneType.equalsIgnoreCase('Other'))
                                            {
                                                assign.policyHolderOtherPhone = child2.getAttributeValue('number', '');
                                            }
                                            
                                        }
                                         if(childName2 == 'EMAIL')
                                        {
                                          
                                          assign.policyHolderEmail = child2.getAttributeValue('address', '');
                                           
                                        }
                                     }
                                }
                            }
                        }
                        else if(conType == 'ClaimRep')
                        {
                            assign.adjusterName = childs.getAttributeValue('name', '');
                        }
                    }
                }
            }
            if( nodeName == 'PARAMS')
            {
                assign.priceList = node.getAttributeValue('priceList', '');
            }
            if( nodeName == 'PROJECT_INFO')
            {
                for (Dom.XmlNode child : node.getChildElements())
                {
                    String childName =  child.getName();
                    if( childName == 'NOTES')
                    {
                        assign.notes = child.getText();
                    }
                }
            }
            
            
        }
        
        return assign;
    }
    
   
    
}