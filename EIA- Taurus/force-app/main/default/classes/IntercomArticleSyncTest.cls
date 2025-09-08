@isTest(IsParallel=true)
public class IntercomArticleSyncTest {
    private static LogHelperMock logHelperMock = new LogHelperMock();
    @isTest
    static void syncArticleMultipleSectionsOk() {
        IntercomArticleSync articleSync = new IntercomArticleSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        Integer articleCategorizations = 1;
        String collectionId = '123';
        
        // LogHelperMock
        articleSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        articleSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock collectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testCategoryLabel;
        collections.add(collection1);        
        IntercomCollection collection2 = new IntercomCollection();
        collection2.id = collectionId;
        collection2.name = testSectionLabel + 1;
        collection2.parent_id = collectionId;        
        collections.add(collection2);
        
        collectionServiceMock.getCollectionsResponse = collections;
        articleSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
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
        sectionServiceMock.getIntercomSectionIdResponse = 'Test Section';
        sectionServiceMock.sectionExistsInIntercomResponse = true;
        articleSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            sectionServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock articleServiceMock = new IntercomArticleServiceMock();
        articleSync.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            articleServiceMock
        );
        articleServiceMock.createArticleResponse = new IntercomArticle();
        
        // SyncDataService mock
        IntercomSyncDataServiceMock syncDataServiceMock = new IntercomSyncDataServiceMock();
        syncDataServiceMock.findBySectionIdResponse = null;
        syncDataServiceMock.removeFromListResponse = new List<IntercomArticleSyncData__c>();
        syncDataServiceMock.syncedArticlesToReturn = new List<IntercomArticleSyncData__c>();
        articleSync.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            syncDataServiceMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        articleSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> articleCategories = TestDataFactory.createCategorizations(
            articleCategorizations,
            testCategoryLabel,
            testSectionName,
            testSectionLabel
        );
        
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        List<SideEffect> actualSideEffects = articleSync.syncArticle(
            'kA05Y000001iaH0SAI',
            articleVersion,
            articleCategories
        );
        System.Test.stopTest();
        
