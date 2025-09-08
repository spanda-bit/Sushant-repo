@isTest(IsParallel=true)
public class customKnowledgePublishControllerTest {

    @TestSetup
    static void makeData(){

        // Query for an existing RecordType for the Knowledge__kav object.
        Id faqRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Knowledge__kav' AND DeveloperName = 'FAQ'].Id;
        Id prnRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Knowledge__kav' AND DeveloperName = 'Product_Release_Notes'].Id;
        
        Knowledge__kav faqArticle = new Knowledge__kav( Title = 'Test FAQ Article',
                                                        UrlName = 'Test-FAQ-Article',
                                                        RecordTypeId = faqRecordTypeId);

        insert faqArticle;

        Knowledge__kav prnArticle = new Knowledge__kav( Title = 'Test PRN Article',
                                                        UrlName = 'Test-PRN-Article',
                                                        RecordTypeId = prnRecordTypeId);

        insert prnArticle;
    }

    //Knowledge article without Knowledge Article Review and record type different to Product Release Notes and Knowledge article version 1
    @isTest
    public static void kArticleNoKARNonRelease1stVersion(){

        Knowledge__kav faqArticle = [SELECT Id FROM Knowledge__kav WHERE Title = 'Test FAQ Article'];
        String newKId = faqArticle.Id;

        test.startTest();
            //Execute customKnowledgePublishAction method
            CustomKnowledgePublishController.customKnowledgePublishAction(newKId);
        test.stopTest();

        //Validate knowledge article is online, is latest version
        Knowledge__kav testK = [SELECT Id, PublishStatus FROM Knowledge__kav WHERE Id = :newKId];

        system.assertEquals('Online', testK.PublishStatus);
    }
    
    /*Knowledge article without Knowledge Article Review and record type equals to Product Release Notes and Knowledge article version 1
    @isTest
    public static void kArticleNoKARRelease1stVersion(){
        
        test.startTest();

        //Create draft knowledge article with record type != to release notes
        Knowledge__kav newK = new Knowledge__kav();
        
        List<RecordType> recTypes = [SELECT Id FROM RecordType WHERE Name = 'Product Release Notes'];
        String recTypeId = recTypes[0].Id;

        newK.RecordTypeId = recTypeId;
        newK.Title = 'Test No KAR Release 1st Version';
        newK.UrlName = 'Test-No-KAR-Release-1st-Version';

        insert newK;
        String newKId = newK.Id;

        //Execute customKnowledgePublishAction method
        CustomKnowledgePublishController.customKnowledgePublishAction(newKId);

        //Validate knowledge article is online, is latest version
        Knowledge__kav testK = [SELECT Id, PublishStatus FROM Knowledge__kav WHERE Id = :newKId];

        system.assertEquals('Online', testK.PublishStatus);

        //Validate email notification
        Integer invocations = Limits.getEmailInvocations();

        test.stopTest();

        //system.assertEquals(1, invocations, 'An email should be sent');
        system.assert(invocations > 0, 'An email should be sent');

    }*/
    
    //Knowledge article without Knowledge Article Review and record type different to Product Release Notes
    @isTest
    public static void kArticleWithKARRelease2ndVersion(){
        
        Knowledge__kav prnArticle = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav WHERE Title = 'Test PRN Article'];

        //Creaate couple of KAR related to the draft knowledge article
        List<Knowledge_Article_Review__c> KARList = new List<Knowledge_Article_Review__c>{
            new Knowledge_Article_Review__c(Knowledge_Article__c = prnArticle.Id),
            new Knowledge_Article_Review__c(Knowledge_Article__c = prnArticle.Id)
        };

        insert KARList;

        //Publish draft article
        KbManagement.PublishingService.publishArticle(prnArticle.KnowledgeArticleId, true);

        //Create draft version from published article
        String newDraftId = KbManagement.PublishingService.editOnlineArticle(prnArticle.KnowledgeArticleId, false);

        test.startTest();
            CustomKnowledgePublishController.customKnowledgePublishAction(newDraftId);
        test.stopTest();

        //Validate knowledge article is online, is latest version and had some KAR related
        Knowledge__kav testK2 = [SELECT Id, PublishStatus FROM Knowledge__kav WHERE Id = :newDraftId];

        system.assertEquals('Online', testK2.PublishStatus);
 
        List<Knowledge_Article_Review__c> testKAR = [SELECT Id FROM Knowledge_Article_Review__c WHERE Knowledge_Article__c = :testK2.Id];
 
        system.assertEquals(2, testKAR.size());
 
        //Validate email notification
        Integer invocations = Limits.getEmailInvocations();

        //system.assertEquals(1, invocations, 'An email should be sent');
        system.assert(invocations == 0, 'An email shouldn\'t be sent');
    }
    
    //Knowledge article without Knowledge Article Review and record type different to Product Release Notes
    @isTest
    public static void kArticleNoKARNonRelease2ndVersion(){

        Knowledge__kav faqArticle = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav WHERE Title = 'Test FAQ Article'];

        //Publish draft article
        KbManagement.PublishingService.publishArticle(faqArticle.KnowledgeArticleId, true);

        //Create draft version from published article
        String newDraftId = KbManagement.PublishingService.editOnlineArticle(faqArticle.KnowledgeArticleId, false);

        test.startTest();
            CustomKnowledgePublishController.customKnowledgePublishAction(newDraftId);
        test.stopTest();

        //Validate knowledge article is online, is latest version and had some KAR related
        Knowledge__kav testK2 = [SELECT Id, PublishStatus FROM Knowledge__kav WHERE Id = :newDraftId];

        system.assertEquals('Online', testK2.PublishStatus);

    }
    
    //Created this method as part of EIA-6579.
    @IsTest
    static void publishAlreadyPublishedArticle() {
        Knowledge__kav faqArticle = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav WHERE Title = 'Test FAQ Article'];

        //Publish draft article
        KbManagement.PublishingService.publishArticle(faqArticle.KnowledgeArticleId, true);

        Test.startTest();
            try {
                CustomKnowledgePublishController.customKnowledgePublishAction(faqArticle.Id);
            }
            catch (AuraHandledException e) {
                System.debug('Got the error: '+ e.getMessage());
                System.Assert(e.getMessage().contains('Please save the draft version of the article before publishing. This error is generated from'));

                //Create draft version from published article
                String newDraftId = KbManagement.PublishingService.editOnlineArticle(faqArticle.KnowledgeArticleId, false);

                //Execute customKnowledgePublishAction method
                CustomKnowledgePublishController.customKnowledgePublishAction(newDraftId);

                //Validate knowledge article is online, is latest version
                Knowledge__kav testK2 = [SELECT Id, PublishStatus FROM Knowledge__kav WHERE Id = :newDraftId];

                system.assertEquals('Online', testK2.PublishStatus);

            }
        Test.stopTest();
    }

    //Created this method as part of EIA-6579.
    @IsTest
    static void publishKnowledgeArticleWithInvalidID() {
        
        Test.startTest();
            try {
                CustomKnowledgePublishController.customKnowledgePublishAction('RandomTextAsID');
            }
            catch (AuraHandledException e) {
                System.debug('Got the error: '+ e.getMessage());
                System.Assert(e.getMessage().contains('No Knowledge Article found with the given Id. This error is generated from'));
            }
        
        Test.stopTest();
    }
}