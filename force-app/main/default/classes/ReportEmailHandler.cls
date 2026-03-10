global class ReportEmailHandler implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
        String emailBody = email.plainTextBody; 
        String emailSubject = email.subject;
        
        // Exit the code if the email is an Automatic response
        if(emailSubject.containsIgnoreCase('Automatic reply')){
            return result;
        }
        
        Messaging.Inboundemail.BinaryAttachment  emailAttachement = new Messaging.Inboundemail.BinaryAttachment  ();
        //Only handles one attachement for now
        for (Messaging.Inboundemail.BinaryAttachment  bAttachment : email.binaryAttachments) {
            emailAttachement = bAttachment;
        }
        
        if(!emailSubject.containsIgnoreCase('Re:')){
            //Format the body based on client's requirements
            String body = 'Attached is the report with all PRN assigned made after 8/29/2021. Which will include all hurricane Ida related assignments';
            body = body + '<br/><ul><li>Maison and FedNat use Xactanalysis<ul><li>To accept download the estimates in Xactimate to move workflow to delivered status</li><li>Use the workflow buttons in Xact to keep the file updated</li></ul></li></ul>';
            body = body + '<br/><ul><li>Southern Fidelity, Safepoint and Openly use the PRN portal<ul><li>Accept by clicking accept on the individual assignment emails OR click the link and enter the required info and click accept<ul><li>PRN portal link is included in columns AG</li></ul></li></ul></li></ul>';
            body = body + '<br/>If you have questions, please reach out to your PRN program manager listed in the report';
            //body = body + '<br/><br/>Current PRN Program Manager: Richard Marble<br/>Email: Rmarble@hancockclaims.com<br/>Phone: 800-649-7552 x719';
            body = body + '<br/><br/>Current PRN Program Manager: Kiana Marble<br/>Email: Email: kmarble@hancockclaims.com<br/>Phone: 800-649-7552 x720';
            body = body + '<br/><br/>Current PRN Program Manager: Abraham Buckner<br/>Email: Abuckner@hancockclaims.com<br/Phone: 800-649-7552 x710';
            body = body + '<br/><br/>Current PRN Program Manager: Danny Frazier<br/>Email: Dfrazier@hancockclaims.com<br/>Phone: 800-649-7552 x702';
            //body = body + '<br/><br/>Current PRN Program Manager: Mark English<br/>Email: Menglish@hancockclaims.com<br/>Phone: 800-649-7552 x705';
            body = body + '<br/><br/>Current PRN Program Manager: Mandy Martin<br/>Email: Mmartin@hancockclaims.com<br/>Phone: 800-649-7552 x722';
            body = body + '<br/><br/>Current PRN Program Manager: Samantha Hough<br/>Email: Shough@hancockclaims.com<br/>Phone: 800-649-7552 x724';
            //body = body + '<br/><br/>Current PRN Program Manager Team Lead: Andrew Welker<br/>Email: Awelker@hancockclaims.com<br/>Phone: 800-649-7552 x714';
            body = body + '<br/><br/>Current PRN Water Mitigation QA: Daryl Redmond<br/>Email: Dredmond@hancockclaims.com<br/>Phone: 800-649-7552 x728';
            
            // Define the email
            Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage(); 
            
            String attName = emailAttachement.fileName;
            // Set the paramaters to the email object
            if(emailSubject.containsIgnoreCase('WeeklyEngineeringReport')) {
                emailToSend.setSubject('Hancock Claims Consultants Weekly Engineering Report');
                DateTime todaysDate = System.now();
                String todaysDateStr = todaysDate.format('MM-dd-yyyy');
                attName = 'Weekly Engineering Report – '+todaysDateStr+'.xlsx';
            }else{
                emailToSend.setSubject(emailSubject);
            }
            emailToSend.setSenderDisplayName('customercare@hancockclaims.com');
            
            // Create the email attachment   
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName(attName);
            efa.setBody(emailAttachement.body);
            
            
            
            String[] recipientList = getRecipient(emailSubject);
            if( recipientList != null && recipientList.size()>0)
            {
                //Replace the body of the email with custom messages
                if(emailSubject.containsIgnoreCase('Openly') || emailSubject.containsIgnoreCase('Vivint')){
                    body = 'Hello,<br/><br/>Attached is your daily PRN assignment status report. Let us know if you have any questions.<br/><br/>Thanks,<br/>PRN Customer Care Team';
                } else if(emailSubject.containsIgnoreCase('Enviro-Clean')) {
                    body = 'Hello,<br/>Please find attached your summary report of all active PRN assignments. Please keep each file updated per program SLAs and reach out to the assigned PRN Program Manager with questions.';
                } else if(emailSubject.containsIgnoreCase('SFIC Invoke')) {
                    body = 'Hello,<br/>Please find a attached a summary of active direct repair assignments with PRN. Please let us know if you have any questions.';
                } else if(emailSubject.containsIgnoreCase('Southern Fidelity') || emailSubject.containsIgnoreCase('Hancock') || emailSubject.containsIgnoreCase('Neumann')) {
                    body = 'Hello,<br/>Please find attached your daily report. This report reflects all new assignments from the previous day. Please reach out to us if you have any questions. <br/>Thanks,<br/>PRN Customer Care Team.';
                } else if(emailSubject.containsIgnoreCase('BluSky')) {
                    body = 'Hello,<br/>Please find attached your weekly report. This report reflects all new assignments from the previous week. Please reach out to us if you have any questions. <br/>Thanks,<br/>PRN Customer Care Team.';
                }else if(emailSubject.containsIgnoreCase('WeeklyEngineeringReport')) {
                    body = 'Please see the attached file containing information on all pending American Integrity engineering assignments. Thanks!';
                }
                //The recipient is specified in the method getRecipient based on inbound email subject
                system.debug('recipientList>>'+recipientList);
                emailToSend.setToAddresses(recipientList);
                emailToSend.setCcAddresses(new String[] {'automation@hancockclaims.com'});
                //emailToSend.setPlainTextBody( body );
                emailToSend.setHtmlBody(body);
                // Attach file using setFileAttachments function
                emailToSend.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});
                // Sends the email
                Messaging.SendEmailResult [] r = 
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] {emailToSend});          
            }
        }
        
        return result;
    }
    
    public static String[] getRecipient(String subject)
    {
        String recipient = '';
        String[] recipientList = new List<String>();
        
        if(subject.containsIgnoreCase('Joe Taylor')){ recipientList.add('agetty@jtrestoration.com');}
        else if( subject.containsIgnoreCase('PDR SE') ) { recipientList.add('Chris.Stamm@Pauldavis.com');}
        else if( subject.containsIgnoreCase('Regency') ) { recipientList.add('mpowell@REGENCYDRT.COM');}
        else if( subject.containsIgnoreCase('VetCor') ) { recipientList.add('swalden@vetcorservices.com'); recipientList.add('jmccloud@vetcorservices.com'); recipientList.add('jwilson@teamvetcor.com');}
        else if( subject.containsIgnoreCase('ADS') ) { recipientList.add('renee@adsdry.com');}
        else if( subject.containsIgnoreCase('Kruger') ) { recipientList.add('claims@callkruger.com');  }
        else if( subject.containsIgnoreCase('Rellim') ) { recipientList.add('accounting@rellimcontracting.com'); recipientList.add('slebatard@rellimcontracting.com');}
        else if( subject.containsIgnoreCase('Cinergy') )  {  recipientList.add('cinergy@cbirestorations.com'); }
        else if( subject.containsIgnoreCase('Rytech') ) {  recipientList.add('ccrouch@rytechinc.com');  }
        else if( subject.containsIgnoreCase('Pecker H') )  { recipientList.add('peckerheadstree@gmail.com');   }
        else if( subject.containsIgnoreCase('Tree Pro') )  { recipientList.add('flynnstreepros@gmail.com');   }
        else if( subject.containsIgnoreCase('Superior') ) { recipientList.add('kenny@superiordryout.com');   }
        else if( subject.containsIgnoreCase('Tarpers') ) {  recipientList.add('slofvers@tarpers.com');     }
        else if( subject.containsIgnoreCase('National') ) { recipientList.add('wecare@nationalinsurancehousing.com');   }
        else if( subject.containsIgnoreCase('Timber Warriors') )  { recipientList.add('djrunyon@timberwarriors.com');   }
        else if( subject.containsIgnoreCase('Good2Go')){ recipientList.add('merle@g2groofing.com'); recipientList.add('steve@g2groofing.com'); }
        else if( subject.containsIgnoreCase('Restore Now') ) { recipientList.add('noliveira@restorenow.com');  }
        else if( subject.containsIgnoreCase('Homelink Corp') )  { recipientList.add('hotel@homelinkcorp.com');   }
        else if( subject.containsIgnoreCase('PuroClean') )  {   recipientList.add('dbarros@puroclean.com');   }
        else if( subject.containsIgnoreCase('DKI') )  { recipientList.add('claims@dreyersdki.com');   }
        else if( subject.containsIgnoreCase('Meeks') )  { recipientList.add('cyndy@meeksconstructioninc.com');   }
        else if( subject.containsIgnoreCase('Steamatic') )  { recipientList.add('slougmani@steamatic.com');   }
        else if( subject.containsIgnoreCase('Openly Daily') )  { recipientList.add('dean.auble@openly.com'); recipientList.add('kevin.steffy@openly.com');recipientList.add('april.freeman@openly.com'); recipientList.add('kevin.guidry@openly.com');}
        else if( subject.containsIgnoreCase('ATI') )  { recipientList.add('michael.coleman@atirestoration.com'); recipientList.add('jennifer.sacino@atirestoration.com'); recipientList.add('islisa.kennedy@atirestoration.com');}
        else if( subject.containsIgnoreCase('ACR Commercial') )  { recipientList.add('ryan.m@acrroofing.live');   }
        else if( subject.containsIgnoreCase('Neumann') )  { recipientList.add('mailbox@nfoc.net');   }
        else if( subject.containsIgnoreCase('Enviro-Clean') ) { recipientList.add('jody@ecsgulfsouth.com'); recipientList.add('marty@ecsgulfsouth.com');  }
        else if( subject.containsIgnoreCase('SFIC Invoke')) { recipientList.add('marvidson@pmains.com'); recipientList.add('kgeorge@pmains.com'); recipientList.add('lbailey@pmains.com'); recipientList.add('nipsale@pmains.com'); recipientList.add('Dknox@pmains.com'); recipientList.add('tratliff@pmains.com'); }
        else if( subject.containsIgnoreCase('Southern Fidelity')) { recipientList.add('tgunderson@pmains.com'); recipientList.add('ahoward@pmains.com'); recipientList.add('dschmalfuss@pmains.com'); recipientList.add('jlangley@pmains.com');}   
        else if( subject.containsIgnoreCase('Hancock')){ recipientList.add('claims@hancockclaims.com'); recipientList.add('cchapman@hancockclaims.com'); recipientList.add('cvielhaber@hancockclaims.com'); recipientList.add('Businessreporting@hancockclaims.com');}
        else if( subject.containsIgnoreCase('BluSky')){ recipientList.add('Chris.Sechrest@goblusky.com');}
        else if( subject.containsIgnoreCase('Vivint')){ recipientList.add('carson.evans@vivint.com'); recipientList.add('amanda.lofvers@vivint.com');}
        //else if( subject.containsIgnoreCase('DevClarify')){ recipientList.add('mbayaa@devclarify.com'); recipientList.add('wsafieh@devclarify.com');} //Testing mailbox
        else if( subject.containsIgnoreCase('WeeklyEngineeringReport')){recipientList.add('jvanderbilt@aiiflorida.com');recipientList.add('dnipper@aiiflorida.com');recipientList.add('proberts@aiiflorida.com');recipientList.add('ccowell@aiiflorida.com');recipientList.add('gjackson@aiiflorida.com');recipientList.add('mcollins@aiiflorida.com');recipientList.add('qdavison@aiiflorida.com');recipientList.add('rvanhorn@aiiflorida.com');recipientList.add('ymorell@aiiflorida.com');recipientList.add('JHarvey@aiiflorida.com');recipientList.add('ggahrman@aiiflorida.com');recipientList.add('jbenoit@aiiflorida.com');recipientList.add('aviolandi@aiiflorida.com');recipientList.add('zgufford@aiiflorida.com');recipientList.add('NWalack@aiiflorida.com');recipientList.add('dbrembs@aiiflorida.com');recipientList.add('jarnett@aiiflorida.com');recipientList.add('kmanrique@aiiflorida.com');recipientList.add('lzalansky@aiiflorida.com');recipientList.add('cbankes@aiiflorida.com');recipientList.add('tbrydon@aiiflorida.com');recipientList.add('striplett@aiiflorida.com');recipientList.add('aslater@aiiflorida.com');recipientList.add('blynch@aiiflorida.com');recipientList.add('jgulledge@aiiflorida.com');recipientList.add('pwarren@aiiflorida.com');recipientList.add('mbrumbaugh@aiiflorida.com');recipientList.add('CdeGourville@aiiflorida.com');recipientList.add('lrambach@aiiflorida.com');recipientList.add('lthomas@aiiflorida.com');recipientList.add('TLSmith@aiiflorida.com');recipientList.add('thunter@aiiflorida.com');recipientList.add('rbutler@aiiflorida.com');recipientList.add('bdaley@aiiflorida.com');recipientList.add('mkaplan@aiiflorida.com');recipientList.add('bfulmer@aiiflorida.com');recipientList.add('cmaggio@aiiflorida.com');recipientList.add('dbeattie@aiiflorida.com');recipientList.add('ehastings@aiiflorida.com');recipientList.add('mmadias@aiiflorida.com');recipientList.add('mewers@aiiflorida.com');recipientList.add('nfoster@aiiflorida.com');recipientList.add('tbrean@aiiflorida.com');recipientList.add('WDennis@aiiflorida.com');recipientList.add('bstangle@aiiflorida.com');recipientList.add('jhardin@aiiflorida.com');recipientList.add('swoodard@aiiflorida.com');recipientList.add('rsanchez@aiiflorida.com');recipientList.add('aphillips@aiiflorida.com');}
        return recipientList;
    }
}