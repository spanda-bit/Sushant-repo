@isTest(IsParallel=true)
public class UpdateDataCategoryfromKnowledgeBatchTest {
    
    @TestSetup
    static void setupData(){        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(2);
        Knowledge__DataCategorySelection selection = TestDataFactory.createDataCategorySelectionForArticle(articles.get(0).Id,'External','Getting_Started_with_G_P');
        Knowledge__DataCategorySelection selection1 = TestDataFactory.createDataCategorySelectionForArticle(articles.get(1).Id,'External','Welcome_to_G_P');
    }

    @isTest 
    static void executeBatchTest(){
        List<Knowledge__kav> articles = new List<Knowledge__kav>();
        for(Knowledge__kav article : [SELECT Id,KnowledgeArticleId, PublishStatus FROM Knowledge__kav]){
            KbManagement.PublishingService.publishArticle(article.KnowledgeArticleId, true); 
        }
        
        Test.StartTest();
        String query = 'SELECT Id,KnowledgeArticleId FROM Knowledge__kav WHERE PublishStatus = \'online\'';
        UpdateDataCategoryfromKnowledgeBatch batch = new UpdateDataCategoryfromKnowledgeBatch(query);
        Database.executeBatch(batch);
        Test.StopTest();
        
        List<Data_Category_Selection_Tree__c> dataCategorySectionTreeList = [SELECT Id FROM Data_Category_Selection_Tree__c];
        system.assertEquals(2,dataCategorySectionTreeList.size());
    }
}