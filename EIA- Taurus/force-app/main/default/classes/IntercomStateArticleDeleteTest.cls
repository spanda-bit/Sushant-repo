@isTest(IsParallel=true)
public class IntercomStateArticleDeleteTest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void IntercomStateArticleDeleteTest() {
    IntercomStateArticleDelete intercomStateArticleDelete = new IntercomStateArticleDelete();

    IntercomArticleSyncDataDAOMock articleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.ArticleVersionId__c = 'Version_id';
    articleSyncData.IntercomArticleId__c = 'Article_id';

    intercomStateArticleDelete.intercomArticleSyncData = articleSyncData;
    intercomStateArticleDelete.intercomArticleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // LogHelperMock
    intercomStateArticleDelete.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateArticleDelete.operate();
    Test.stopTest();

    System.assertEquals(1, articleSyncDataDAOMock.deleteSyncDataCalls);
  }

  @isTest
  static void IntercomStateArticleDeleteConstructorTest() {
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.ArticleVersionId__c = 'Version_id';
    articleSyncData.IntercomArticleId__c = 'Article_id';

    IntercomStateArticleDelete intercomStateArticleDelete = new IntercomStateArticleDelete(articleSyncData);

    IntercomArticleSyncDataDAOMock articleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    intercomStateArticleDelete.intercomArticleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // LogHelperMock
    intercomStateArticleDelete.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateArticleDelete.operate();
    Test.stopTest();

    System.assertEquals(intercomStateArticleDelete.intercomArticleSyncData, articleSyncData);
    System.assertEquals(1, articleSyncDataDAOMock.deleteSyncDataCalls);
  }
}