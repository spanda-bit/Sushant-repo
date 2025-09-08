@isTest(IsParallel=true)
public class SyncDataServiceTest {
  @isTest
  static void isArticleVersionSyncedTrue() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();

    ArticleSyncData__c articleSyncData1 = new ArticleSyncData__c();
    articleSyncData1.Is_Synced__c = true;
    articleSyncDataList.add(articleSyncData1);

    ArticleSyncData__c articleSyncData2 = new ArticleSyncData__c();
    articleSyncData2.Is_Synced__c = true;
    articleSyncDataList.add(articleSyncData2);

    System.Test.startTest();
    Boolean ok = syncDataServiceInstance.isArticleVersionSynced(
      articleSyncDataList
    );
    System.Test.stopTest();

    System.assertEquals(ok, true, '');
  }

  @isTest
  static void isArticleVersionSyncedFalse() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare parameters

    List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();

    ArticleSyncData__c articleSyncData1 = new ArticleSyncData__c();
    articleSyncData1.Is_Synced__c = true;
    articleSyncDataList.add(articleSyncData1);

    ArticleSyncData__c articleSyncData2 = new ArticleSyncData__c();
    articleSyncData2.Is_Synced__c = false;
    articleSyncDataList.add(articleSyncData2);

    System.Test.startTest();
    Boolean ok = syncDataServiceInstance.isArticleVersionSynced(
      articleSyncDataList
    );
    System.Test.stopTest();

    System.assertEquals(ok, false, '');
  }

  @isTest
  static void createArticleSyncDataSuccessOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare parameters

    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);

    Knowledge__kav articleVersion = articles[0];

    Long sectionId = 123;
    Long zendeskArticleId = 456;
    Boolean zendeskPromoted = true;
    Boolean zendeskComments = false;

    System.Test.startTest();
    ArticleSyncData__c articleSyncDataSuccess = syncDataServiceInstance.createArticleSyncDataSuccess(
      articleVersion,
      sectionId,
      zendeskArticleId,
      zendeskPromoted,
      zendeskComments
    );
    System.Test.stopTest();

    System.assertEquals(
      articleSyncDataSuccess.KnowledgeArticleId__c,
      articleVersion.KnowledgeArticleId,
      ''
    );
    System.assertEquals(
      articleSyncDataSuccess.ArticleVersionId__c,
      articleVersion.Id,
      ''
    );
    System.assertEquals(
      articleSyncDataSuccess.ZendeskSectionId__c,
      String.valueOf(sectionId),
      ''
    );
    System.assertEquals(
      articleSyncDataSuccess.ZendeskArticleId__c,
      String.valueOf(zendeskArticleId),
      ''
    );
    System.assertEquals(
      articleSyncDataSuccess.ZendeskPromoted__c,
      zendeskPromoted,
      ''
    );
    System.assertEquals(
      articleSyncDataSuccess.ZendeskComments__c,
      zendeskComments,
      ''
    );
    System.assertEquals(
      articleSyncDataSuccess.Zendesk_Sync_Status__c,
      Enums.SyncStatus.SUCCESS.ordinal(),
      ''
    );
  }

  @isTest
  static void deleteArticleSyncDataOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();
    List<String> zendeskArticleIds = new List<String>{
      '1000',
      '2000',
      '3000',
      '4000'
    };

    /*** prepare Article Sync Data DAO mock ***/

    ArticleSyncDataDAOMock articleSyncDataMock = new ArticleSyncDataDAOMock();

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      articleSyncDataDAO.class,
      articleSyncDataMock
    );

    syncDataServiceInstance.deleteArticleSyncData(
      'kA05Y000001iaH0SAI',
      zendeskArticleIds
    );

    System.assertEquals(
      articleSyncDataMock.deleteArticleSyncDataCalls,
      zendeskArticleIds.size()
    );
  }

  @isTest
  static void deleteArticleSyncDataByArticleVersionIdOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    /*** prepare Article Sync Data DAO mock ***/

    ArticleSyncDataDAOMock articleSyncDataMock = new ArticleSyncDataDAOMock();

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      articleSyncDataDAO.class,
      articleSyncDataMock
    );

    syncDataServiceInstance.deleteArticleSyncDataByArticleVersionId(
      'kA05Y000001iaH0SAI'
    );

    System.assertEquals(
      articleSyncDataMock.deleteArticleSyncDataByArticleVersionIdCalls,
      1
    );
  }

  @isTest
  static void updateSyncDataSuccessOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare ArticleSyncDataDAO mock

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    System.Test.startTest();
    syncDataServiceInstance.updateSyncDataSuccess(null);
    System.Test.stopTest();

    System.assertEquals(
      1,
      articleSyncDataDAOMock.updateSyncDataSuccessCalls,
      ''
    );
  }

  @isTest
  static void upsertArticleSyncDataListOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare LogHelper mock

    LogHelperMock logHelperMock = new LogHelperMock();

    SyncDataService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare ArticleSyncDataDAO mock

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();

    articleSyncDataDAOMock.dataToReturn = null;

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // prepare parameters

    List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();

    ArticleSyncData__c articleSyncData1 = new ArticleSyncData__c();
    articleSyncData1.Is_Synced__c = true;
    articleSyncDataList.add(articleSyncData1);

    ArticleSyncData__c articleSyncData2 = new ArticleSyncData__c();
    articleSyncData2.Is_Synced__c = false;
    articleSyncDataList.add(articleSyncData2);

    System.Test.startTest();
    syncDataServiceInstance.upsertArticleSyncDataList(articleSyncDataList);
    System.Test.stopTest();

    System.assertEquals(articleSyncDataDAOMock.insertSyncDataCalls, 2, '');
  }

  @isTest
  static void updateArticleSyncDataListOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare LogHelper mock

    LogHelperMock logHelperMock = new LogHelperMock();

    SyncDataService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare ArticleSyncDataDAO mock

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // prepare parameters

    List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();

    ArticleSyncData__c articleSyncData1 = new ArticleSyncData__c();
    articleSyncData1.Is_Synced__c = true;
    articleSyncDataList.add(articleSyncData1);

    ArticleSyncData__c articleSyncData2 = new ArticleSyncData__c();
    articleSyncData2.Is_Synced__c = false;
    articleSyncDataList.add(articleSyncData2);

    System.Test.startTest();
    syncDataServiceInstance.updateArticleSyncDataList(articleSyncDataList);
    System.Test.stopTest();

    System.assertEquals(
      articleSyncDataDAOMock.updateArticleSyncDataCalls,
      2,
      ''
    );
  }

  @isTest
  static void findSyncData1ParamOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare ArticleSyncDataDAO mock

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();

    List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();

    ArticleSyncData__c articleSyncData1 = new ArticleSyncData__c();
    articleSyncData1.Is_Synced__c = true;
    articleSyncDataList.add(articleSyncData1);

    ArticleSyncData__c articleSyncData2 = new ArticleSyncData__c();
    articleSyncData2.Is_Synced__c = false;
    articleSyncDataList.add(articleSyncData2);

    articleSyncDataDAOMock.dataToReturn = articleSyncDataList;

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // prepare params

    Id articleVersionId = 'ka05Y000001nff4QAA';

    System.Test.startTest();
    List<ArticleSyncData__c> result = syncDataServiceInstance.findSyncData(
      articleVersionId
    );
    System.Test.stopTest();

    System.assertEquals(
      result[0].Is_Synced__c,
      articleSyncData1.Is_Synced__c,
      ''
    );

    System.assertEquals(
      result[1].Is_Synced__c,
      articleSyncData2.Is_Synced__c,
      ''
    );
  }

  @isTest
  static void insertArticleSyncDataExceptionOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare LogHelper mock

    LogHelperMock logHelperMock = new LogHelperMock();

    SyncDataService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare ArticleSyncDataDAO mock

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // prepare params
    List<Knowledge__kav> articleVersions = TestDataFactory.createArticleVersions(
      1
    );
    Knowledge__kav articleVersion = articleVersions[0];

    String message = 'Exception detailed message';

    System.Test.startTest();
    syncDataServiceInstance.insertArticleSyncDataException(
      articleVersion,
      message,
      ''
    );
    System.Test.stopTest();

    System.assertEquals(
      articleSyncDataDAOMock.deleteArticleSyncDataByArticleVersionIdCalls,
      1
    );

    System.assertEquals(articleSyncDataDAOMock.insertSyncDataCalls, 1);
  }

  @isTest
  static void updateZendeskArchivedOk() {
    SyncDataService syncDataServiceInstance = new SyncDataService();

    // prepare LogHelper mock

    LogHelperMock logHelperMock = new LogHelperMock();

    SyncDataService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare ArticleSyncDataDAO mock

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();

    SyncDataService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // prepare params
    String articleVersionId = 'kA05Y000001iaH0SAI';

    List<String> zendeskArticleIds = new List<String>();
    zendeskArticleIds.add('123');
    zendeskArticleIds.add('456');

    System.Test.startTest();
    syncDataServiceInstance.updateZendeskArchived(
      articleVersionId,
      zendeskArticleIds
    );
    System.Test.stopTest();

    System.assertEquals(articleSyncDataDAOMock.updateZendeskArchivedCalls, 2);
  }
}