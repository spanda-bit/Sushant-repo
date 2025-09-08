@isTest(IsParallel=true)
public class IntercomStateArticleUpdateTest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void IntercomStateArticleUpdateTest() {
    IntercomStateArticleUpdate intercomStateArticleUpdate = new IntercomStateArticleUpdate();

    IntercomArticleSyncDataDAOMock intercomArticleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    IntercomArticleSyncData__c syncData = new IntercomArticleSyncData__c();

    syncData.KnowledgeArticleId__c = 'ABC';
    syncData.IntercomArticleId__c = 'ABC';
    syncData.ArticleVersionId__c = 'ABC';
    intercomStateArticleUpdate.intercomArticleSyncData = syncData;

    intercomStateArticleUpdate.intercomArticleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      intercomArticleSyncDataDAOMock
    );

    // LogHelperMock
    intercomStateArticleUpdate.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateArticleUpdate.operate();
    Test.stopTest();

    System.assertEquals(1, intercomArticleSyncDataDAOMock.updateSyncDataCalls);
  }

  @isTest
  static void IntercomStateArticleUpdateConstructorTest() {
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.ArticleVersionId__c = 'Version_id';
    articleSyncData.IntercomArticleId__c = 'Article_id';

    IntercomStateArticleUpdate intercomStateArticleUpdate = new IntercomStateArticleUpdate(
      articleSyncData
    );

    IntercomArticleSyncDataDAOMock articleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    intercomStateArticleUpdate.intercomArticleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
      IntercomArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // LogHelperMock
    intercomStateArticleUpdate.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateArticleUpdate.operate();
    Test.stopTest();

    System.assertEquals(
      intercomStateArticleUpdate.intercomArticleSyncData,
      articleSyncData
    );
    System.assertEquals(1, articleSyncDataDAOMock.updateSyncDataCalls);
  }
}