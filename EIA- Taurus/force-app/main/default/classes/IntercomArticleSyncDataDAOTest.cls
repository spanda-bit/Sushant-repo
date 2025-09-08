@isTest(IsParallel=true)
public class IntercomArticleSyncDataDAOTest {
  @isTest
  static void getSyncedArticlesOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Knowledge__kav article = articles.get(0);

    TestDataFactory.createIntercomArticleSyncData(
      article,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'testSectionID'
    );
    TestDataFactory.createIntercomArticleSyncData(
      article,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      true,
      'testSectionID'
    );
    TestDataFactory.createIntercomArticleSyncData(
      article,
      2,
      Enums.SyncStatus.NOT_SYNCED,
      false,
      false,
      'testSectionID'
    );

    IntercomArticleSyncDataDAO dao = new IntercomArticleSyncDataDAO();
    List<IntercomArticleSyncData__c> syncedArticles = dao.getSyncedArticles(
      article.KnowledgeArticleId
    );

    System.assertEquals(2, syncedArticles.size());
    System.assertEquals(true, syncedArticles[0].IsSynced__c);
    System.assertEquals(false, syncedArticles[0].IntercomArchived__c);
    System.assertEquals(true, syncedArticles[1].IsSynced__c);
    System.assertEquals(false, syncedArticles[1].IntercomArchived__c);
  }

  @isTest
  static void findSyncDataOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);

    TestDataFactory.createSyncDataForArticle(
      articles.get(0),
      5,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID'
    );

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    List<ArticleSyncData__c> syncDataList = dao.findSyncData(
      articles.get(0).Id
    );

    System.assertEquals(5, syncDataList.size());
  }
  
  @isTest
  static void findSyncedSyncDataOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);

    TestDataFactory.createSyncDataForArticle(
      articles.get(0),
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID'
    );

    TestDataFactory.createSyncDataForArticle(
      articles.get(0),
      2,
      Enums.SyncStatus.SUCCESS,
      false,
      false,
      'fakeSectionID'
    );

    TestDataFactory.createSyncDataForArticle(
      articles.get(0),
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      true,
      'fakeSectionID'
    );

    TestDataFactory.createSyncDataForArticle(
      articles.get(0),
      2,
      Enums.SyncStatus.SUCCESS,
      false,
      true,
      'fakeSectionID'
    );

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    List<ArticleSyncData__c> syncDataList = dao.findSyncedSyncData(
      articles.get(0).Id
    );

    System.assertEquals(2, syncDataList.size());
  }

  @isTest
  static void insertSyncDataOk() {
    IntercomArticleSyncData__c syncData = new IntercomArticleSyncData__c();
    syncData.KnowledgeArticleId__c = 'Test_KnowledgeArticleId';
    syncData.IntercomArticleId__c = 'Test_IntercomArticleId';

    IntercomArticleSyncDataDAO dao = new IntercomArticleSyncDataDAO();
    dao.insertSyncData(syncData);

    List<IntercomArticleSyncData__c> syncDataList = [
      SELECT Id, KnowledgeArticleId__c, IntercomArticleId__c
      FROM IntercomArticleSyncData__c
      WHERE KnowledgeArticleId__c = 'Test_KnowledgeArticleId'
    ];

    System.assertEquals(1, syncDataList.size());
    System.assertEquals(
      syncData.KnowledgeArticleId__c,
      syncDataList[0].KnowledgeArticleId__c
    );
    System.assertEquals(
      syncData.IntercomArticleId__c,
      syncDataList[0].IntercomArticleId__c
    );
  }

  @isTest
  static void updateSyncDataOk() {
    IntercomArticleSyncData__c syncData = new IntercomArticleSyncData__c();
    syncData.KnowledgeArticleId__c = 'Test_KnowledgeArticleId';
    syncData.IntercomArticleId__c = 'Test_IntercomArticleId';

    IntercomArticleSyncDataDAO dao = new IntercomArticleSyncDataDAO();
    dao.insertSyncData(syncData);

    String updatedIntercomArticleId = 'Test_IntercomArticleId_Updated';
    syncData.IntercomArticleId__c = updatedIntercomArticleId;
    dao.updateSyncData(syncData);

    List<IntercomArticleSyncData__c> syncDataList = [
      SELECT Id, KnowledgeArticleId__c, IntercomArticleId__c
      FROM IntercomArticleSyncData__c
      WHERE KnowledgeArticleId__c = 'Test_KnowledgeArticleId'
    ];

    System.assertEquals(1, syncDataList.size());
    System.assertEquals(
      updatedIntercomArticleId,
      syncDataList[0].IntercomArticleId__c
    );
  }

  @isTest
  static void findSyncDataBySectionOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(2);
    Knowledge__kav article1 = articles.get(0);
    Knowledge__kav article2 = articles.get(1);

    TestDataFactory.createIntercomArticleSyncData(
      article1,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'testSectionID'
    );

    TestDataFactory.createIntercomArticleSyncData(
      article1,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'testSectionID2'
    );

    TestDataFactory.createIntercomArticleSyncData(
      article2,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'testSectionID'
    );

    TestDataFactory.createIntercomArticleSyncData(
      article2,
      2,
      Enums.SyncStatus.SUCCESS,
      false,
      false,
      'testSectionID2'
    );

    IntercomArticleSyncDataDAO dao = new IntercomArticleSyncDataDAO();
    List<IntercomArticleSyncData__c> syncDataList = dao.findSyncDataBySection(
      'testSectionID'
    );

    System.assertEquals(4, syncDataList.size());
  }

  @isTest
  static void deleteArticleSyncDataOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Knowledge__kav testArticle = articles.get(0);

    //Add syncData
    List<IntercomArticleSyncData__c> syncDataList = TestDataFactory.createIntercomArticleSyncData(
      testArticle,
      1,
      Enums.SyncStatus.NOT_SYNCED,
      false,
      false,
      'testSectionID'
    );

    IntercomArticleSyncData__c syncData = syncDataList.get(0);

    //delete syncData
    IntercomArticleSyncDataDAO dao = new IntercomArticleSyncDataDAO();

    System.Test.startTest();
    dao.deleteSyncData(syncData);
    System.Test.stopTest();

    List<IntercomArticleSyncData__c> updatedDataList = [
      SELECT Id
      FROM IntercomArticleSyncData__c
      WHERE
        Id = :syncData.Id
        AND IntercomArticleId__c = :syncData.IntercomArticleId__c
    ];

    System.assertEquals(0, updatedDataList.size());
  }

  @isTest
  static void getSyncDataForArticleVersionsOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(3);

    List<String> versionIds = new List<String>();
    for (Knowledge__kav version : articles) {
      versionIds.add(version.Id);

      List<IntercomArticleSyncData__c> syncDataList = TestDataFactory.createIntercomArticleSyncData(
        version,
        2,
        Enums.SyncStatus.SUCCESS,
        true,
        false,
        'fakeSectionID'
      );
    }

    System.Test.startTest();
    List<IntercomArticleSyncData__c> syncDataList = IntercomArticleSyncDataDAO.getSyncDataForArticleVersions(
      versionIds
    );
    System.Test.stopTest();

    System.assertEquals(3, syncDataList.size());
  }
}