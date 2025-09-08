@isTest(IsParallel=true)
private class EditPublishedKnowledgeArticleTest {
    @testSetup
    static void setup() {
        List<Knowledge__kav> articles = new List<Knowledge__kav>();
        for (Integer i = 1; i < 11; i++) {
        articles.add(new Knowledge__kav(
            Title = 'TestingArticle-'+i,
            UrlName = 'TestingArticle-'+i,
            RecordTypeId = Schema.Sobjecttype.Knowledge__kav.getRecordTypeInfosByName().get('Country').getRecordTypeId(),
            CurrencyIsoCode = 'USD'
        ));
        }
        insert articles;

        articles = getArticles();
        for (Knowledge__kav article : articles) {
            KbManagement.PublishingService.publishArticle(article.KnowledgeArticleId, true);
            System.debug('Status: '+article.ArticleNumber+': '+article.PublishStatus);
        } 
    }
    private static List<String> getArticleNumbers(){
        List<Knowledge__kav> articles = [SELECT ArticleNumber FROM Knowledge__kav];
        List<String> articleNumbers = new List<String>();
        System.debug('Article size: '+articles.size());
        for (Knowledge__kav article : articles){
            articleNumbers.add(article.ArticleNumber);
        }
        return articleNumbers;
    }
    private static List<Knowledge__kav> getArticles(){
        return [SELECT KnowledgeArticleId, PublishStatus, ArticleNumber FROM Knowledge__kav];
    }
    private static List<Knowledge__kav> getDraftArticles(){
        return [SELECT KnowledgeArticleId, PublishStatus, ArticleNumber FROM Knowledge__kav WHERE PublishStatus = 'Draft'];
    }
    @isTest 
    private static void test() {
        List<String> articleNumbers = getArticleNumbers();
        Test.startTest();
        System.debug('Starting the test');
        EditOrPublishKnowledgeArticleHandler.editPublishedArticle(articleNumbers);
        System.debug('After calling the batch class');
        
        List<Knowledge__kav> articles = getDraftArticles();
        for (Knowledge__kav article : articles) {
            System.debug('ArticleNumber: '+article.articleNumber+'Status: '+article.PublishStatus);
            System.assertEquals('Draft', article.PublishStatus);
        }
        Test.stopTest();
    }
}