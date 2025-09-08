@isTest(IsParallel=true)
public class IntercomIntegrationServiceTest {
  @isTest
  static void authenticateOk() {
    IntercomIntegrationService integrationService = new IntercomIntegrationService();
    IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
    IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
    IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
    EventHelperMock eventHelperMock = new EventHelperMock();

    integrationService.intercomArticleService = (IntercomArticleService) Test.createStub(
      IntercomArticleService.class,
      intercomArticleServiceMock
    );
    integrationService.intercomCollectionService = (IntercomCollectionService) Test.createStub(
      IntercomCollectionService.class,
      intercomCollectionServiceMock
    );
    integrationService.intercomSectionService = (IntercomSectionService) Test.createStub(
      IntercomSectionService.class,
      intercomSectionServiceMock
    );

    integrationService.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      eventHelperMock
    );

    System.Test.startTest();
    integrationService.authenticate();
    System.Test.stopTest();

    System.assertEquals(1, intercomArticleServiceMock.authenticateCallCount);
    System.assertEquals(1, intercomCollectionServiceMock.authenticateCallCount);
    System.assertEquals(1, intercomSectionServiceMock.authenticateCallCount);
  }

  @isTest
  static void syncArticleOk() {
    IntercomIntegrationService integrationService = new IntercomIntegrationService();
    IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
    IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
    IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
    EventHelperMock eventHelperMock = new EventHelperMock();
    IntercomArticleSyncMock intercomArticleSyncMock = new IntercomArticleSyncMock();
    IntercomSectionSyncMock intercomSectionSyncMock = new IntercomSectionSyncMock();

    integrationService.intercomArticleService = (IntercomArticleService) Test.createStub(
      IntercomArticleService.class,
      intercomArticleServiceMock
    );
    integrationService.intercomCollectionService = (IntercomCollectionService) Test.createStub(
      IntercomCollectionService.class,
      intercomCollectionServiceMock
    );
    integrationService.intercomSectionService = (IntercomSectionService) Test.createStub(
      IntercomSectionService.class,
      intercomSectionServiceMock
    );
    integrationService.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      eventHelperMock
    );

    intercomArticleSyncMock.syncArticleResponse = new List<SideEffect>();
    integrationService.intercomArticleSync = (IntercomArticleSync) Test.createStub(
      IntercomArticleSync.class,
      intercomArticleSyncMock
    );

    IntercomSectionSync.UpdateSectionsResponse response = new IntercomSectionSync.UpdateSectionsResponse();
    response.sideEffects = new List<SideEffect>();
    response.success = true;
    intercomSectionSyncMock.updateSectionsResponse = response;
    integrationService.intercomSectionSync = (IntercomSectionSync) Test.createStub(
      IntercomSectionSync.class,
      intercomSectionSyncMock
    );

    Id articleVersionId = 'ka05Y000001nff4QAA';
    Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
      .get(0);

    List<SalesForceService.Categorization> allCategorizations = new List<SalesForceService.Categorization>();
    List<SalesForceService.Categorization> articleCategorizations = new List<SalesForceService.Categorization>();

    System.Test.startTest();
    integrationService.syncArticle(articleVersionId, articleVersion, allCategorizations, articleCategorizations);
    System.Test.stopTest();

    System.assertEquals(1, intercomSectionSyncMock.updateSectionsCallCount);
    System.assertEquals(1, intercomArticleSyncMock.syncArticleCallCount);
  }

  @isTest
  static void syncArticleUpdateSectionFail() {
    IntercomIntegrationService integrationService = new IntercomIntegrationService();
    IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
    IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
    IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
    EventHelperMock eventHelperMock = new EventHelperMock();
    IntercomArticleSyncMock intercomArticleSyncMock = new IntercomArticleSyncMock();
    IntercomSectionSyncMock intercomSectionSyncMock = new IntercomSectionSyncMock();

    integrationService.intercomArticleService = (IntercomArticleService) Test.createStub(
      IntercomArticleService.class,
      intercomArticleServiceMock
    );
    integrationService.intercomCollectionService = (IntercomCollectionService) Test.createStub(
      IntercomCollectionService.class,
      intercomCollectionServiceMock
    );
    integrationService.intercomSectionService = (IntercomSectionService) Test.createStub(
      IntercomSectionService.class,
      intercomSectionServiceMock
    );
    integrationService.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      eventHelperMock
    );

    intercomArticleSyncMock.syncArticleResponse = new List<SideEffect>();
    integrationService.intercomArticleSync = (IntercomArticleSync) Test.createStub(
      IntercomArticleSync.class,
      intercomArticleSyncMock
    );

    IntercomSectionSync.UpdateSectionsResponse response = new IntercomSectionSync.UpdateSectionsResponse();
    response.sideEffects = new List<SideEffect>();
    response.success = false;
    intercomSectionSyncMock.updateSectionsResponse = response;
    integrationService.intercomSectionSync = (IntercomSectionSync) Test.createStub(
      IntercomSectionSync.class,
      intercomSectionSyncMock
    );

    Id articleVersionId = 'ka05Y000001nff4QAA';
    Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
      .get(0);

    List<SalesForceService.Categorization> allCategorizations = new List<SalesForceService.Categorization>();
    List<SalesForceService.Categorization> articleCategorizations = new List<SalesForceService.Categorization>();

    System.Test.startTest();
    integrationService.syncArticle(articleVersionId, articleVersion, allCategorizations, articleCategorizations);
    System.Test.stopTest();

    System.assertEquals(1, intercomSectionSyncMock.updateSectionsCallCount);
    System.assertEquals(0, intercomArticleSyncMock.syncArticleCallCount);
  }

  @isTest
  static void archiveArticleOk() {
    IntercomIntegrationService integrationService = new IntercomIntegrationService();
    IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
    IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
    IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
    EventHelperMock eventHelperMock = new EventHelperMock();
    IntercomArticleArchiveMock intercomArticleArchiveMock = new IntercomArticleArchiveMock();

    integrationService.intercomArticleService = (IntercomArticleService) Test.createStub(
      IntercomArticleService.class,
      intercomArticleServiceMock
    );
    integrationService.intercomCollectionService = (IntercomCollectionService) Test.createStub(
      IntercomCollectionService.class,
      intercomCollectionServiceMock
    );
    integrationService.intercomSectionService = (IntercomSectionService) Test.createStub(
      IntercomSectionService.class,
      intercomSectionServiceMock
    );
    integrationService.eventHelper = (EventHelper) Test.createStub(
      EventHelper.class,
      eventHelperMock
    );

    IntercomArticleArchive.ArchiveResponse response = new IntercomArticleArchive.ArchiveResponse();
    response.sideEffects = new List<SideEffect>();
    response.message = 'testMessage';
    intercomArticleArchiveMock.archiveArticleResponse = response;
    integrationService.intercomArticleArchive = (IntercomArticleArchive) Test.createStub(
      IntercomArticleArchive.class,
      intercomArticleArchiveMock
    );

    Id articleVersionId = 'ka05Y000001nff4QAA';
    Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
      .get(0);
    List<SalesForceService.Categorization> categorizations = new List<SalesForceService.Categorization>();

    System.Test.startTest();
    integrationService.archiveArticle(articleVersionId, articleVersion, categorizations);
    System.Test.stopTest();

    System.assertEquals(1, intercomArticleArchiveMock.archiveArticleCallCount);
  }
}