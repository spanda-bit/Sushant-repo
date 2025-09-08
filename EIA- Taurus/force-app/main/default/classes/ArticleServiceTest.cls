@isTest(IsParallel=true)
public class ArticleServiceTest {
    @isTest
    static void getSyncedVersionForArticleOk() {
        ArticleService articleService = new ArticleService(null, null);
        
        // prepare ArticleSyncDataDAO mock
        
        List<ArticleSyncData__c> dataList = new List<ArticleSyncData__c>();
        ArticleSyncData__c data = new ArticleSyncData__c();
        data.ArticleVersionId__c = 'ka05Y000001nm30QAA';
        dataList.add(data);
        
        ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();
        articleSyncDataDAOMock.dataToReturn = dataList;
        
        articleService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
            ArticleSyncDataDAO.class,
            articleSyncDataDAOMock
        );
        
        // prepare ArticleVersionDAO mock
        
        Knowledge__kav articleVersion = new Knowledge__kav();
        articleVersion.Title = 'Synced title';
        
        ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
        articleVersionDAOMock.articleVersionToReturn = articleVersion;
        
        articleService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        // test
        
        Knowledge__kav resArticleVersion = null;
        System.Test.startTest();
        resArticleVersion = articleService.getSyncedVersionForArticle(
            'kA05Y000001iaH0SAI'
        );
        System.Test.stopTest();
        
