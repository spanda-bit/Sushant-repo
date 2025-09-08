@isTest(IsParallel=true)
public class IntercomSyncDataServiceTest {
    private static IntercomArticleSyncDataDAOMock intercomArticleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
    private static ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
    private static SalesForceServiceMock salesForceServiceMock = new SalesForceServiceMock();
    private static IntercomSectionMappingDAOMock intercomSectionMappingDAOMock = new IntercomSectionMappingDAOMock();
    private static LogHelperMock logHelperMock = new LogHelperMock();
    private static String testId = 'ka05Y000001ntxMQAQ';
    
    private static Knowledge__kav createArticleVersion() {
        Knowledge__kav article = new Knowledge__kav();
        article.Title = 'Article';
        article.Details__c = 'Details';
        article.Question__c = 'Question';
        article.Answer__c = 'Answer';
        article.UrlName = 'url';
        return article;
    }
    
    private static IntercomArticleSyncData__c createIntercomArticleSyncData(
        String articleId,
        Enums.SyncStatus status,
        Boolean isSynced,
        Boolean isArchived,
        String sectionId
    ) {
        IntercomArticleSyncData__c data = new IntercomArticleSyncData__c();
        data.ArticleVersionId__c = articleId;
        data.KnowledgeArticleId__c = 'ka' + articleId;
        data.IntercomSyncStatus__c = status.ordinal();
        data.IntercomArticleId__c = 'intercom' + articleId;
        data.LastSync__c = Datetime.now();
        data.IsSynced__c = isSynced;
        data.IntercomArchived__c = isArchived;
        data.IntercomSectionId__c = sectionId;
        return data;
    }
    
    private static SalesForceService.Categorization createCategorization(
        String id,
        String label,
        String name
    ) {
        SalesForceService.Categorization category = new SalesForceService.Categorization();
        category.categoryId = id;
        category.categoryLabel = label;
        category.categoryName = name;
        category.sectionId = id;
        category.sectionLabel = label;
        category.sectionName = name;
        return category;
    }
    
    private static IntercomSectionMapping__c createIntercomSectionMapping(
        String id,
        String name
    ) {
        IntercomSectionMapping__c intercomSectionMapping = new IntercomSectionMapping__c();
        intercomSectionMapping.IntercomSectionId__c = id;
        intercomSectionMapping.SectionName__c = name;
        intercomSectionMapping.CategoryName__c = name;
        return intercomSectionMapping;
    }
    
    @isTest
    static void findSyncData() {
        // Setup
        IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
        
        IntercomArticleSyncData__c syncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        
        intercomArticleSyncDataDAOMock.syncDataResponse.add(syncData);
        intercomSyncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        // Execute
        System.Test.startTest();
        List<IntercomArticleSyncData__c> response = intercomSyncDataService.findSyncData(
            testId
        );
        System.Test.stopTest();
        
        // Assert
        System.assertEquals(1, response.size(), 'Expected list size is 1');
    }
    
    @isTest
    static void getSyncedVersionForArticleFound() {
        // Setup
        IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
        
        Knowledge__kav articleVersion = createArticleVersion();
        IntercomArticleSyncData__c syncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        List<IntercomArticleSyncData__c> syncedDataToReturn = new List<IntercomArticleSyncData__c>();
        syncedDataToReturn.add(syncData);
        
        intercomArticleSyncDataDAOMock.syncedArticlesToReturn = syncedDataToReturn;
        intercomSyncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        articleVersionDAOMock.articleVersionToReturn = articleVersion;
        intercomSyncDataService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        // Execute
        System.Test.startTest();
        Knowledge__kav response = intercomSyncDataService.getSyncedVersionForArticle(
            testId
        );
        System.Test.stopTest();
        
        // Assert
        System.assert(response != null, 'Expect response not to be null');
    }
    
    @isTest
    static void getSyncedVersionForArticleNotFound() {
        // Setup
        IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
        
        List<IntercomArticleSyncData__c> syncedDataToReturn = new List<IntercomArticleSyncData__c>();
        
        intercomArticleSyncDataDAOMock.syncedArticlesToReturn = syncedDataToReturn;
        intercomSyncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        // Execute
        System.Test.startTest();
        Knowledge__kav response = intercomSyncDataService.getSyncedVersionForArticle(
            testId
        );
        System.Test.stopTest();
        
        // Assert
        System.assert(response == null, 'Expect response to be null');
    }
    
