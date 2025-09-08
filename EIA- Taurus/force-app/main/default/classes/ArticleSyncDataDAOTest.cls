@isTest
public class ArticleSyncDataDAOTest {
  @isTest
  static void getArticleSyncDataCountOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;
    Knowledge__kav article = [
      SELECT KnowledgeArticleId, Title
      FROM Knowledge__kav
      WHERE Id = :kavID
    ];

    TestDataFactory.createSyncDataForArticle(
      article,
      3,
      Enums.SyncStatus.NOT_SYNCED,
      false,
      false,
      'fakeSectionID'
    );

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    Integer syncDataCount = dao.getArticleSyncDataCount(
      article.KnowledgeArticleId
    );

    System.assertEquals(3, syncDataCount);
  }

  @isTest
  static void getSyncedArticlesOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;
    Knowledge__kav article = [
      SELECT KnowledgeArticleId, Title
      FROM Knowledge__kav
      WHERE Id = :kavID
    ];
    TestDataFactory.createSyncDataForArticle(
      article,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID'
    );
    TestDataFactory.createSyncDataForArticle(
      article,
      2,
      Enums.SyncStatus.NOT_SYNCED,
      false,
      false,
      'fakeSectionID'
    );

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    List<ArticleSyncData__c> syncedArticles = dao.getSyncedArticles(
      article.KnowledgeArticleId
    );

    System.assertEquals(2, syncedArticles.size());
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
  static void findSyncDataByVersionAndSectionOk() {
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
      true,
      false,
      'fakeSectionID2'
    );

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    List<ArticleSyncData__c> syncDataList = dao.findSyncData(
      articles.get(0).Id,
      'fakeSectionID'
    );

    System.assertEquals(2, syncDataList.size());
  }

  @isTest
  static void findSyncDataBySectionOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(2);
    Knowledge__kav article1 = articles.get(0);
    Knowledge__kav article2 = articles.get(1);

    TestDataFactory.createSyncDataForArticle(
      article1,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID'
    );

    TestDataFactory.createSyncDataForArticle(
      article1,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID2'
    );

    TestDataFactory.createSyncDataForArticle(
      article2,
      2,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID'
    );

    TestDataFactory.createSyncDataForArticle(
      article2,
      2,
      Enums.SyncStatus.SUCCESS,
      false,
      false,
      'fakeSectionID'
    );

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    List<ArticleSyncData__c> syncDataList = dao.findSyncDataBySection(
      'fakeSectionID'
    );

    System.assertEquals(4, syncDataList.size());
  }

  @isTest
  static void insertSyncDataOk() {
    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nff4QAA';

    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();
    dao.insertSyncData(syncData);

    List<ArticleSyncData__c> syncDataList = [
      SELECT Id
      FROM ArticleSyncData__c
      WHERE ArticleVersionId__c = 'ka05Y000001nff4QAA'
    ];

    System.assertEquals(1, syncDataList.size());
  }

  @isTest
  static void updateSyncDataSuccessOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(2);
    Knowledge__kav article1 = articles.get(0);

    //Add non success sync data
    TestDataFactory.createSyncDataForArticle(
      article1,
      2,
      Enums.SyncStatus.SUCCESS,
      false,
      false,
      'fakeSectionID'
    );

    List<ArticleSyncData__c> syncDataList = [
      SELECT Id, Zendesk_Sync_Status__c
      FROM ArticleSyncData__c
      WHERE ArticleVersionId__c = :article1.Id
    ];

    ArticleSyncData__c syncData = syncDataList.get(0);

    //update
    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();

    System.Test.startTest();
    dao.updateSyncDataSuccess(syncData);
    System.Test.stopTest();

    List<ArticleSyncData__c> syncedSyncDataList = [
      SELECT Id
      FROM ArticleSyncData__c
      WHERE ArticleVersionId__c = :article1.Id AND Is_Synced__c = TRUE
    ];

    System.assertEquals(1, syncedSyncDataList.size());
  }

  @isTest
  static void updateSyncDataOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Knowledge__kav article1 = articles.get(0);

    //Add sync data
    TestDataFactory.createSyncDataForArticle(
      article1,
      1,
      Enums.SyncStatus.SUCCESS,
      false,
      false,
      'fakeSectionID'
    );

    List<ArticleSyncData__c> syncDataList = [
      SELECT Id, Zendesk_Sync_Status__c
      FROM ArticleSyncData__c
      WHERE ArticleVersionId__c = :article1.Id
    ];

    ArticleSyncData__c syncData = syncDataList.get(0);
    syncData.Zendesk_Sync_Status__c = Enums.SyncStatus.NOT_SYNCED.ordinal();
    syncData.ZendeskArchived__c = true;
    syncData.Is_Synced__c = true;

    //update
    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();

    System.Test.startTest();
    dao.updateArticleSyncData(syncData);
    System.Test.stopTest();

    List<ArticleSyncData__c> updatedDataList = [
      SELECT Zendesk_Sync_Status__c, ZendeskArchived__c, Is_Synced__c
      FROM ArticleSyncData__c
      WHERE Id = :syncData.Id
    ];

    ArticleSyncData__c updatedData = updatedDataList.get(0);

    System.assertEquals(true, updatedData.ZendeskArchived__c);
    System.assertEquals(true, updatedData.Is_Synced__c);
    System.assertEquals(
      Enums.SyncStatus.NOT_SYNCED.ordinal(),
      updatedData.Zendesk_Sync_Status__c
    );
  }

  @isTest
  static void updateZendeskArchivedOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Knowledge__kav article1 = articles.get(0);

    //Add non archived
    List<ArticleSyncData__c> syncDataList = TestDataFactory.createSyncDataForArticle(
      article1,
      1,
      Enums.SyncStatus.NOT_SYNCED,
      false,
      false,
      'fakeSectionID'
    );

    ArticleSyncData__c syncData = syncDataList.get(0);

    //update to archived
    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();

    System.Test.startTest();
    dao.updateZendeskArchived(
      syncData.ArticleVersionId__c,
      syncData.ZendeskArticleId__c,
      true
    );
    System.Test.stopTest();

    List<ArticleSyncData__c> updatedDataList = [
      SELECT Zendesk_Sync_Status__c, ZendeskArchived__c, Is_Synced__c
      FROM ArticleSyncData__c
      WHERE Id = :syncData.Id
    ];

    ArticleSyncData__c updatedData = updatedDataList.get(0);

    System.assertEquals(true, updatedData.ZendeskArchived__c);
  }

  @isTest
  static void clearArticleSyncedVersionOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;
    Knowledge__kav article1 = [
      SELECT KnowledgeArticleId, Title
      FROM Knowledge__kav
      WHERE Id = :kavID
    ];

    //Add multiple is_synced = true sync data
    List<ArticleSyncData__c> syncDataList = TestDataFactory.createSyncDataForArticle(
      article1,
      3,
      Enums.SyncStatus.SUCCESS,
      true,
      false,
      'fakeSectionID'
    );

    //clear
    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();

    System.Test.startTest();
    dao.clearArticleSyncedVersion(article1.KnowledgeArticleId);
    System.Test.stopTest();

    List<ArticleSyncData__c> updatedDataList = [
      SELECT Zendesk_Sync_Status__c, ZendeskArchived__c, Is_Synced__c
      FROM ArticleSyncData__c
      WHERE
        KnowledgeArticleId__c = :article1.KnowledgeArticleId
        AND Is_Synced__c = TRUE
    ];

    System.assertEquals(0, updatedDataList.size());
  }

  @isTest
  static void getSyncDataForArticleVersionsOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(3);

    List<String> versionIds = new List<String>();
    for (Knowledge__kav version : articles) {
      versionIds.add(version.Id);

      List<ArticleSyncData__c> syncDataList = TestDataFactory.createSyncDataForArticle(
        version,
        2,
        Enums.SyncStatus.SUCCESS,
        true,
        false,
        'fakeSectionID'
      );
    }

    System.Test.startTest();
    List<ArticleSyncData__c> syncDataList = ArticleSyncDataDAO.getSyncDataForArticleVersions(
      versionIds
    );
    System.Test.stopTest();

    System.assertEquals(3, syncDataList.size());
  }

  @isTest
  static void deleteArticleSyncDataOk() {
    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Knowledge__kav article1 = articles.get(0);

    //Add syncData
    List<ArticleSyncData__c> syncDataList = TestDataFactory.createSyncDataForArticle(
      article1,
      1,
      Enums.SyncStatus.NOT_SYNCED,
      false,
      false,
      'fakeSectionID'
    );

    ArticleSyncData__c syncData = syncDataList.get(0);

    //delete syncData
    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();

    System.Test.startTest();
    dao.deleteArticleSyncData(article1.Id, syncData.ZendeskArticleId__c);
    dao.deleteArticleSyncDataByArticleVersionId(article1.Id);
    System.Test.stopTest();

    List<ArticleSyncData__c> updatedDataList = [
      SELECT Id
      FROM ArticleSyncData__c
      WHERE
        Id = :article1.Id
        AND ZendeskArticleId__c = :syncData.ZendeskArticleId__c
    ];

    System.assertEquals(0, updatedDataList.size());
  }
}