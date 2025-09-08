@isTest(IsParallel=true)
public class UpdateDataCategoryfromKnowledgeSchTest {
    
     @TestSetup
    static void setupData(){        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__DataCategorySelection selection = TestDataFactory.createDataCategorySelectionForArticle(articles.get(0).Id,'External','Getting_Started_with_G_P');
        Knowledge__kav article = [SELECT Id,KnowledgeArticleId, PublishStatus FROM Knowledge__kav];
        KbManagement.PublishingService.publishArticle(article.KnowledgeArticleId, true);
    }

    @isTest 
    static void executeSchedulableTest(){
        Test.StartTest();      
        UpdateDataCategoryfromKnowledgeScheduler myInstance  = new UpdateDataCategoryfromKnowledgeScheduler();
        myInstance.execute(null);
        Test.StopTest();
        
        List<Data_Category_Selection_Tree__c> dataCategorySectionTreeList = [SELECT Id FROM Data_Category_Selection_Tree__c];
        system.assertEquals(1,dataCategorySectionTreeList.size());
    }
}