    @isTest
    static void checkArticleCategoriesHappy() {
        IntercomSectionMapping__c intercomsectionMapping = new IntercomSectionMapping__c(SectionName__c = 'Getting_Started_with_G_P',
                                                                                         IntercomSectionId__c = '123',CategoryName__c = 'Getting_Started_with_G_P');
        insert intercomsectionMapping;
        // Setup
        IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
        
        Knowledge__kav articleVersion = createArticleVersion();
        IntercomArticleSyncData__c syncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '123'
        );
        List<IntercomArticleSyncData__c> syncedDataToReturn = new List<IntercomArticleSyncData__c>();
        syncedDataToReturn.add(syncData);
        List<SalesForceService.Categorization> articleCategories = new List<SalesForceService.Categorization>();
        SalesForceService.Categorization category = createCategorization(
            '123',
            'Getting Started with G P',
            'Getting_Started_with_G_P'
        );
        articleCategories.add(category);
        
        intercomArticleSyncDataDAOMock.syncedArticlesToReturn = syncedDataToReturn;
        intercomSyncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        articleVersionDAOMock.articleVersionToReturn = articleVersion;
        intercomSyncDataService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        salesForceServiceMock.getArticleCategoriesResponse = articleCategories;
        intercomSyncDataService.salesForceService = (SalesForceService) Test.createStub(
            SalesForceService.class,
            salesForceServiceMock
        );
        
