@isTest(IsParallel=true)
public class IntercomStateArticleInsertTest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void IntercomStateArticleInsertTest() {
    IntercomStateArticleInsert intercomStateArticleInsert = new IntercomStateArticleInsert();

    IntercomArticleSyncDataDAOMock intercomArticleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    IntercomArticleSyncData__c syncData = new IntercomArticleSyncData__c();

    syncData.KnowledgeArticleId__c = 'ABC';
    syncData.IntercomArticleId__c = 'ABC';
    syncData.ArticleVersionId__c = 'ABC';
    intercomStateArticleInsert.intercomArticleSyncData = syncData;

    intercomStateArticleInsert.intercomArticleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      intercomArticleSyncDataDAOMock
    );

    // LogHelperMock
    intercomStateArticleInsert.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateArticleInsert.operate();
    Test.stopTest();

    System.assertEquals(1, intercomArticleSyncDataDAOMock.insertSyncDataCalls);
  }

  @isTest
  static void IntercomStateArticleInsertConstructorTest() {
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.ArticleVersionId__c = 'Version_id';
    articleSyncData.IntercomArticleId__c = 'Article_id';

    IntercomStateArticleInsert intercomStateArticleInsert = new IntercomStateArticleInsert(
      articleSyncData
    );

    IntercomArticleSyncDataDAOMock articleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    intercomStateArticleInsert.intercomArticleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // LogHelperMock
    intercomStateArticleInsert.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateArticleInsert.operate();
    Test.stopTest();

    System.assertEquals(
      intercomStateArticleInsert.intercomArticleSyncData,
      articleSyncData
    );
    System.assertEquals(1, articleSyncDataDAOMock.insertSyncDataCalls);
  }
}