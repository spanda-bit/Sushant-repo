@isTest(IsParallel=true)
public class ArticleVersionDAOTest {
    @isTest
    static void findArticleVersionByIdOk() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        
        ArticleVersionDAO dao = new ArticleVersionDAO();
        Knowledge__kav articleVersion = dao.findArticleVersionById(
            articles.get(0).Id
        );
        
        System.assertNotEquals(null, articleVersion);
        System.assertEquals('Article 0', articleVersion.Title);
    }
    
    @isTest
    static void findArticleVersionByUrlOk() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        
        Id kavID = articles.get(0).Id;
        Knowledge__kav article = [
            SELECT KnowledgeArticleId, Title
            FROM Knowledge__kav
            WHERE Id = :kavID
        ];
        
        KbManagement.PublishingService.publishArticle(
            article.KnowledgeArticleId,
            true
        );
        
        ArticleVersionDAO dao = new ArticleVersionDAO();
        Knowledge__kav articleVersion = dao.findArticleVersionByUrl(
            articles.get(0).UrlName
        );
        
        System.assertNotEquals(null, articleVersion);
        System.assertEquals(
            article.KnowledgeArticleId,
            articleVersion.KnowledgeArticleId
        );
    }
    
    @isTest
    static void findArticleVersionByUrlNotExists() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Id kavID = articles.get(0).Id;
        
        ArticleVersionDAO dao = new ArticleVersionDAO();
        Knowledge__kav articleVersion = dao.findArticleVersionByUrl(
            articles.get(0).UrlName
        );
        
        System.assertEquals(null, articleVersion);
    }
    
    @isTest
    static void getArticlesOk() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(4);
        
        List<String> ids = new List<String>();
        for (Knowledge__kav article : articles) {
            ids.add(article.Id);
        }
        
        Id kavID = articles.get(0).Id;
        Knowledge__kav article = [
            SELECT KnowledgeArticleId, Title
            FROM Knowledge__kav
            WHERE Id = :kavID
        ];
        
        ArticleVersionDAO dao = new ArticleVersionDAO();
        List<Knowledge__kav> retrievedArticles = ArticleVersionDAO.getArticles(ids);
        
        System.assertEquals(4, retrievedArticles.size());
    }
    
    @isTest
    static void existsDraftVersionOfArticleTrue() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        
        Id kavID = articles.get(0).Id;
        Knowledge__kav article = [
            SELECT KnowledgeArticleId, Title
            FROM Knowledge__kav
            WHERE Id = :kavID
        ];
        
        ArticleVersionDAO dao = new ArticleVersionDAO();
        Boolean exists = dao.existsDraftVersionOfArticle(
            article.KnowledgeArticleId
        );
        
        System.assertEquals(true, exists);
    }
    
    @isTest
    static void existsDraftVersionOfArticleFalse() {
        ArticleVersionDAO dao = new ArticleVersionDAO();
        Boolean exists = dao.existsDraftVersionOfArticle('ka05Y000001nff4QAA');
        
        System.assertEquals(false, exists);
    }
    
    @isTest
    static void getArticleRecordTypeNameTest() {
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleRec = articles[0];
        articleRec.RecordTypeId = Schema.sObjectType.Knowledge__kav.getRecordTypeInfosByName().get('Solution/How-to').getRecordTypeId();
        update articleRec;
        Test.startTest();
        ArticleVersionDAO dao = new ArticleVersionDAO();
        String articleRecordType = dao.getArticleRecordTypeName(articleRec);
        Test.stopTest();
        System.assertNotEquals(null, articleRecordType);
    }
}