        intercomSectionMappingDAOMock.sectionToReturn = createIntercomSectionMapping(
            '123',
            'name'
        );
        intercomSyncDataService.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
            IntercomSectionMappingDAO.class,
            intercomSectionMappingDAOMock
        );
        
        intercomSyncDataService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // Execute
        System.Test.startTest();
        Boolean response = intercomSyncDataService.checkArticleCategories(
            articleVersion
        );
        System.Test.stopTest();
        
        // Assert
        System.assertEquals(true, response, 'Expect response not to be true');
    }
    
    @isTest
    static void checkArticleCategoriesSad() {
        // Setup
        IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
        
        Knowledge__kav articleVersion = createArticleVersion();
        IntercomArticleSyncData__c syncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        List<IntercomArticleSyncData__c> syncedDataToReturn = new List<IntercomArticleSyncData__c>();
        syncedDataToReturn.add(syncData);
        List<SalesForceService.Categorization> articleCategories = new List<SalesForceService.Categorization>();
        SalesForceService.Categorization category = createCategorization(
            '1',
            'label',
            'name'
        );
        articleCategories.add(category);
        
        intercomArticleSyncDataDAOMock.syncedArticlesToReturn = syncedDataToReturn;
        intercomSyncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        articleVersionDAOMock.articleVersionToReturn = articleVersion;
        intercomSyncDataService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        salesForceServiceMock.getArticleCategoriesResponse = articleCategories;
        intercomSyncDataService.salesForceService = (SalesForceService) Test.createStub(
            SalesForceService.class,
            salesForceServiceMock
        );
        
        intercomSectionMappingDAOMock.sectionToReturn = null;
        intercomSyncDataService.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
            IntercomSectionMappingDAO.class,
            intercomSectionMappingDAOMock
        );
        
        intercomSyncDataService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // Execute
        System.Test.startTest();
        Boolean response = intercomSyncDataService.checkArticleCategories(
            articleVersion
        );
        System.Test.stopTest();
        
        // Assert
        System.assertEquals(false, response, 'Expect response not to be false');
    }
    
    @isTest
    static void insertArticleSyncDataExceptionOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        // LogHelper mock
        LogHelperMock logHelperMock = new LogHelperMock();
        
        syncDataService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // ArticleSyncDataDAO mock
        IntercomArticleSyncDataDAOMock articleSyncDataDAOMock = new IntercomArticleSyncDataDAOMock();
        
        syncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            articleSyncDataDAOMock
        );
        
        // params
        List<Knowledge__kav> articleVersions = TestDataFactory.createArticleVersions(
            1
        );
        Knowledge__kav articleVersion = articleVersions[0];
        
        String message = 'Exception detailed message';
        
        System.Test.startTest();
        syncDataService.insertArticleSyncDataException(articleVersion, message, '');
        System.Test.stopTest();
        System.assertEquals(1, articleSyncDataDAOMock.insertSyncDataCalls);
    }
    
    @isTest
    static void createSyncDataSuccessOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        List<Knowledge__kav> articleVersions = TestDataFactory.createArticleVersions(
            1
        );
        Knowledge__kav articleVersion = articleVersions[0];
        
        System.Test.startTest();
        IntercomArticleSyncData__c syncData = syncDataService.createSyncDataSuccess(articleVersion, 'sectionId', 'articleId');
        System.Test.stopTest();
        
        System.assertEquals('sectionId', syncData.IntercomSectionId__c);
        System.assertEquals('articleId', syncData.IntercomArticleId__c);
    }
    
    @isTest
    static void removeFromListOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        List<IntercomArticleSyncData__c> articleSyncDataList = new List<IntercomArticleSyncData__c>();
        IntercomArticleSyncData__c articleSyncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        articleSyncDataList.add(articleSyncData);
        
        System.Test.startTest();
        List<IntercomArticleSyncData__c> newArticleSyncDataList = syncDataService.removeFromList(articleSyncDataList, articleSyncData);
        System.Test.stopTest();
        
        System.assertEquals(0, newArticleSyncDataList.size());
    }
    
    @isTest
    static void removeFromListNotOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        List<IntercomArticleSyncData__c> articleSyncDataList = new List<IntercomArticleSyncData__c>();
        IntercomArticleSyncData__c articleSyncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        
        System.Test.startTest();
        List<IntercomArticleSyncData__c> newArticleSyncDataList = syncDataService.removeFromList(articleSyncDataList, articleSyncData);
        System.Test.stopTest();
        
        System.assertEquals(0, newArticleSyncDataList.size());
    }
    
    @isTest
    static void findBySectionIdOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        List<IntercomArticleSyncData__c> articleSyncDataList = new List<IntercomArticleSyncData__c>();
        IntercomArticleSyncData__c articleSyncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        articleSyncDataList.add(articleSyncData);
        
        System.Test.startTest();
        IntercomArticleSyncData__c foundArticleSyncData = syncDataService.findBySectionId(articleSyncDataList, '1');
        System.Test.stopTest();
        
        System.assertEquals(foundArticleSyncData, articleSyncData);
    }
    
    @isTest
    static void findBySectionIdNotOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        List<IntercomArticleSyncData__c> articleSyncDataList = new List<IntercomArticleSyncData__c>();
        
        System.Test.startTest();
        IntercomArticleSyncData__c foundArticleSyncData = syncDataService.findBySectionId(articleSyncDataList, '1');
        System.Test.stopTest();
        
        System.assertEquals(foundArticleSyncData, null);
    }
    
    @isTest
    static void isArticleVersionSyncedOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        syncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        System.Test.startTest();
        Boolean isSynced = syncDataService.isArticleVersionSynced('1');
        System.Test.stopTest();
        
        System.assertEquals(isSynced, false);
    }
    
    @isTest
    static void isArticleVersionSyncedNotOk() {
        IntercomSyncDataService syncDataService = new IntercomSyncDataService();
        
        System.Test.startTest();
        Boolean isSynced = syncDataService.isArticleVersionSynced('1');
        System.Test.stopTest();
        
        System.assertEquals(isSynced, false);
    }
    
     @isTest
    static void checkArticleCategoriesTest() {
        IntercomSectionMapping__c intercomsectionMapping = new IntercomSectionMapping__c(SectionName__c = 'Welcome_to_G_P',SubSectionName__c='Getting_Started_with_G_P',
                                                                                         IntercomSectionId__c = '123',CategoryName__c = 'Customer_Help_Center');
        insert intercomsectionMapping;
        // Setup
        IntercomSyncDataService intercomSyncDataService = new IntercomSyncDataService();
        
        Knowledge__kav articleVersion = createArticleVersion();
        IntercomArticleSyncData__c syncData = createIntercomArticleSyncData(
            testId,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '123'
        );
        List<IntercomArticleSyncData__c> syncedDataToReturn = new List<IntercomArticleSyncData__c>();
        syncedDataToReturn.add(syncData);
        List<SalesForceService.Categorization> articleCategories = new List<SalesForceService.Categorization>();
        SalesForceService.Categorization category = new SalesForceService.Categorization();
        category.categoryId = '123';
        category.categoryLabel = 'Customer Help Center';
        category.categoryName = 'Customer_Help_Center';
        category.sectionId = '111';
        category.sectionLabel = 'Welcome to G-P';
        category.sectionName = 'Welcome_to_G_P';
        category.subSectionLabel = 'Getting Started with G-P';
        category.subSectionName = 'Getting_Started_with_G_P';
        articleCategories.add(category);
        
        intercomArticleSyncDataDAOMock.syncedArticlesToReturn = syncedDataToReturn;
        intercomSyncDataService.articleSyncDataDAO = (IntercomArticleSyncDataDAO) Test.createStub(
            IntercomArticleSyncDataDAO.class,
            intercomArticleSyncDataDAOMock
        );
        
        articleVersionDAOMock.articleVersionToReturn = articleVersion;
        intercomSyncDataService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        salesForceServiceMock.getArticleCategoriesResponse = articleCategories;
        intercomSyncDataService.salesForceService = (SalesForceService) Test.createStub(
            SalesForceService.class,
            salesForceServiceMock
        );
        
        intercomSectionMappingDAOMock.sectionToReturn = createIntercomSectionMapping(
            '123',
            'name'
        );
        intercomSyncDataService.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
            IntercomSectionMappingDAO.class,
            intercomSectionMappingDAOMock
        );
        
        intercomSyncDataService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        intercomSyncDataService.findSyncDataBySection('123');
        intercomSyncDataService.getSyncedArticles(articleVersion.Id);
        // Execute
        System.Test.startTest();
        Boolean response = intercomSyncDataService.checkArticleCategories(
            articleVersion
        );
        System.Test.stopTest();        
    }
}