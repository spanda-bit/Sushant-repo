public with sharing class customKnowledgePublishController {
    
    @AuraEnabled
    public static void customKnowledgePublishAction(String kId){
        //EIA-6579: added a check to ensure when no record is fetched error is displayed properly.
        Knowledge__kav kRec;
        //Query for the KA knowledgearticleid
        Knowledge__kav[] kRecords = [SELECT Id, KnowledgeArticleId, RecordType.Name, PublishStatus FROM Knowledge__kav WHERE Id= :kId];

        //EIA-6579: Check if kRec has value or not
        if(kRecords.size() == 0){
            System.debug('No Knowledge Article found with the given Id: '+kRec);
            String errorMsg = 'No Knowledge Article found with the given Id. This error is generated from \'customKnowledgePublishController\' Apex Class. Please contact System Admin.';
            
            //Create AuraHandledException to throw custom message. This is a design quirk of AuraHandledException and that's why we need to set the Message explicitly. This would allow us to check the error msg in Apex Test class.
            AuraHandledException e = new AuraHandledException(errorMsg);
            e.setMessage(errorMsg);
            //Throw the Exception
            throw e;
        }
        kRec = kRecords[0];
        
        //EIA-6579: Check if the records status is not Draft then throw Aura-Enabled error. Only Draft articles can be published. Added as part of EIA-6579.
        if (kRec.PublishStatus != 'Draft') {
            System.debug('The current record status is not Draft. Record Id: '+kRec.Id+' Status: '+kRec.PublishStatus);
            String errorMsg = 'Please save the draft version of the article before publishing. This error is generated from \'customKnowledgePublishController\' Apex Class.';
            
            //Create AuraHandledException to throw custom message. This is a design quirk of AuraHandledException and that's why we need to set the Message explicitly. This would allow us to check the error msg in Apex Test class.
            AuraHandledException e = new AuraHandledException(errorMsg);
            e.setMessage(errorMsg);
            
            //Throw the Exception
            throw e;
        }
        //Publish new KA version
        KbManagement.PublishingService.publishArticle(kRec.KnowledgeArticleId, true);
        
        //Query for latest KA archived version
        List<KnowledgeArticleVersion> oldKRecs = [SELECT Id, VersionNumber
                                                  FROM KnowledgeArticleVersion
                                                  WHERE PublishStatus='Archived'
                                                  AND IsLatestVersion=false
                                                  AND KnowledgeArticleId= :kRec.KnowledgeArticleId
                                                  ORDER BY VersionNumber DESC];
        
        //Query for KAR records related to latest archived version
        if(oldKRecs.size() > 0){
            List<Knowledge_Article_Review__c> relatedKAR = [SELECT Id, Knowledge_Article__c
                                                            FROM Knowledge_Article_Review__c
                                                            WHERE Knowledge_Article__c = :oldKRecs[0].Id];
            
            
            //Update KAR records to be related to the KA newest published version
            if(relatedKAR.size() > 0){
                for(Knowledge_Article_Review__c kar : relatedKAR){
                    kar.Knowledge_Article__c = kId;
                }
                
                update relatedKAR;
            }
            
        }
        
        /*If the Knowledge record type = Release Notes send an email notification to every active salesforce user
        else if(kRec.RecordType.Name == 'Product Release Notes'){
            mailToAddresses(kId);
        }*/
    }

    /*private static void mailToAddresses(String kId){
        
        /*List<User> usrList = [SELECT Id, Name, Username, Email
                              FROM User
                              WHERE Email like '%globalization-partners.com%'
                              AND (NOT Username like '%integration%')
                              AND IsActive = true];
        List<User> usrList = [SELECT Id, Name, Username, Email
                              FROM User
                              WHERE Email like '%globalization-partners.com%'
                              AND (NOT Email like '%invalid%')
                              AND (NOT Email like '%noreply%')
                              AND (NOT Username like '%integration%')
                              AND IsActive = true];
        
        List<String> usrEmail = new List<String>();
        Integer counter = 0;

        for(User u : usrList){
            if(u.Email != null){
                usrEmail.add(u.Email);
                counter++;
                if(counter==95){
                    emailHandler(usrEmail, kId);
                    counter=0;
                    usrEmail = new List<String>();
                }
            }
        }
        
        if(counter>0){
            emailHandler(usrEmail, kId);
            counter=0;
            usrEmail = new List<String>();
        }
        
    }

    private static void emailHandler(List<String> usrEmail, String kId){
        try{
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            mail.setSenderDisplayName('Salesforce Support');
            
            mail.setReplyTo('no-reply@globalization-partners.com');
            
            mail.setSubject('Knowledge Article - Published');
            
            mail.setUseSignature(false);
            
            mail.setBccSender(false);
            
            mail.setSaveAsActivity(false);
            
            String htmlBody = '<p>Hi Dream Team,<br/>'+
                'A new Product Release Article has been published in Salesforce. Click the link to see the article page - <a href="'+URL.getSalesforceBaseUrl().toExternalForm()+'/lightning/r/Knowledge__kav/'+kId+'/view">Link</a> <br/><br/><br/>'+
                'Thank you!.</p>';
            
            mail.setHtmlBody(htmlBody);
            
            //String[] toAddresses = new String[] {'salesforce@globalization-partners.com'};
            
            mail.setToAddresses(usrEmail);
            
            Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {mail};
                
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            
            if (results[0].success){
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: ' + results[0].errors[0].message);
            }
        }
        catch(Exception e){
            system.debug('Exception: '+e.getMessage());
        }
    }*/
}