        System.assertEquals(articleVersion.Title, resArticleVersion.Title);
    }
    
    @isTest
    static void getSyncedVersionForArticleNull() {
        ArticleService articleService = new ArticleService(null, null);
        
        // prepare ArticleSyncDataDAO mock
        
        List<ArticleSyncData__c> dataList = new List<ArticleSyncData__c>();
        
        ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();
        articleSyncDataDAOMock.dataToReturn = dataList;
        
        articleService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
            ArticleSyncDataDAO.class,
            articleSyncDataDAOMock
        );
        
        // test
        
        Knowledge__kav resArticleVersion = null;
        System.Test.startTest();
        resArticleVersion = articleService.getSyncedVersionForArticle(
            'kA05Y000001iaH0SAI'
        );
        System.Test.stopTest();
        
        System.assertEquals(null, resArticleVersion);
    }
    
    @isTest
    static void createTopicsOk() {
        ArticleService articleService = new ArticleService(null, null);
        
        Topic topic = new Topic();
        topic.name = 'Test Topic';
        
        TopicAssignment topicAssignment = new TopicAssignment();
        topicAssignment.topic = topic;
        
        TopicDAOMock topicDAOMock = new TopicDAOMock();
        topicDAOMock.dataToReturn = new List<TopicAssignment>{ topicAssignment };
            
            articleService.topicDAO = (TopicDAO) Test.createStub(
                TopicDAO.class,
                topicDAOMock
            );
        
        ZendeskLabel label = new ZendeskLabel();
        label.name = 'Test';
        
        List<ZendeskLabel> labels = new List<ZendeskLabel>{ label };
            
            ZendeskLabelAPIMock zendeskLabelAPIMock = new ZendeskLabelAPIMock();
        zendeskLabelAPIMock.getLabelsResponse = labels;
        
        articleService.zendeskLabelAPI = (ZendeskLabelAPI) Test.createStub(
            ZendeskLabelAPI.class,
            ZendeskLabelAPIMock
        );
        
        System.Test.startTest();
        articleService.createTopics('kA05Y000001iaH0SAI', 'ZDID');
        System.Test.stopTest();
        
        System.assertEquals(
            ZendeskLabelAPIMock.createLabelCalls,
            topicDAOMock.dataToReturn.size()
        );
    }
    
    @isTest
    static void deleteTopicsOk() {
        ArticleService articleService = new ArticleService(null, null);
        
        ZendeskLabel label = new ZendeskLabel();
        label.name = 'Test';
        
        List<ZendeskLabel> labels = new List<ZendeskLabel>{ label };
            
            ZendeskLabelAPIMock zendeskLabelAPIMock = new ZendeskLabelAPIMock();
        zendeskLabelAPIMock.getLabelsResponse = labels;
        
        articleService.zendeskLabelAPI = (ZendeskLabelAPI) Test.createStub(
            ZendeskLabelAPI.class,
            ZendeskLabelAPIMock
        );
        
        System.Test.startTest();
        articleService.deleteTopics('ZDID');
        System.Test.stopTest();
        
        System.assertEquals(ZendeskLabelAPIMock.getLabelsCalls, 1);
        System.assertEquals(ZendeskLabelAPIMock.deleteLabelCalls, labels.size());
    }
    
    static void existsDraftVersionOfArticleOk() {
        ArticleService articleService = new ArticleService();
        
        // prepare ArticleVersionDAO mock
        
        ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
        articleVersionDAOMock.existsDraftVersionOfArticleResponse = true;
        
        articleService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        // test
        
        Boolean ok = null;
        System.Test.startTest();
        ok = articleService.existsDraftVersionOfArticle('kA05Y000001iaH0SAI');
        System.Test.stopTest();
        
        System.assertEquals(true, ok);
    }
    
    @isTest
    public static void updateArticlePropertiesOk() {
        ArticleService articleService = new ArticleService();
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare SyncDataService mock
        
        ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
        articleSyncData.ZendeskArticleId__c = '1234';
        
        SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();
        syncDataServiceMock.articleSyncData = articleSyncData;
        
        articleService.syncDataService = (SyncDataService) Test.createStub(
            SyncDataService.class,
            syncDataServiceMock
        );
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticle article = new ZendeskArticle();
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        zendeskArticleAPIMock.createArticleResponse = article;
        
        articleService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        ArticleSyncData__c result;
        System.Test.startTest();
        result = articleService.updateArticleProperties(
            'ka05Y000001nqhQQAQ',
            '123',
            true,
            true
        );
        System.Test.stopTest();
        
        System.assertEquals(true, result.ZendeskPromoted__c);
        System.assertEquals(true, result.ZendeskComments__c);
    }
    
    @isTest
    public static void findArticleVersionByIdOk() {
        ArticleService articleService = new ArticleService();
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ArticleVersionDAO mock
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        
        ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
        articleVersionDAOMock.articleVersionToReturn = articleVersion;
        
        articleService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        System.Test.startTest();
        Knowledge__kav result = articleService.findArticleVersionById(
            articleVersion.Id
        );
        System.Test.stopTest();
        
        System.assertEquals(articleVersion.Title, result.Title);
    }
    
    @isTest
    public static void findArticleVersionByIdNull() {
        ArticleService articleService = new ArticleService();
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ArticleVersionDAO mock
        
        ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
        articleVersionDAOMock.articleVersionToReturn = null;
        
        articleService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        GPSystemException e;
        Knowledge__kav result;
        try {
            result = articleService.findArticleVersionById('ka05Y000001nff4QAA');
        } catch (GPSystemException aux) {
            e = aux;
        }
        
        System.assertEquals(null, result);
        System.assertEquals(
            GPSystemException.ARTICLE_VERSION_NOT_FOUND + 'ka05Y000001nff4QAA',
            e.getMessage()
        );
    }
    
    @isTest
    public static void createEmptyArticlesOk() {
        ArticleService articleService = new ArticleService();
        User_Segment__c userSegment = TestDataFactory.createUserSegmentData();
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        articleVersion.User_Segment__c = userSegment.Id;
        update articleVersion;
        articleVersion = [SELECT Id,Title,Details__c,User_Segment__c,Question__c,Answer__c,UrlName,KnowledgeArticleId,
                          User_Segment_Id__c from Knowledge__kav where Id =: articleVersion.id];
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare MediaService mock
        
        MediaServiceMock mediaServiceMock = new MediaServiceMock();
        
        articleService.mediaService = (MediaService) Test.createStub(
            MediaService.class,
            mediaServiceMock
        );
        
        // prepare ArticleVersionDAO mock
        
        ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
        
        articleService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticle article = new ZendeskArticle();
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        zendeskArticleAPIMock.createArticleResponse = article;
        
        articleService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        // prepare ZendeskLabel mock
        
        ZendeskLabel label = new ZendeskLabel();
        label.name = 'Test';
        
        List<ZendeskLabel> labels = new List<ZendeskLabel>{ label };
            
            ZendeskLabelAPIMock zendeskLabelAPIMock = new ZendeskLabelAPIMock();
        zendeskLabelAPIMock.getLabelsResponse = labels;
        
        articleService.zendeskLabelAPI = (ZendeskLabelAPI) Test.createStub(
            ZendeskLabelAPI.class,
            ZendeskLabelAPIMock
        );
        
        // prepare TopicDAO mock
        
        Topic topic = new Topic();
        topic.name = 'Test Topic';
        
        TopicAssignment topicAssignment = new TopicAssignment();
        topicAssignment.topic = topic;
        
        TopicDAOMock topicDAOMock = new TopicDAOMock();
        topicDAOMock.dataToReturn = new List<TopicAssignment>{ topicAssignment };
            
            articleService.topicDAO = (TopicDAO) Test.createStub(
                TopicDAO.class,
                topicDAOMock
            );
        
        // prepare SyncDataService mock
        
        ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
        articleSyncData.ZendeskArticleId__c = '1234';
        
        SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();
        syncDataServiceMock.articleSyncData = articleSyncData;
        
        articleService.syncDataService = (SyncDataService) Test.createStub(
            SyncDataService.class,
            syncDataServiceMock
        );
        
        Map<Long, Long> sectionIdUserSegmentId = new Map<Long, Long>();
        sectionIdUserSegmentId.put(1, 1);
        sectionIdUserSegmentId.put(2, 2);
        
        List<ArticleSyncData__c> result = articleService.createEmptyArticles(
            articleVersion,
            sectionIdUserSegmentId
        );
        
        System.assertEquals(2, result.size());
    }
    
    @isTest
    public static void createEmptyArticlesNull() {
        ArticleService articleService = new ArticleService();
        User_Segment__c userSegment = TestDataFactory.createUserSegmentData();
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        articleVersion.User_Segment__c = userSegment.Id;
        update articleVersion;
        
        articleVersion = [SELECT Id,Title,Details__c,User_Segment__c,Question__c,Answer__c,UrlName,KnowledgeArticleId,
                          User_Segment_Id__c from Knowledge__kav where Id =: articleVersion.id];
        // prepare LogHelper mock 
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ArticleVersionDAO mock
        
        ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
        
        articleService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
            ArticleVersionDAO.class,
            articleVersionDAOMock
        );
        
        // prepare MediaService mock
        
        MediaServiceMock mediaServiceMock = new MediaServiceMock();
        
        articleService.mediaService = (MediaService) Test.createStub(
            MediaService.class,
            mediaServiceMock
        );
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        zendeskArticleAPIMock.createArticleResponse = null;
        
        articleService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        Map<Long, Long> sectionIdUserSegmentId = new Map<Long, Long>();
        sectionIdUserSegmentId.put(1, 1);
        sectionIdUserSegmentId.put(2, 2);
        
        GPSystemException e;
        try {
            List<ArticleSyncData__c> result = articleService.createEmptyArticles(
                articleVersion,
                sectionIdUserSegmentId
            );
        } catch (GPSystemException aux) {
            e = aux;
        }
        
        System.assertEquals(GPSystemException.ARTICLE_CREATE_FAIL, e.getMessage());
    }
    
    @isTest
    public static void cloneSyncStatusesOk() {
        ArticleService articleService = new ArticleService();
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        
        List<ArticleSyncData__c> currentArticleSyncDataList = new List<ArticleSyncData__c>();
        
        ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
        articleSyncData.ZendeskArticleId__c = '1234';
        articleSyncData.ZendeskSectionId__c = '678';
        
        currentArticleSyncDataList.add(articleSyncData);
        
        Test.startTest();       
        List<ArticleSyncData__c> result = articleService.cloneSyncStatuses(
            articleVersion,
            currentArticleSyncDataList
        );
        Test.stopTest();        
        System.assertEquals(1, result.size());
    }
    
    @isTest 
    public static void archiveArticlesOk() {
        ArticleService articleService = new ArticleService();
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        zendeskArticleAPIMock.archiveArticleResponse = true;
        
        articleService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        List<ArticleSyncData__c> currentArticleSyncDataList = TestDataFactory.createSyncDataForArticle(
            articleVersion,
            2,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        
        List<String> result = articleService.archiveArticles(
            articleVersion,
            currentArticleSyncDataList,
            new List<SectionMapping__c>()
        );
        
        System.assertEquals(2, result.size());
    }
    
    @isTest
    public static void archiveArticlesFailed() {
        ArticleService articleService = new ArticleService();
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        zendeskArticleAPIMock.archiveArticleResponse = false;
        
        articleService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        List<ArticleSyncData__c> currentArticleSyncDataList = TestDataFactory.createSyncDataForArticle(
            articleVersion,
            2,
            Enums.SyncStatus.SUCCESS,
            true,
            false,
            '1'
        );
        
        List<String> result = articleService.archiveArticles(
            articleVersion,
            currentArticleSyncDataList,
            new List<SectionMapping__c>()
        );
        
        System.assertEquals(0, result.size());
    }
    
    @isTest
    public static void updateArticleOk() {
        ArticleService articleService = new ArticleService();
        
        // prepare ZendeskTranslationAPI mock
        ZendeskTranslationAPIMock zendeskTranslationAPIMock = new ZendeskTranslationAPIMock();
        zendeskTranslationAPIMock.updateTranslationResponse = new ZendeskTranslation();
        
        articleService.zendeskTranslationAPI = (ZendeskTranslationAPI) Test.createStub(
            ZendeskTranslationAPI.class,
            zendeskTranslationAPIMock
        );
        
        ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
        articleSyncData.ZendeskArticleId__c = '1234';
        
        System.Test.startTest();
        articleService.updateArticle('title', 'body', articleSyncData);
        System.Test.stopTest();
        
        System.assertEquals(
            zendeskTranslationAPIMock.updateTranslationCalls,
            1,
            ''
        );
    }
    
    @isTest
    public static void finishSyncingArticlesOk() {
        ArticleService articleService = new ArticleService();
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        articleService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare QueueFactory mock
        
        QueueFactoryMock queueFactoryMock = new QueueFactoryMock();
        
        articleService.queueFactoryInstance = (QueueFactory) Test.createStub(
            QueueFactory.class,
            queueFactoryMock
        );
        
        List<ArticleSyncData__c> dataList = new List<ArticleSyncData__c>();
        ArticleSyncData__c data = new ArticleSyncData__c();
        data.ArticleVersionId__c = 'ka05Y000001nm30QAA';
        dataList.add(data);
        
        Knowledge__kav articleVersion = new Knowledge__kav();
        articleVersion.Title = 'Synced title';
        
        System.Test.startTest();
        articleService.finishSyncingArticles(articleVersion, dataList, dataList);
        System.Test.stopTest();
        
        System.assertEquals(1, queueFactoryMock.queueArticleSyncCalls);
        System.assertEquals(1, queueFactoryMock.queueDeleteEmbeddedImageCalls);
    }
    
    @isTest
    public static void getArticleBodyTest() {
        ArticleService articleService = new ArticleService();
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        articleVersion.RecordTypeId = Schema.sObjectType.Knowledge__kav.getRecordTypeInfosByName().get('Solution/How-to').getRecordTypeId();
        update articleVersion;
        Test.startTest();
        articleService.getArticleBody(articleVersion);
        Test.stopTest();
    }
    
    @isTest
    public static void getArticleBodyTest1() {
        ArticleService articleService = new ArticleService();
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        articleVersion.RecordTypeId = Schema.sObjectType.Knowledge__kav.getRecordTypeInfosByName().get('FAQ').getRecordTypeId();
        update articleVersion;
        Test.startTest();
        articleService.getArticleBody(articleVersion);
        Test.stopTest();
    }
    
    @isTest
    public static void existsDraftVersionOfArticleTest() {
        ArticleService articleService = new ArticleService();
        
        List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
        Knowledge__kav articleVersion = articles.get(0);
        Test.startTest();
        articleService.existsDraftVersionOfArticle(articleVersion.Id);
        Test.stopTest();
    }
}