@isTest(IsParallel=true)
public class IntercomArticleArchiveTest {
    private static LogHelperMock logHelperMock = new LogHelperMock();
    @isTest
    static void archiveArticleMultipleSectionsOk() {
        IntercomArticleArchive articleArchive = new IntercomArticleArchive();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        Integer articleCategorizations = 2;
        String collectionId = '123';
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        // LogHelperMock
        articleArchive.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        articleArchive.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock collectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testSectionLabel+1;
        collection1.parent_id = collectionId;
        collections.add(collection1);
        
        collectionServiceMock.getCollectionsResponse = collections;
        articleArchive.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            collectionServiceMock
        );
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock sectionServiceMock = new IntercomSectionServiceMock();
        List<IntercomSection> sections = new List<IntercomSection>();
        
        IntercomSection section1 = new IntercomSection();
        section1.id = '123';
        section1.parent_id = collectionId;
        section1.name = testSectionLabel + 1;
        sections.add(section1);
        
        IntercomSection section2 = new IntercomSection();
        section2.id = '456';
        section2.parent_id = collectionId;
        section2.name = testSectionLabel + 2;
        sections.add(section2);
        
        sectionServiceMock.getSectionsResponse = sections;
        sectionServiceMock.sectionExistsInIntercomResponse = true;
        articleArchive.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            sectionServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
        articleArchive.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            intercomArticleServiceMock
        );
        
        DeleteIntercomArticleResponse deleteIntercomArticleResponse = new DeleteIntercomArticleResponse();
        deleteIntercomArticleResponse.deleted = true;
        intercomArticleServiceMock.archiveArticleResponse = deleteIntercomArticleResponse;
        
        // SyncDataService mock
        IntercomSyncDataServiceMock intercomSyncDataServiceMock = new IntercomSyncDataServiceMock();
        intercomSyncDataServiceMock.isArticleVersionSynced = true;
        intercomSyncDataServiceMock.syncedArticlesToReturn = new List<IntercomArticleSyncData__c>();
        
        IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
        articleSyncData.IntercomArchived__c = false;
        articleSyncData.IntercomSectionId__c = 'SectionId';
        articleSyncData.IntercomArticleId__c = 'ArticleId';
        intercomSyncDataServiceMock.findBySectionIdResponse = articleSyncData;
        
        List<IntercomArticleSyncData__c> uncategorizedArticles = new List<IntercomArticleSyncData__c>();
        uncategorizedArticles.add(articleSyncData);
        uncategorizedArticles.add(articleSyncData);
        intercomSyncDataServiceMock.removeFromListResponse = uncategorizedArticles;
        
        articleArchive.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            intercomSyncDataServiceMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        articleArchive.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> articleCategories = TestDataFactory.createCategorizations(
            articleCategorizations,
            testSectionLabel+1,
            testSectionName,
            testSectionLabel
        );
        
        System.Test.startTest();
        IntercomArticleArchive.ArchiveResponse response = articleArchive.archiveArticle(
            'kA05Y000001iaH0SAI',
            articleVersion,
            articleCategories
        );
        System.Test.stopTest();
        
        System.assertEquals(
            1,
            intercomArticleServiceMock.archiveArticleCallCount
        );
        System.assertEquals(1, response.sideEffects.size());
        System.assertEquals(
            1,
            sideEffectFactoryMock.intercomStateArticleUpdateCalls
        );
    }
    
    @isTest
    static void archiveArticleMultipleSectionsFail() {
        IntercomArticleArchive articleArchive = new IntercomArticleArchive();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        Integer articleCategorizations = 2;
        String collectionId = '123';
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        // LogHelperMock
        articleArchive.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        articleArchive.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock collectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testSectionLabel+1;
        collection1.parent_id = collectionId;
        collections.add(collection1);
        
        collectionServiceMock.getCollectionsResponse = collections;
        articleArchive.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            collectionServiceMock
        );
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock sectionServiceMock = new IntercomSectionServiceMock();
        List<IntercomSection> sections = new List<IntercomSection>();
        
        IntercomSection section1 = new IntercomSection();
        section1.id = '123';
        section1.parent_id = collectionId;
        section1.name = testSectionLabel + 1;
        sections.add(section1);
        
        sectionServiceMock.getSectionsResponse = sections;
        sectionServiceMock.sectionExistsInIntercomResponse = true;
        articleArchive.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            sectionServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
        articleArchive.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            intercomArticleServiceMock
        );
        
        DeleteIntercomArticleResponse deleteIntercomArticleResponse = new DeleteIntercomArticleResponse();
        deleteIntercomArticleResponse.deleted = true;
        intercomArticleServiceMock.archiveArticleResponse = deleteIntercomArticleResponse;
        
        // SyncDataService mock
        IntercomSyncDataServiceMock intercomSyncDataServiceMock = new IntercomSyncDataServiceMock();
        intercomSyncDataServiceMock.isArticleVersionSynced = true;
        intercomSyncDataServiceMock.syncedArticlesToReturn = new List<IntercomArticleSyncData__c>();
        
        IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
        articleSyncData.IntercomArchived__c = false;
        articleSyncData.IntercomSectionId__c = 'SectionId';
        articleSyncData.IntercomArticleId__c = 'ArticleId';
        intercomSyncDataServiceMock.findBySectionIdResponse = articleSyncData;
        
        List<IntercomArticleSyncData__c> uncategorizedArticles = new List<IntercomArticleSyncData__c>();
        uncategorizedArticles.add(articleSyncData);
        uncategorizedArticles.add(articleSyncData);
        intercomSyncDataServiceMock.removeFromListResponse = uncategorizedArticles;
        
        articleArchive.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            intercomSyncDataServiceMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        articleArchive.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> articleCategories = TestDataFactory.createCategorizations(
            articleCategorizations,
            testSectionLabel+1,
            testSectionName,
            testSectionLabel
        );
        
        System.Test.startTest();
        IntercomArticleArchive.ArchiveResponse response = articleArchive.archiveArticle(
            'kA05Y000001iaH0SAI',
            articleVersion,
            articleCategories
        );
        System.Test.stopTest();
        
        System.assertEquals(
            1,
            intercomArticleServiceMock.archiveArticleCallCount,
            'Assert Article archived before exception occurs'
        );
        System.assertEquals(
            1,
            response.sideEffects.size(),
            'Assert sideEffect returned when exception occurs'
        );
        System.assertEquals(
            1,
            sideEffectFactoryMock.intercomStateArticleUpdateCalls
        );
        System.assertEquals(
            0,
            intercomSyncDataServiceMock.insertArticleSyncDataExceptionCalls,
            'Assert error not stored on archive fail'
        );
    }
}