        System.assertEquals(
            articleCategorizations,
            articleServiceMock.createArticleCallCount
        );
        System.assertEquals(articleCategorizations, actualSideEffects.size());
        System.assertEquals(
            articleCategorizations,
            sideEffectFactoryMock.intercomStateArticleInsertCalls
        );
    }
    
    @isTest
    static void syncArticleResolveSectionFail() {
        IntercomArticleSync articleSync = new IntercomArticleSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        Integer articleCategorizations = 1;
        String collectionId = '123';
        
        // LogHelperMock
        articleSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        articleSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock collectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testCategoryLabel;
        collections.add(collection1);
        
        collectionServiceMock.getCollectionsResponse = collections;
        articleSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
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
        sectionServiceMock.getIntercomSectionIdResponse = 'Test Section';
        sectionServiceMock.sectionExistsInIntercomResponse = true;
        articleSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            sectionServiceMock
        );
        
        // SyncDataService mock
        IntercomSyncDataServiceMock syncDataServiceMock = new IntercomSyncDataServiceMock();
        syncDataServiceMock.syncedArticlesToReturn = new List<IntercomArticleSyncData__c>();
        syncDataServiceMock.findBySectionIdResponse = null;
        articleSync.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            syncDataServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock articleServiceMock = new IntercomArticleServiceMock();
        articleServiceMock.createArticleResponse = new IntercomArticle();
        articleSync.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            articleServiceMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        articleSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> articleCategories = TestDataFactory.createCategorizations(
            articleCategorizations,
            testCategoryLabel,
            testSectionName,
            testSectionLabel
        );
        
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        List<SideEffect> actualSideEffects;
        
        System.Test.startTest();
        actualSideEffects = articleSync.syncArticle(
            'kA05Y000001iaH0SAI',
            articleVersion,
            articleCategories
        );
        System.Test.stopTest();        
              
        System.assertEquals(
            1,
            syncDataServiceMock.insertArticleSyncDataExceptionCalls
        );
        System.assertEquals(
            GPSystemException.INTERCOM_RESOLVE_SECTION_FAIL +
            ' ' +
            testCategoryLabel +
            ':' +
            testSectionLabel +
            articleCategorizations,
            syncDataServiceMock.insertArticleSyncDataException
        );
    }
    
    @isTest
    static void syncArticleToLessSectionsOk() {
        IntercomArticleSync articleSync = new IntercomArticleSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        Integer articleCategorizations = 1;
        String collectionId = '123';
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        // LogHelperMock
        articleSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        articleSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock collectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testCategoryLabel;
        collections.add(collection1);        
        IntercomCollection collection2 = new IntercomCollection();
        collection2.id = collectionId;
        collection2.name = testSectionLabel + 1;
        collection2.parent_id = collectionId;        
        collections.add(collection2);
        
        collectionServiceMock.getCollectionsResponse = collections;
        articleSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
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
        sectionServiceMock.getIntercomSectionIdResponse = 'Test Section';
        sectionServiceMock.sectionExistsInIntercomResponse = true;
        articleSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            sectionServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock articleServiceMock = new IntercomArticleServiceMock();
        articleSync.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            articleServiceMock
        );
        
        DeleteIntercomArticleResponse deleteIntercomArticleResponse = new DeleteIntercomArticleResponse();
        deleteIntercomArticleResponse.deleted = true;
        articleServiceMock.archiveArticleResponse = deleteIntercomArticleResponse;
        articleServiceMock.updateArticleResponse = new IntercomArticle();
        
        // SyncDataService mock
        IntercomSyncDataServiceMock syncDataServiceMock = new IntercomSyncDataServiceMock();
        syncDataServiceMock.isArticleVersionSynced = true;
        syncDataServiceMock.syncedArticlesToReturn = new List<IntercomArticleSyncData__c>();
        
        IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
        articleSyncData.IntercomArchived__c = false;
        articleSyncData.IntercomSectionId__c = 'SectionId';
        articleSyncData.IntercomArticleId__c = 'ArticleId';
        articleSyncData.ArticleVersionId__c = articleVersion.Id;
        syncDataServiceMock.findBySectionIdResponse = articleSyncData;
        
        List<IntercomArticleSyncData__c> uncategorizedArticles = new List<IntercomArticleSyncData__c>();
        uncategorizedArticles.add(articleSyncData);
        uncategorizedArticles.add(articleSyncData);
        syncDataServiceMock.removeFromListResponse = uncategorizedArticles;
        
        articleSync.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            syncDataServiceMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        articleSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> articleCategories = TestDataFactory.createCategorizations(
            articleCategorizations,
            testCategoryLabel,
            testSectionName,
            testSectionLabel
        );
        
        // Replicates previously synced article with 3 associated categories. Now has 2 sections removed.
        System.Test.startTest();
        List<SideEffect> actualSideEffects = articleSync.syncArticle(
            'kA05Y000001iaH0SAI',
            articleVersion,
            articleCategories
        );
        System.Test.stopTest();
        
        System.assertEquals(1, articleServiceMock.updateArticleCallCount);
        System.assertEquals(2, articleServiceMock.archiveArticleCallCount);
        System.assertEquals(3, actualSideEffects.size());
        System.assertEquals(
            3,
            sideEffectFactoryMock.intercomStateArticleUpdateCalls
        );
    }
    
    @isTest
    static void syncArticleToLessSectionsWhenIntercomSectionDeletedOk() {
        IntercomArticleSync articleSync = new IntercomArticleSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        Integer articleCategorizations = 1;
        String collectionId = '123';
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        // LogHelperMock
        articleSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        articleSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock collectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testCategoryLabel;
        collections.add(collection1);        
        IntercomCollection collection2 = new IntercomCollection();
        collection2.id = collectionId;
        collection2.name = testSectionLabel + 1;
        collection2.parent_id = collectionId;        
        collections.add(collection2);
        
        collectionServiceMock.getCollectionsResponse = collections;
        articleSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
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
        sectionServiceMock.getIntercomSectionIdResponse = 'Test Section';
        sectionServiceMock.sectionExistsInIntercomResponse = false;
        articleSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            sectionServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock articleServiceMock = new IntercomArticleServiceMock();
        articleSync.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            articleServiceMock
        );
        
        DeleteIntercomArticleResponse deleteIntercomArticleResponse = new DeleteIntercomArticleResponse();
        deleteIntercomArticleResponse.deleted = true;
        articleServiceMock.archiveArticleResponse = deleteIntercomArticleResponse;
        articleServiceMock.updateArticleResponse = new IntercomArticle();
        
        // SyncDataService mock
        IntercomSyncDataServiceMock syncDataServiceMock = new IntercomSyncDataServiceMock();
        syncDataServiceMock.isArticleVersionSynced = true;
        syncDataServiceMock.syncedArticlesToReturn = new List<IntercomArticleSyncData__c>();
        
        IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();
        articleSyncData.IntercomArchived__c = false;
        articleSyncData.IntercomSectionId__c = 'SectionId';
        articleSyncData.IntercomArticleId__c = 'ArticleId';
        articleSyncData.ArticleVersionId__c = articleVersion.Id;
        syncDataServiceMock.findBySectionIdResponse = articleSyncData;
        
        List<IntercomArticleSyncData__c> uncategorizedArticles = new List<IntercomArticleSyncData__c>();
        uncategorizedArticles.add(articleSyncData);
        uncategorizedArticles.add(articleSyncData);
        syncDataServiceMock.removeFromListResponse = uncategorizedArticles;
        
        articleSync.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            syncDataServiceMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        articleSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> articleCategories = TestDataFactory.createCategorizations(
            articleCategorizations,
            testCategoryLabel,
            testSectionName,
            testSectionLabel
        );
        
        // Replicates previously synced article with 3 associated categories.  Now has 2 sections deleted.
        System.Test.startTest();
        List<SideEffect> actualSideEffects = articleSync.syncArticle(
            'kA05Y000001iaH0SAI',
            articleVersion,
            articleCategories
        );
         new IntercomArticleSync(null,null,null);
        System.Test.stopTest();
        
        System.assertEquals(1, articleServiceMock.updateArticleCallCount);
        System.assertEquals(0, articleServiceMock.archiveArticleCallCount);
        System.assertEquals(1, actualSideEffects.size());
        System.assertEquals(
            1,
            sideEffectFactoryMock.intercomStateArticleUpdateCalls
        );
    }
}