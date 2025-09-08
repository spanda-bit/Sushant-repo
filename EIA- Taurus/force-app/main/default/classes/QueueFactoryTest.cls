@isTest(IsParallel=true)
public class QueueFactoryTest {
  @isTest
  static void queueArticleSyncCreate() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    MediaServiceMock mediaServiceMock = new MediaServiceMock();

    MediaService mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

    SyncDataService syncDataService = (SyncDataService) Test.createStub(
      syncDataService.class,
      syncDataServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueArticleSync(
      articleVersion,
      syncData,
      articleService,
      mediaService,
      syncDataService,
      false
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueArticleSyncUpdate() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    MediaServiceMock mediaServiceMock = new MediaServiceMock();

    MediaService mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

    SyncDataService syncDataService = (SyncDataService) Test.createStub(
      syncDataService.class,
      syncDataServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueArticleSync(
      articleVersion,
      syncData,
      articleService,
      mediaService,
      syncDataService,
      true
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueArticleSyncException() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

    SyncDataService syncDataService = (SyncDataService) Test.createStub(
      syncDataService.class,
      syncDataServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueArticleSync(
      articleVersion,
      syncData,
      articleService,
      null,
      syncDataService,
      true,
      new List<Log>()
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueLogHelper() {
    QueueFactory queueFactory = new QueueFactory();

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Log log = new Log('', '', '');
    List<Log> logs = new List<Log>{ log };

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueLogHelper(logs);
    System.Test.stopTest();
  }

  @isTest
  static void queueDeleteEmbeddedImageOk() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    MediaServiceMock mediaServiceMock = new MediaServiceMock();

    MediaService mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

    SyncDataService syncDataService = (SyncDataService) Test.createStub(
      syncDataService.class,
      syncDataServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueDeleteEmbeddedImage(
      articleVersion,
      syncData,
      articleService,
      mediaService,
      syncDataService
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueDeleteEmbeddedImageException() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

    SyncDataService syncDataService = (SyncDataService) Test.createStub(
      syncDataService.class,
      syncDataServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueDeleteEmbeddedImage(
      articleVersion,
      syncData,
      articleService,
      null,
      syncDataService
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueDeleteAttachmentsOk() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    MediaServiceMock mediaServiceMock = new MediaServiceMock();

    MediaService mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Log log = new Log('', '', '');
    List<Log> logs = new List<Log>{ log };

    // test

    System.Test.startTest();
    queueFactory.queueDeleteAttachments(
      syncData,
      articleService,
      mediaService,
      logs
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueDeleteAttachmentsException() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Log log = new Log('', '', '');
    List<Log> logs = new List<Log>{ log };

    // test

    System.Test.startTest();
    queueFactory.queueDeleteAttachments(syncData, articleService, null, logs);
    System.Test.stopTest();
  }

  @isTest
  static void queueCreateAttachmentsCreate() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    MediaServiceMock mediaServiceMock = new MediaServiceMock();

    MediaService mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Log log = new Log('', '', '');
    List<Log> logs = new List<Log>{ log };

    // test

    System.Test.startTest();
    queueFactory.queueCreateAttachments(
      syncData,
      articleService,
      mediaService,
      false,
      logs
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueCreateAttachmentsUpdate() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    MediaServiceMock mediaServiceMock = new MediaServiceMock();

    MediaService mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Log log = new Log('', '', '');
    List<Log> logs = new List<Log>{ log };

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueCreateAttachments(
      syncData,
      articleService,
      mediaService,
      true,
      logs
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueCreateAttachmentsException() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'Synced title';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Log log = new Log('', '', '');
    List<Log> logs = new List<Log>{ log };

    // test

    System.Test.startTest();
    queueFactory.queueCreateAttachments(
      syncData,
      articleService,
      null,
      true,
      logs
    );
    System.Test.stopTest();
  }

  @isTest
  static void queueDeleteTopicsOk() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ZendeskArticleId__c = '123';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    List<Log> logs = new List<Log>();

    // test

    System.Test.startTest();
    queueFactory.queueDeleteTopics(syncData, articleService, logs);
    System.Test.stopTest();
  }

  @isTest
  static void queueDeleteTopicsException() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ZendeskArticleId__c = '123';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    articleServiceMock.returnGenericException = true;

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    List<Log> logs = new List<Log>();

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );
    Test.setMock(HttpCalloutMock.class, mock);

    // test

    System.Test.startTest();
    queueFactory.queueDeleteTopics(syncData, articleService, logs);
    System.Test.stopTest();
  }

  @isTest
  static void queueCreateTopicsOk() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';
    syncData.ZendeskArticleId__c = '123';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    List<Log> logs = new List<Log>();

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueCreateTopics(syncData, articleService, logs);
    System.Test.stopTest();
  }

  @isTest
  static void queueCreateTopicsException() {
    QueueFactory queueFactory = new QueueFactory();

    ArticleSyncData__c syncData = new ArticleSyncData__c();
    syncData.ArticleVersionId__c = 'ka05Y000001nm30QAA';
    syncData.ZendeskArticleId__c = '123';

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    articleServiceMock.returnGenericException = true;

    ArticleService articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    List<Log> logs = new List<Log>();

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );
    Test.setMock(HttpCalloutMock.class, mock);

    // test

    Knowledge__kav resArticleVersion = null;
    System.Test.startTest();
    queueFactory.queueCreateTopics(syncData, articleService, logs);
    System.Test.stopTest();
  }
}