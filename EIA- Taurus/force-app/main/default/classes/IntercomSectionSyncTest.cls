@isTest(IsParallel=true)
public class IntercomSectionSyncTest {
    private static LogHelperMock logHelperMock = new LogHelperMock();
    @isTest
    static void updateSectionsCreateStateOk() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>();
        sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
            IntercomSectionMappingDAO.class,
            sectionMappingDAOMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection = new IntercomCollection();
        collection.id = '123';
        collection.name = testCategoryLabel;
        collections.add(collection);
        
        intercomCollectionServiceMock.getCollectionsResponse = collections;
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.createSectionResponse = section;
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> salesForceCategorizations = TestDataFactory.createCategorizations(
            articleCategorizations,
            testCategoryLabel,
            testSectionName,
            testSectionLabel
        );
        
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        System.Test.stopTest();
        
        System.assertEquals(1, response.sideEffects.size());
        System.assertEquals(1, intercomSectionServiceMock.createSectionCallCount);
        System.assertEquals(
            1,
            sideEffectFactoryMock.IntercomStateSectionUpsertCalls
        );
    }
    
    @isTest
    static void updateSectionsCreateStateOkTest() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>();
        sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
            IntercomSectionMappingDAO.class,
            sectionMappingDAOMock
        );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection = new IntercomCollection();
        collection.id = '123';
        collection.parent_id = '123';
        collection.name = testSectionLabel+articleCategorizations;
        collections.add(collection);
        
        intercomCollectionServiceMock.getCollectionsResponse = collections;
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.createSectionResponse = section;
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        List<SalesForceService.Categorization> salesForceCategorizations = TestDataFactory.createCategorizations(
            articleCategorizations,
            testSectionLabel+articleCategorizations,
            testSectionName,
            testSectionLabel
        );
        
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        System.Test.stopTest();
        
        System.assertEquals(1, response.sideEffects.size());        
    }
    
    @isTest
    static void updateSectionsUpsertStateOk() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testCategoryName = 'Test_Category_Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = testSectionName + articleCategorizations;
        mapping.CategoryName__c = testCategoryName;
        mapping.SectionLabel__c = testSectionLabel + 'does not match';
        mapping.IntercomSectionId__c = 'testIntercomSectionId';
        
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>{
            mapping
                };
                    
                    sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
                        IntercomSectionMappingDAO.class,
                        sectionMappingDAOMock
                    );
        
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        intercomCollectionServiceMock.getCollectionsResponse = new List<IntercomCollection>();
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.updateSectionResponse = section;
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args       
        List<SalesForceService.Categorization> salesForceCategorizations = new List<SalesForceService.Categorization>{};
        SalesForceService.Categorization categorization = new SalesForceService.Categorization();
        categorization.categoryLabel = testCategoryLabel;
        categorization.categoryName =testCategoryName+ articleCategorizations;
        categorization.sectionName = testSectionName + articleCategorizations;
        categorization.sectionLabel = testSectionLabel + articleCategorizations;
        salesForceCategorizations.add(categorization);
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        System.Test.stopTest();
        System.assertEquals(2, intercomSectionServiceMock.updateSectionCallCount);
        System.assertEquals(2, response.sideEffects.size());        
        System.assertEquals(
            2,
            sideEffectFactoryMock.IntercomStateSectionUpsertCalls
        );
    }
    
    @isTest
    static void updateSectionsNotOk() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = 'wrong';
        mapping.SectionLabel__c = testSectionLabel + 'does not match';
        mapping.IntercomSectionId__c = 'testIntercomSectionId';
        
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>{
            mapping
                };
                    
                    sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
                        IntercomSectionMappingDAO.class,
                        sectionMappingDAOMock
                    );
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.updateSectionResponse = section;
        
        // args
        List<SalesForceService.Categorization> salesForceCategorizations = TestDataFactory.createCategorizations(
            articleCategorizations,
            testCategoryLabel,
            testSectionName,
            testSectionLabel
        );
        
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        System.Test.stopTest();
        
        System.assertEquals(0, response.sideEffects.size());
    }
    
    @isTest
    static void deleteSectionsOk() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String testIntercomSectionId = 'Test SectionId';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // SyncDataService mock
        IntercomSyncDataServiceMock intercomSyncDataServiceMock = new IntercomSyncDataServiceMock();
        
        IntercomArticleSyncData__c data1 = new IntercomArticleSyncData__c();
        data1.IsSynced__c = true;
        data1.IntercomArchived__c = false;
        data1.IntercomSectionId__c = testIntercomSectionId;
        
        IntercomArticleSyncData__c data2 = new IntercomArticleSyncData__c();
        data2.IsSynced__c = true;
        data2.IntercomArchived__c = false;
        data2.IntercomSectionId__c = testIntercomSectionId;
        
        List<IntercomArticleSyncData__c> findSyncDataResponse = new List<IntercomArticleSyncData__c>();
        findSyncDataResponse.add(data1);
        findSyncDataResponse.add(data2);
        
        intercomSyncDataServiceMock.findSyncDataBySectionResponse = findSyncDataResponse;
        sectionSync.intercomSyncDataService = (IntercomSyncDataService) Test.createStub(
            IntercomSyncDataService.class,
            intercomSyncDataServiceMock
        );
        
        // IntercomArticleService Mock
        IntercomArticleServiceMock intercomArticleServiceMock = new IntercomArticleServiceMock();
        sectionSync.intercomArticleService = (IntercomArticleService) Test.createStub(
            IntercomArticleService.class,
            intercomArticleServiceMock
        );
        DeleteIntercomArticleResponse deleteIntercomArticleResponse = new DeleteIntercomArticleResponse();
        deleteIntercomArticleResponse.deleted = true;
        intercomArticleServiceMock.archiveArticleResponse = deleteIntercomArticleResponse;
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        
        DeleteIntercomSectionResponse deleteIntercomSectionResponse = new DeleteIntercomSectionResponse();
        deleteIntercomSectionResponse.id = '123';
        deleteIntercomSectionResponse.deleted = true;
        intercomSectionServiceMock.deleteSectionResponse = deleteIntercomSectionResponse;
        
        // SectionMapping Mock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
            IntercomSectionMappingDAO.class,
            sectionMappingDAOMock
        );
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        
        // args
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = testSectionName + 'to be deleted';
        mapping.SectionLabel__c = testSectionLabel + articleCategorizations;
        mapping.IntercomSectionId__c = testIntercomSectionId;
        List<IntercomSectionMapping__c> sectionMappings = new List<IntercomSectionMapping__c>{
            mapping
                };
                    
                    List<SalesForceService.Categorization> salesForceCategorizations = TestDataFactory.createCategorizations(
                        articleCategorizations,
                        testCategoryLabel,
                        testSectionName,
                        testSectionLabel
                    );
        
        System.Test.startTest();
        List<SideEffect> actualSideEffects = sectionSync.deleteSections(
            salesForceCategorizations,
            sectionMappings
        );
        System.Test.stopTest();
        
        System.assertEquals(3, actualSideEffects.size());
        System.assertEquals(1, intercomSectionServiceMock.deleteSectionCallCount);
        System.assertEquals(2, intercomArticleServiceMock.archiveArticleCallCount);
        System.assertEquals(
            1,
            sideEffectFactoryMock.IntercomStateSectionDeleteCalls
        );
        System.assertEquals(
            2,
            sideEffectFactoryMock.IntercomStateArticleDeleteCalls
        );
    }
    
    @isTest
    static void updateSubSectionsNotNullTest() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testCategoryName = 'Test_Category_Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String testSubSectionName = 'Test SubSection Name';
        String testSubSectionLabel = 'Test SubSection Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = testSectionName + articleCategorizations;
        mapping.SubSectionName__c = testSubSectionName;
        mapping.CategoryName__c = testCategoryName;
        mapping.SectionLabel__c = testSectionLabel + 'does not match';
        mapping.SubSectionLabel__c = testSubSectionLabel + 'does not match';
        mapping.IntercomSectionId__c = 'testIntercomSectionId';
        
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>{
            mapping
                };
                    
                    sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
                        IntercomSectionMappingDAO.class,
                        sectionMappingDAOMock
                    );
        
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        intercomCollectionServiceMock.getCollectionsResponse = new List<IntercomCollection>();
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.updateSectionResponse = section;
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        DeleteIntercomSectionResponse deleteIntercomSectionResponse = new DeleteIntercomSectionResponse();
        deleteIntercomSectionResponse.id = '123';
        deleteIntercomSectionResponse.deleted = true;
        intercomSectionServiceMock.deleteSectionResponse = deleteIntercomSectionResponse;
        
        // args       
        List<SalesForceService.Categorization> salesForceCategorizations = new List<SalesForceService.Categorization>{};
        SalesForceService.Categorization categorization = new SalesForceService.Categorization();
        categorization.categoryLabel = testCategoryLabel;
        categorization.categoryName =testCategoryName+ articleCategorizations;
        categorization.sectionName = testSectionName + articleCategorizations;
        categorization.sectionLabel = testSectionLabel + articleCategorizations;
        categorization.subSectionName = testSubSectionName ;
        categorization.subSectionLabel = testSubSectionLabel + articleCategorizations;
        salesForceCategorizations.add(categorization);
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        
        System.Test.stopTest();
        System.assertEquals(1, intercomSectionServiceMock.updateSectionCallCount);
        System.assertEquals(2, response.sideEffects.size());        
        System.assertEquals(
            1,
            sideEffectFactoryMock.IntercomStateSectionUpsertCalls
        );
    }
    
    @isTest
    static void updateSectionToSubSectionsTest() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testCategoryName = 'Test_Category_Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String testSubSectionName = 'Test SubSection Name';
        String testSubSectionLabel = 'Test SubSection Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        IntercomSectionMapping__c mappingRec = new IntercomSectionMapping__c();
        mappingRec.SectionName__c = testSectionName + articleCategorizations;        
        mappingRec.CategoryName__c = testCategoryName;
        mappingRec.SectionLabel__c = testSectionLabel + 'does not match';
        mappingRec.IntercomSectionId__c = 'testIntercomSectionId';
        insert mappingRec;
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = testSubSectionName;        
        mapping.CategoryName__c = testCategoryName;
        mapping.SectionLabel__c = testSectionLabel + 'does not match';
        mapping.SubSectionLabel__c = testSubSectionLabel + 'does not match';
        mapping.IntercomSectionId__c = 'testIntercomSectionId';
        
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>{
            mapping
                };
                    
                    sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
                        IntercomSectionMappingDAO.class,
                        sectionMappingDAOMock
                    );
        
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        intercomCollectionServiceMock.getCollectionsResponse = new List<IntercomCollection>();
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.updateSectionResponse = section;
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        DeleteIntercomSectionResponse deleteIntercomSectionResponse = new DeleteIntercomSectionResponse();
        deleteIntercomSectionResponse.id = '123';
        deleteIntercomSectionResponse.deleted = true;
        intercomSectionServiceMock.deleteSectionResponse = deleteIntercomSectionResponse;
        
        // args       
        List<SalesForceService.Categorization> salesForceCategorizations = new List<SalesForceService.Categorization>{};
        SalesForceService.Categorization categorization = new SalesForceService.Categorization();
        categorization.categoryLabel = testCategoryLabel;
        categorization.categoryName =testCategoryName+ articleCategorizations;
        categorization.sectionName = testSectionName + articleCategorizations;
        categorization.sectionLabel = testSectionLabel + articleCategorizations;
        categorization.subSectionName = testSubSectionName ;
        categorization.subSectionLabel = testSubSectionLabel + articleCategorizations;
        salesForceCategorizations.add(categorization);
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        
        System.Test.stopTest();
        System.assertEquals(1, intercomSectionServiceMock.updateSectionCallCount);
        System.assertEquals(1, response.sideEffects.size());        
        System.assertEquals(
            1,
            sideEffectFactoryMock.IntercomStateSectionUpsertCalls
        );
    }
    
    @isTest
    static void updateSubSectionToSectionsTest() {
        IntercomSectionSync sectionSync = new IntercomSectionSync();
        String testCategoryLabel = 'Test Category Label';
        String testCategoryName = 'Test_Category_Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String testSubSectionName = 'Test SubSection Name';
        String testSubSectionLabel = 'Test SubSection Label';
        String collectionId = '123';
        Integer articleCategorizations = 1;
        
        // LogHelperMock
        sectionSync.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // SideEffectFactory Mock
        SideEffectFactoryMock sideEffectFactoryMock = new SideEffectFactoryMock();
        sectionSync.sideEffectFactory = (SideEffectFactory) Test.createStub(
            SideEffectFactory.class,
            sideEffectFactoryMock
        );
        IntercomSectionMapping__c mappingRec = new IntercomSectionMapping__c();
        mappingRec.SectionName__c = testSectionName + articleCategorizations;  
        mappingRec.SubSectionName__c = testSectionName + articleCategorizations; 
        mappingRec.CategoryName__c = testCategoryName;
        mappingRec.SectionLabel__c = testSectionLabel + 'does not match';
        mappingRec.IntercomSectionId__c = 'testIntercomSectionId';
        insert mappingRec;
        
        // SectionMappingMock
        IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
        IntercomSectionMapping__c mapping = new IntercomSectionMapping__c();
        mapping.SectionName__c = testSectionName;   
        mapping.SubSectionName__c = testSectionName + articleCategorizations; 
        mapping.CategoryName__c = testCategoryName;
        mapping.SectionLabel__c = testSectionName + articleCategorizations;
        mapping.IntercomSectionId__c = 'testIntercomSectionId';
        
        sectionMappingDAOMock.getAllSectionMappingsResponse = new List<IntercomSectionMapping__c>{
            mapping
                };
                    
                    sectionSync.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
                        IntercomSectionMappingDAO.class,
                        sectionMappingDAOMock
                    );
        
        
        // IntercomCollectionService Mock
        IntercomCollectionServiceMock intercomCollectionServiceMock = new IntercomCollectionServiceMock();
        sectionSync.intercomCollectionService = (IntercomCollectionService) Test.createStub(
            IntercomCollectionService.class,
            intercomCollectionServiceMock
        );
        intercomCollectionServiceMock.getCollectionsResponse = new List<IntercomCollection>();
        
        // IntercomSectionService Mock
        IntercomSectionServiceMock intercomSectionServiceMock = new IntercomSectionServiceMock();
        sectionSync.intercomSectionService = (IntercomSectionService) Test.createStub(
            IntercomSectionService.class,
            intercomSectionServiceMock
        );
        IntercomSection section = new IntercomSection();
        section.id = '123';
        intercomSectionServiceMock.getSectionsResponse = new List<IntercomSection>();
        intercomSectionServiceMock.updateSectionResponse = section;
        
        EventHelperMock eventHelperMock = new EventHelperMock();
        sectionSync.eventHelper = (EventHelper) Test.createStub(
            EventHelper.class,
            eventHelperMock
        );
        DeleteIntercomSectionResponse deleteIntercomSectionResponse = new DeleteIntercomSectionResponse();
        deleteIntercomSectionResponse.id = '123';
        deleteIntercomSectionResponse.deleted = true;
        intercomSectionServiceMock.deleteSectionResponse = deleteIntercomSectionResponse;
        
        // args       
        List<SalesForceService.Categorization> salesForceCategorizations = new List<SalesForceService.Categorization>{};
        SalesForceService.Categorization categorization = new SalesForceService.Categorization();
        categorization.categoryLabel = testCategoryLabel;
        categorization.categoryName =testCategoryName+ articleCategorizations;
        categorization.sectionName = testSectionName + articleCategorizations;
        categorization.sectionLabel = testSectionLabel + articleCategorizations;
        salesForceCategorizations.add(categorization);
        Knowledge__kav articleVersion = TestDataFactory.createArticleVersions(1)
            .get(0);
        
        System.Test.startTest();
        IntercomSectionSync.UpdateSectionsResponse response = sectionSync.updateSections(
            salesForceCategorizations,
            articleVersion
        );
        
        System.Test.stopTest();
        System.assertEquals(1, intercomSectionServiceMock.updateSectionCallCount);
        System.assertEquals(2, response.sideEffects.size());        
        System.assertEquals(
            1,
            sideEffectFactoryMock.IntercomStateSectionUpsertCalls
        );
    }
}