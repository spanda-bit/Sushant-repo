@isTest(IsParallel=true)
public with sharing class KnowledgeCommunityHelperTest {
    
     @TestSetUp
    static void setUp(){
        //Insert List of Knowledge__kav Object
        List<Knowledge__kav> knowledgeRecs = TestDataFactory.createArticleVersions(6); 
        
        //Insert List of TopicAssignment Object
        List<TopicAssignment> topicAssignmentRecs = TestDataFactory.createTopicForArticle(knowledgeRecs[0].Id,1); 
        
        //Insert knowledgeCategoryDescription__c Object
        knowledgeCategoryDescription__c ktd = new knowledgeCategoryDescription__c(name = 'Internal',description__c ='Test Description');
        insert ktd;        
    }
    
    @isTest
    static void getDataCategoriesLabelInternalTest(){        
        Test.startTest();
        String catLabelInternal = KnowledgeCommunityHelper.getDataCategoriesLabel('Internal');  
        Test.stopTest();
        System.assertEquals(catLabelInternal, 'Internal');
    }
    
    @isTest
    static void getDataCategoriesLabelExternalTest(){        
        Test.startTest();
        String catLabelExternal = KnowledgeCommunityHelper.getDataCategoriesLabel('External');  
        Test.stopTest();
        System.assertEquals(catLabelExternal, 'External');
    }
    
    @isTest
    static void getDataCategoriesLabelBlankTest(){        
        Test.startTest();
        String catLabelBlank = KnowledgeCommunityHelper.getDataCategoriesLabel('');  
        Test.stopTest();
        System.assertEquals(catLabelBlank, '');
    }
    
    @isTest
    static void getAllSubcategoryNamesTest(){        
        Test.startTest();
        List<String> subCatList = KnowledgeCommunityHelper.getAllSubcategoryNames('Internal');  
        Test.stopTest();
        System.Assert.isTrue(subCatList.size() > 0);
    }
    
    @isTest
    static void getAllSubcategoryDataTest(){   
        List<KnowledgeCommunityHelper.dataCategoryinternalObj> dataCatLst = new List<KnowledgeCommunityHelper.dataCategoryinternalObj>();
        Test.startTest();
        dataCatLst = KnowledgeCommunityHelper.getAllSubcategoryData('External');  
        Test.stopTest();
        System.Assert.isTrue(dataCatLst.size() > 0);
    }
    
    @isTest
    static void knowledgeArticlesByActiveTest(){          
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        for(Knowledge__kav knowledgeArticle : knowledgeRecs){
            KbManagement.PublishingService.publishArticle(knowledgeArticle.KnowledgeArticleId, true);
        }
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.knowledgeArticlesByActive();  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 5);
    }
    
    @isTest
    static void knowledgeArticlesByRecentTest(){          
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        for(Knowledge__kav knowledgeArticle : knowledgeRecs){
            KbManagement.PublishingService.publishArticle(knowledgeArticle.KnowledgeArticleId, true);
        }
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.knowledgeArticlesByRecent();  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 5);
    }
    
    @isTest
    static void findKnowledgeArticlesInCategoryTest(){          
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        for(Knowledge__kav knowledgeArticle : knowledgeRecs){
            KbManagement.PublishingService.publishArticle(knowledgeArticle.KnowledgeArticleId, true);
        }
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.findKnowledgeArticlesInCategory('','');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 6);
    }
    
    @isTest
    static void findKnowledgeArticlesTest(){           
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        for(Knowledge__kav knowledgeArticle : knowledgeRecs){
            KbManagement.PublishingService.publishArticle(knowledgeArticle.KnowledgeArticleId, true);
        }
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.findKnowledgeArticles('Unit Test Topic 0');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 1);
    }
    
    @isTest
    static void findknowledgeThroughTopicTest(){           
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        for(Knowledge__kav knowledgeArticle : knowledgeRecs){
            KbManagement.PublishingService.publishArticle(knowledgeArticle.KnowledgeArticleId, true);
        }
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.findknowledgeThroughTopic('Unit Test Topic 0');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 1);
    }
    
    @isTest
    static void getKnowledgeCategoryDescriptionTest(){           
        
        Test.startTest();
        String knowledgeDes = KnowledgeCommunityHelper.getKnowledgeCategoryDescription('Internal');  
        Test.stopTest();
        System.assertEquals(knowledgeDes, 'Test Description');
    }
    
    @isTest
    static void KnowledgeArticlesByCategoryNullTest(){      
       
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.KnowledgeArticlesByCategory('');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 0);
    }
     
    @isTest
    static void KnowledgeArticlesByCategoryInternalTest(){      
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        TestDataFactory.createDataCategorySelectionForArticle(knowledgeRecs[0].Id,'Internal','Internal');
        KbManagement.PublishingService.publishArticle(knowledgeRecs[0].KnowledgeArticleId, true);
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.KnowledgeArticlesByCategory('Internal');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 1);
    }
    
    @isTest
    static void KnowledgeArticlesByCategoryExternalTest(){      
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];        
        TestDataFactory.createDataCategorySelectionForArticle(knowledgeRecs[0].Id,'External','External');
        KbManagement.PublishingService.publishArticle(knowledgeRecs[0].KnowledgeArticleId, true);
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.KnowledgeArticlesByCategory('External');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 1);
    }
    
    @isTest
    static void KnowledgeArticlesByCategorySearchTest(){           
        List<Knowledge__kav> knowledgeRecs =[select id, title, summary, PublishStatus,KnowledgeArticleId from Knowledge__kav];
        TestDataFactory.createDataCategorySelectionForArticle(knowledgeRecs[0].Id,'Internal','Internal');
        KbManagement.PublishingService.publishArticle(knowledgeRecs[0].KnowledgeArticleId, true);
        Test.startTest();
        List<knowledgeArticleVersion> knowledgeArtList = KnowledgeCommunityHelper.KnowledgeArticlesByCategorySearch('Internal', 'Unit Test Topic 0');  
        Test.stopTest();
        System.assertEquals(knowledgeArtList.size(), 1);
    }
    
    @isTest
    static void getDevNameTest(){   
        Test.startTest();
        List<string> devName = KnowledgeCommunityHelper.getDevName('Internal');  
        Test.stopTest();
        System.assert(devName.size() > 0);
    }
    
    @isTest
    static void getCustomSettingsSuccessTest(){
        //Insert KB_Quick_Links__c Custom Setting Object
        KB_Quick_Links__c kbQuickLink = new KB_Quick_Links__c(Name ='test',Title__c ='Test Title', Account_Id_For_URL__c ='Test Url');
        insert kbQuickLink;
        
        Test.startTest();
        List<KB_Quick_Links__c> kbQuickLinks = KnowledgeCommunityHelper.getCustomSettings();
        Test.stopTest();
        System.assertEquals(kbQuickLinks.size(), 1);
    }
    
    @isTest
    static void getCustomSettingsNullTest(){        
        Test.startTest();
        List<KB_Quick_Links__c> kbQuickLinks = KnowledgeCommunityHelper.getCustomSettings();
        Test.stopTest();
        System.assertEquals(kbQuickLinks, null);
    }      
}