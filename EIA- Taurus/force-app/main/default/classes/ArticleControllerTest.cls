@isTest(IsParallel=true)
public class ArticleControllerTest {
  private static ArticleServiceMock articleServiceMock = new ArticleServiceMock();
  private static SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();
  private static IntercomSyncDataServiceMock intercomSyncDataServiceMock = new IntercomSyncDataServiceMock();
  private static ChangeEventServiceMock changeEventServiceMock = new ChangeEventServiceMock();
  private static CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
  private static KnowledgeHelperMock knowledgeHelperMock = new KnowledgeHelperMock();
  private static LogHelperMock logHelperMock = new LogHelperMock();
  private static EventHelperMock eventHelperMock = new EventHelperMock();

  private static Knowledge__kav createTestArticleVersion() {
    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'This is the article\'s title';
    articleVersion.Question__c = 'A very useful question for the company members';
    articleVersion.Answer__c = 'The very well explained answer.';
    articleVersion.UrlName = 'unit-test-article';

    return articleVersion;
  }

  private static void setup() {
    // prepare SetupService mock

    ArticleController.setupService = (SetupService) Test.createStub(
      SetupService.class,
      new SetupServiceMock()
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Online.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare LogHelper mock

    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare EventHelper mock

    ArticleController.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      EventHelperMock
    );

    // prepare ChangeEventService mock

    ArticleController.changeEventService = (ChangeEventService) Test.createStub(
      ChangeEventService.class,
      changeEventServiceMock
    );

    // prepare SyncDataService mock

    ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
    articleSyncData.ZendeskSectionId__c = '1';
    articleSyncData.ZendeskArticleId__c = '1';

    syncDataServiceMock.articleSyncDataList.add(articleSyncData);

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare CategoryService mock

    ZendeskArticle article = new ZendeskArticle();
    article.id = 12345;

    CategoryService.Categorization getCategorizationResponse = new CategoryService.Categorization();
    getCategorizationResponse.sectionLabel = 'Welcome Guide';
    getCategorizationResponse.sectionId = 1;

    categoryServiceMock.getCategorizationResponse = getCategorizationResponse;
    categoryServiceMock.getCategoryIdResponse = 1000;
    categoryServiceMock.getSectionIdResponse = 1000;
    categoryServiceMock.articles = new List<ZendeskArticle>{ article };

    CategoryService.DeleteSectionsResponse deleteSectionsResponse = new CategoryService.DeleteSectionsResponse();
    deleteSectionsResponse.sectionMappingsToDelete = new List<SectionMapping__c>();
    deleteSectionsResponse.syncDataListToAdd = new List<ArticleSyncData__c>();
    deleteSectionsResponse.syncDataListToDelete = new List<ArticleSyncData__c>();

    categoryServiceMock.deleteSectionResponse = deleteSectionsResponse;

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    ArticleController.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );
  }

  @isTest
  static void syncArticleOnline() {
    setup();

    /*** prepare parameters ***/

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    System.Test.startTest();
    ArticleController.syncArticle(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(articleServiceMock.createEmptyArticlesCallCount, 1);
    System.assertEquals(articleServiceMock.cloneSyncStatusesCallCount, 1);
    System.assertEquals(articleServiceMock.archiveArticlesCallCount, 1);
    /*
    System.assertEquals(syncDataServiceMock.upsertZendeskArchivedCallCount, 2);
    System.assertEquals(
      syncDataServiceMock.clearArticleSyncedVersionCallCount,
      1
    );
    System.assertEquals(syncDataServiceMock.updateZendeskArchivedCallCount, 1);
    System.assertEquals(categoryServiceMock.upsertSectionMappingsCallCount, 1);
    System.assertEquals(categoryServiceMock.deleteSectionMappingsCallCount, 1);
    System.assertEquals(
      changeEventServiceMock.clearAllEventsForArticleCount,
      1
    );
    */
  }
    
    @isTest
  static void syncArticleOnlineSectionidNull() {
    // prepare SetupService mock

    ArticleController.setupService = (SetupService) Test.createStub(
      SetupService.class,
      new SetupServiceMock()
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Online.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare LogHelper mock

    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare EventHelper mock

    ArticleController.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      EventHelperMock
    );

    // prepare ChangeEventService mock

    ArticleController.changeEventService = (ChangeEventService) Test.createStub(
      ChangeEventService.class,
      changeEventServiceMock
    );

    // prepare SyncDataService mock

    ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
    articleSyncData.ZendeskSectionId__c = '1';
    articleSyncData.ZendeskArticleId__c = '1';

    syncDataServiceMock.articleSyncDataList.add(articleSyncData);

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare CategoryService mock

    ZendeskArticle article = new ZendeskArticle();
    article.id = 12345;

    CategoryService.Categorization getCategorizationResponse = new CategoryService.Categorization();
    getCategorizationResponse.sectionLabel = 'Welcome Guide';
    getCategorizationResponse.sectionId = null;

    categoryServiceMock.getCategorizationResponse = getCategorizationResponse;
    categoryServiceMock.getCategoryIdResponse = 1000;
    categoryServiceMock.getSectionIdResponse = 1000;
    categoryServiceMock.articles = new List<ZendeskArticle>{ article };

    CategoryService.DeleteSectionsResponse deleteSectionsResponse = new CategoryService.DeleteSectionsResponse();
    deleteSectionsResponse.sectionMappingsToDelete = new List<SectionMapping__c>();
    deleteSectionsResponse.syncDataListToAdd = new List<ArticleSyncData__c>();
    deleteSectionsResponse.syncDataListToDelete = new List<ArticleSyncData__c>();

    categoryServiceMock.deleteSectionResponse = deleteSectionsResponse;

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare QueueFactory mock

    QueueFactoryMock queueFactoryMock = new QueueFactoryMock();

    ArticleController.queueFactoryInstance = (QueueFactory) Test.createStub(
      QueueFactory.class,
      queueFactoryMock
    );

    /*** prepare parameters ***/

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    System.Test.startTest();
    ArticleController.syncArticle(articleVersionId);
    System.Test.stopTest();
  }

  @isTest
  static void syncArticleArchivedOk() {
    setup();

    // prepare ArticleService mock

    List<String> archiveArticlesList = new List<String>();
    archiveArticlesList.add('1');

    articleServiceMock.archiveArticlesList = archiveArticlesList;

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Archived.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare SyncDataService mock

    syncDataServiceMock.isArticleVersionSynced = true;

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.syncArticle(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    System.assertEquals(1, articleServiceMock.archiveArticlesCallCount, '');
  }

  @isTest
  static void syncArticleArchivedNotSynced() {
    setup();

    // prepare ArticleService mock

    List<String> archiveArticlesList = new List<String>();
    archiveArticlesList.add('1');

    articleServiceMock.archiveArticlesList = archiveArticlesList;

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Archived.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare SyncDataService mock

    syncDataServiceMock.isArticleVersionSynced = false;

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.syncArticle(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(response.ok, true, '');
    System.assertEquals(0, articleServiceMock.archiveArticlesCallCount, '');
  }

  @isTest
  static void syncArticleDraft() {
    // prepare LogHelper mock

    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Draft.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.syncArticle(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(response.ok, false, '');
    System.assertEquals(
      response.errorMsg,
      GPUserException.SYNC_DRAFT_VERSION,
      ''
    );
  }

  @isTest
  static void syncArticleGenericException() {
    // prepare LogHelper mock

    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare ArticleService mock

    articleServiceMock.returnGenericException = true;

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Draft.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.syncArticle(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(response.ok, false, '');
    System.assertEquals(response.errorMsg, CustomMessages.GENERIC_SYNC_FAIL, '');
  }

  @isTest
  static void archiveOnSalesforceOk() {
    // prepare EventHelper mock

    ArticleController.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      EventHelperMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Draft.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.archiveOnSalesforce(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(response.ok, true, '');
    System.assertEquals(knowledgeHelperMock.archiveArticleCallCount, 1, '');
  }

  @isTest
  static void archiveOnSalesforceGenericException() {
    // prepare EventHelper mock

    ArticleController.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      EventHelperMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.returnGenericException = true;

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.archiveOnSalesforce(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(response.ok, false, '');
    System.assertEquals(
      response.errorMsg,
      CustomMessages.GENERIC_ARCHIVE_SF_FAIL,
      ''
    );
  }

  @isTest
  static void archiveOnSalesforceUserException() {
    // prepare EventHelper mock

    ArticleController.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      EventHelperMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.returnGPUserException = true;
    knowledgeHelperMock.gpUserExceptionMessage = 'Some specific message for the user';

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.archiveOnSalesforce(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(response.ok, false, '');
    System.assertEquals(
      response.errorMsg,
      knowledgeHelperMock.gpUserExceptionMessage,
      ''
    );
  }

  @isTest
  static void canArchiveOnSalesforceOk() {
    // prepare ArticleService mock

    articleServiceMock.existsDraftVersionOfArticle = false;

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id knowledgeArticleId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.canArchiveOnSalesforce(knowledgeArticleId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    Boolean ok = (Boolean) response.successObject;
    System.assertEquals(true, ok, '');
  }

  @isTest
  static void canArchiveOnSalesforceGenericException() {
    // prepare ArticleService mock

    articleServiceMock.returnGenericException = true;

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id knowledgeArticleId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.canArchiveOnSalesforce(knowledgeArticleId);
    System.Test.stopTest();

    System.assertEquals(false, response.ok, '');
    System.assertEquals(
      CustomMessages.GENERIC_CAN_ARCHIVE_SF_FAIL,
      response.errorMsg,
      ''
    );
  }

  @isTest
  static void canArchiveOnSalesforceUserException() {
    // prepare ArticleService mock

    articleServiceMock.returnGPUserException = true;
    articleServiceMock.gpUserExceptionMessage = 'Some specific message for the user';

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id knowledgeArticleId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.canArchiveOnSalesforce(knowledgeArticleId);
    System.Test.stopTest();

    System.assertEquals(false, response.ok, '');
    System.assertEquals(
      articleServiceMock.gpUserExceptionMessage,
      response.errorMsg,
      ''
    );
  }

  @isTest
  static void getZendeskSyncStatusPublished() {
    // prepare CategoryService mock

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock

    ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
    articleSyncData.ZendeskSectionId__c = '1';
    articleSyncData.ZendeskArticleId__c = '1';
    articleSyncData.Last_sync__c = System.now();
    articleSyncData.Status_message__c = '';
    articleSyncData.Is_Synced__c = true;
    articleSyncData.Zendesk_Sync_Status__c = 1;

    syncDataServiceMock.articleSyncDataList.add(articleSyncData);

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getZendeskSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    SyncStatus syncStatus = (SyncStatus) response.successObject;
    System.assertEquals(1, syncStatus.status, '');
  }

  @isTest
  static void getZendeskSyncStatusOutdatedTopics() {
    // prepare CategoryService mock

    categoryServiceMock.checkArticleCategories = true;

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock

    ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
    articleSyncData.ZendeskSectionId__c = '1';
    articleSyncData.ZendeskArticleId__c = '1';
    articleSyncData.Last_sync__c = System.now();
    articleSyncData.Status_message__c = '';
    articleSyncData.Is_Synced__c = true;
    articleSyncData.Zendesk_Sync_Status__c = 1;

    syncDataServiceMock.articleSyncDataList.add(articleSyncData);

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare KnowledgeHelper mock

    knowledgeHelperMock.status = Enums.PublishStatus.Online.name();

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getZendeskSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    SyncStatus syncStatus = (SyncStatus) response.successObject;
    System.assertEquals(1, syncStatus.status, '');
  }

  @isTest
  static void getZendeskSyncStatusGenericException() {
    // prepare CategoryService mock

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock

    syncDataServiceMock.returnGenericException = true;

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare ArticleService mock

    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getZendeskSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(false, response.ok, '');
    System.assertEquals(
      CustomMessages.GENERIC_GET_SYNC_STATUS_FAIL,
      response.errorMsg,
      ''
    );
  }

  @isTest
  static void getZendeskSyncStatusUserException() {
    // prepare CategoryService mock

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock

    syncDataServiceMock.returnGPUserException = true;
    syncDataServiceMock.gpUserExceptionMessage = 'Some specific message for the user';

    ArticleController.syncDataService = (SyncDataService) Test.createStub(
      SyncDataService.class,
      syncDataServiceMock
    );

    // prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare parameters

    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getZendeskSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(false, response.ok, '');
    System.assertEquals(
      syncDataServiceMock.gpUserExceptionMessage,
      response.errorMsg,
      ''
    );
  }

  @isTest
  static void checkLargeAttachmentsSyncOk() {
    /*** prepare FileDAO mock ***/

    ContentVersion contentVersion = new ContentVersion();
    contentVersion.title = 'Test';
    contentVersion.VersionData = Blob.valueOf('Test');

    ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
    contentDocumentLink.ContentDocumentId = 'ka04x000001Qx6AAAS';

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    contentDocumentLinks.add(contentDocumentLink);

    MediaServiceMock mediaServiceMock = new MediaServiceMock();
    mediaServiceMock.getArticleFilesResponse = contentDocumentLinks;
    mediaServiceMock.getContentVersionResponse = contentVersion;

    ArticleController.mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    String response;
    System.Test.startTest();
    response = ArticleController.checkLargeAttachmentsSync('kA05Y000001iaH0SAI');
    System.Test.stopTest();

    System.assertEquals(response, null);
  }

  @isTest
  static void checkLargeAttachmentsOk() {
    /*** prepare FileDAO mock ***/

    ContentVersion contentVersion = new ContentVersion();
    contentVersion.title = 'Test';
    contentVersion.VersionData = Blob.valueOf('Test');

    ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
    contentDocumentLink.ContentDocumentId = 'ka04x000001Qx6AAAS';

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    contentDocumentLinks.add(contentDocumentLink);

    MediaServiceMock mediaServiceMock = new MediaServiceMock();
    mediaServiceMock.getArticleFilesResponse = contentDocumentLinks;
    mediaServiceMock.getContentVersionResponse = contentVersion;

    ArticleController.mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    String response;
    System.Test.startTest();
    response = ArticleController.checkLargeAttachments('kA05Y000001iaH0SAI');
    System.Test.stopTest();

    System.assertEquals(response, null);
  }

  private static IntercomIntegrationServiceMock setupIntercomStartSync(
    Knowledge__kav articleVersion
  ) {
    String testCategoryLabel = 'Test Category Label';
    String testSectionName = 'Test Section Name';
    String testSectionLabel = 'Test Section Label';
    Integer numberCategorizations = 1;

    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // SalesForceServiceMock
    List<SalesForceService.Categorization> salesForceCategorizations = TestDataFactory.createCategorizations(
      numberCategorizations,
      testCategoryLabel,
      testSectionName,
      testSectionLabel
    );

    SalesForceServiceMock salesForceServiceMock = new SalesForceServiceMock();
    salesForceServiceMock.getArticleVersionResponse = articleVersion;

    ArticleController.salesForceService = (SalesForceService) Test.createStub(
      SalesForceService.class,
      salesForceServiceMock
    );

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // IntercomIntegrationServiceMock
    IntercomIntegrationServiceMock intercomIntegrationServiceMock = new IntercomIntegrationServiceMock();
    intercomIntegrationServiceMock.syncArticleResponse = new List<SideEffect>();
    intercomIntegrationServiceMock.archiveArticleResponse = new List<SideEffect>();

    ArticleController.intercomIntegrationService = (IntercomIntegrationService) Test.createStub(
      IntercomIntegrationService.class,
      intercomIntegrationServiceMock
    );

    return intercomIntegrationServiceMock;
  }

  @isTest
  static void intercomStartSyncOnline() {
    Knowledge__kav articleVersion = createTestArticleVersion();
    IntercomIntegrationServiceMock intercomIntegrationServiceMock = setupIntercomStartSync(
      articleVersion
    );
    knowledgeHelperMock.status = Enums.PublishStatus.Online.name();

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    MediaServiceMock mediaServiceMock = new MediaServiceMock();
    mediaServiceMock.getArticleFilesResponse = contentDocumentLinks;

    ArticleController.mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.intercomStartSync(articleVersion.Id);
    System.Test.stopTest();

    System.assertEquals(true, response.ok);
    System.assertEquals(1, intercomIntegrationServiceMock.syncArticleCallCount);
    System.assertEquals(
      0,
      intercomIntegrationServiceMock.archiveArticleCallCount
    );
  }

  @isTest
  static void intercomStartSyncArchived() {
    Knowledge__kav articleVersion = createTestArticleVersion();
    IntercomIntegrationServiceMock intercomIntegrationServiceMock = setupIntercomStartSync(
      articleVersion
    );
    knowledgeHelperMock.status = Enums.PublishStatus.Archived.name();

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    MediaServiceMock mediaServiceMock = new MediaServiceMock();
    mediaServiceMock.getArticleFilesResponse = contentDocumentLinks;

    ArticleController.mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.intercomStartSync(articleVersion.Id);
    System.Test.stopTest();

    System.assertEquals(true, response.ok);
    System.assertEquals(0, intercomIntegrationServiceMock.syncArticleCallCount);
    System.assertEquals(
      1,
      intercomIntegrationServiceMock.archiveArticleCallCount
    );
  }

  @isTest
  static void intercomStartSyncDraft() {
    Knowledge__kav articleVersion = createTestArticleVersion();
    IntercomIntegrationServiceMock intercomIntegrationServiceMock = setupIntercomStartSync(
      articleVersion
    );
    knowledgeHelperMock.status = Enums.PublishStatus.Draft.name();

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    MediaServiceMock mediaServiceMock = new MediaServiceMock();
    mediaServiceMock.getArticleFilesResponse = contentDocumentLinks;

    ArticleController.mediaService = (MediaService) Test.createStub(
      MediaService.class,
      mediaServiceMock
    );
    
    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.intercomStartSync(articleVersion.Id);
    System.Test.stopTest();

    System.assertEquals(GPUserException.SYNC_DRAFT_VERSION, response.errorMsg);
    System.assertEquals(0, intercomIntegrationServiceMock.syncArticleCallCount);
    System.assertEquals(
      0,
      intercomIntegrationServiceMock.archiveArticleCallCount
    );
  }
  
  @isTest
  static void getIntercomSyncStatusNotPublished() {
    // prepare CategoryService mock
    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock
    intercomSyncDataServiceMock.syncedVersionForArticle = null;

    ArticleController.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
      IntercomSyncDataService.class,
      intercomSyncDataServiceMock
    );

    // prepare ArticleService mock
    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // Prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare parameters
    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getIntercomSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    SyncStatus syncStatus = (SyncStatus) response.successObject;
    System.assertEquals(0, syncStatus.status, '');
  }

  @isTest
  static void getIntercomSyncStatusPublished() {
    // prepare CategoryService mock

    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.IntercomSectionId__c = '1';
    articleSyncData.IntercomArticleId__c = '1';
    articleSyncData.LastSync__c = System.now();
    articleSyncData.StatusMessage__c = '';
    articleSyncData.IsSynced__c = true;
    articleSyncData.IntercomSyncStatus__c = 1;

    intercomSyncDataServiceMock.articleSyncData.add(articleSyncData);

    ArticleController.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
      IntercomSyncDataService.class,
      intercomSyncDataServiceMock
    );

    // prepare ArticleService mock
    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // Prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare parameters
    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getIntercomSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    SyncStatus syncStatus = (SyncStatus) response.successObject;
    System.assertEquals(1, syncStatus.status, '');
  }

  @isTest
  static void getIntercomSyncStatusOutdatedCategories() {
    // prepare CategoryService mock
    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.IntercomSectionId__c = '1';
    articleSyncData.IntercomArticleId__c = '1';
    articleSyncData.LastSync__c = System.now();
    articleSyncData.StatusMessage__c = '';
    articleSyncData.IsSynced__c = true;
    articleSyncData.IntercomSyncStatus__c = 1;

    intercomSyncDataServiceMock.articleSyncData.add(articleSyncData);
    intercomSyncDataServiceMock.articleCategories = false;

    ArticleController.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
      IntercomSyncDataService.class,
      intercomSyncDataServiceMock
    );

    // prepare ArticleService mock
    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // Prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare KnowledgeHelp mock
    knowledgeHelperMock.status = 'Online';

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare parameters
    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getIntercomSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    SyncStatus syncStatus = (SyncStatus) response.successObject;
    System.assertEquals(3, syncStatus.status, '');
  }

  @isTest
  static void getIntercomSyncStatusOutdatedArchive() {
    // prepare CategoryService mock
    ArticleController.categoryService = (CategoryService) Test.createStub(
      categoryService.class,
      categoryServiceMock
    );

    // prepare SyncDataService mock
    IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
    articleSyncData.IntercomSectionId__c = '1';
    articleSyncData.IntercomArticleId__c = '1';
    articleSyncData.LastSync__c = System.now();
    articleSyncData.StatusMessage__c = '';
    articleSyncData.IsSynced__c = true;
    articleSyncData.IntercomSyncStatus__c = 1;

    intercomSyncDataServiceMock.articleSyncData.add(articleSyncData);
    intercomSyncDataServiceMock.articleCategories = false;

    ArticleController.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
      IntercomSyncDataService.class,
      intercomSyncDataServiceMock
    );

    // prepare ArticleService mock
    articleServiceMock.articleVersion = createTestArticleVersion();

    ArticleController.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    // Prepare LogHelper mock
    ArticleController.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    // prepare KnowledgeHelp mock
    knowledgeHelperMock.status = 'Archived';

    ArticleController.knowledgeHelper = (KnowledgeHelper) Test.createStub(
      KnowledgeHelper.class,
      knowledgeHelperMock
    );

    // prepare parameters
    Id articleVersionId = 'ka05Y000001ntxMQAQ'; // dummy id. it won't be used since we mocked the DAO

    GenericResponse response = new GenericResponse();
    System.Test.startTest();
    response = ArticleController.getIntercomSyncStatus(articleVersionId);
    System.Test.stopTest();

    System.assertEquals(true, response.ok, '');
    SyncStatus syncStatus = (SyncStatus) response.successObject;
    System.assertEquals(3, syncStatus.status, '');
  }
}