@isTest(IsParallel=true)
public class KnowledgeHelperTest {
  @isTest
  static void publishArticleOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;

    Knowledge__kav article1 = [
      SELECT KnowledgeArticleId, Title
      FROM Knowledge__kav
      WHERE Id = :kavID
    ];

    KnowledgeHelper kHelper = new KnowledgeHelper();

    System.Test.startTest();
    kHelper.publishArticle(article1.KnowledgeArticleId);
    System.Test.stopTest();

    List<Knowledge__kav> publishedArticles = [
      SELECT Id
      FROM Knowledge__kav
      WHERE Id = :kavID AND PublishStatus = :Enums.PublishStatus.Online.name()
    ];

    System.assertEquals(1, publishedArticles.size());
  }

  @isTest
  static void archiveArticleOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;

    Knowledge__kav article1 = [
      SELECT KnowledgeArticleId, Title
      FROM Knowledge__kav
      WHERE Id = :kavID
    ];

    KnowledgeHelper kHelper = new KnowledgeHelper();

    System.Test.startTest();
    KbManagement.PublishingService.publishArticle(
      article1.KnowledgeArticleId,
      true
    );
    kHelper.archiveArticle(article1.KnowledgeArticleId);
    System.Test.stopTest();

    List<Knowledge__kav> archivedArticles = [
      SELECT Id
      FROM Knowledge__kav
      WHERE Id = :kavID AND PublishStatus = :Enums.PublishStatus.Archived.name()
    ];

    List<Knowledge__kav> publishedArticles = [
      SELECT Id
      FROM Knowledge__kav
      WHERE Id = :kavID AND PublishStatus = :Enums.PublishStatus.Online.name()
    ];

    System.assertEquals(0, publishedArticles.size());
    System.assertEquals(1, archivedArticles.size());
  }

  @isTest
  static void getContentOk() {
    KnowledgeHelper kHelper = new KnowledgeHelper();

    System.Test.startTest();
    kHelper.getContent('fakeURL');
    System.Test.stopTest();
  }

  @isTest
  static void getArticlePublishStatusOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    KnowledgeHelper kHelper = new KnowledgeHelper();

    System.Test.startTest();
    kHelper.getArticlePublishStatus(articles.get(0));
    System.Test.stopTest();
  }
}