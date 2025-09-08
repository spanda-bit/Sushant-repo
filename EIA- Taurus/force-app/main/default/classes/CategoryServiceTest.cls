@isTest(IsParallel=true)
public class CategoryServiceTest {
    @isTest
    static void setOAuthTokenOk() {
        CategoryService categoryService = new CategoryService(null, null);
        CategoryService categoryService1 = new CategoryService();
        ZendeskOAuthToken token = new ZendeskOAuthToken();
        token.full_token = 'MYTOKENVALUE';
        
        System.Test.startTest();
        categoryService.setOAuthToken(token);
        System.Test.stopTest();
        
        System.assertEquals(categoryService.token, token, '');
        System.assertEquals(categoryService.zendeskCategoryAPI.token, token, '');
        System.assertEquals(categoryService.zendeskArticleAPI.token, token, '');
        System.assertEquals(categoryService.zendeskTranslationAPI.token, token, '');
        System.assertEquals(categoryService.zendeskSectionAPI.token, token, '');
        System.assertEquals(categoryService.zendeskUserSegmentAPI.token, token, '');
        System.assertEquals(categoryService.articleService.token, token, '');
    }
    
    @isTest
    static void setUserOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        ZendeskUser user = new ZendeskUser();
        user.email = 'myemail@mail.com';
        
        System.Test.startTest();
        categoryService.setUser(user);
        System.Test.stopTest();
        
        System.assertEquals(categoryService.user, user, '');
        System.assertEquals(categoryService.zendeskCategoryAPI.user, user, '');
        System.assertEquals(categoryService.zendeskArticleAPI.user, user, '');
        System.assertEquals(categoryService.zendeskTranslationAPI.user, user, '');
        System.assertEquals(categoryService.zendeskSectionAPI.user, user, '');
        System.assertEquals(categoryService.zendeskUserSegmentAPI.user, user, '');
        //System.assertEquals(categoryService.articleService.user, user, '');
    }
    
    @isTest
    static void listForSection() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        
        ZendeskArticle zendeskArticle = new ZendeskArticle();
        zendeskArticle.id = 1234;
        zendeskArticle.title = 'title';
        
        zendeskArticleAPIMock.createArticleResponse = zendeskArticle;
        
        categoryService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        System.Test.startTest();
        List<ZendeskArticle> zendeskArticles = categoryService.listForSection(567);
        System.Test.stopTest();
        
        System.assertEquals(zendeskArticles[0].id, zendeskArticle.id, '');
        System.assertEquals(zendeskArticles[0].title, zendeskArticle.title, '');
    }
    
    @isTest
    static void updateArticlePositionOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare ZendeskArticleAPI mock
        
        ZendeskArticleAPIMock zendeskArticleAPIMock = new ZendeskArticleAPIMock();
        
        categoryService.zendeskArticleAPI = (ZendeskArticleAPI) Test.createStub(
            ZendeskArticleAPI.class,
            zendeskArticleAPIMock
        );
        
        // prepare params
        
        Map<Long, Integer> articlePositions = new Map<Long, Integer>();
        articlePositions.put(1234, 1);
        articlePositions.put(5678, 2);
        
        System.Test.startTest();
        categoryService.updateArticlePosition(articlePositions);
        System.Test.stopTest();
        
        System.assertEquals(zendeskArticleAPIMock.updateArticleCalls, 2, '');
    }
    
    @isTest
    static void getCategoryIdOk() {
        String categoryLabel = 'Professionals Help Center';
        ZendeskCategory category = new ZendeskCategory();
        category.id = 1000;
        category.name = 'Professionals Help Center';
        List<ZendeskCategory> categories = new List<ZendeskCategory>{ category };
            
            CategoryService categoryService = new CategoryService(null, null);
        Long categoryId = categoryService.getCategoryId(categoryLabel, categories);
        
        System.assertEquals(category.id, categoryId, '');
    }
    
    @isTest
    static void getCategoryIdNotFound() {
        String categoryLabel = 'Customers Help Center';
        ZendeskCategory category = new ZendeskCategory();
        category.id = 1000;
        category.name = 'Professionals Help Center';
        List<ZendeskCategory> categories = new List<ZendeskCategory>{ category };
            
            CategoryService categoryService = new CategoryService(null, null);
        Long categoryId = categoryService.getCategoryId(categoryLabel, categories);
        
        System.assertEquals(null, categoryId, '');
    }
    
    @isTest
    static void getSectionIdOk() {
        String sectionLabel = 'Using Help Center';
        Long categoryId = 1000;
        ZendeskSection section = new ZendeskSection();
        section.id = 2000;
        section.category_id = 1000;
        section.name = 'Using Help Center';
        List<ZendeskSection> sections = new List<ZendeskSection>{ section };
            
            CategoryService categoryService = new CategoryService(null, null);
        Long sectionId = categoryService.getSectionId(
            categoryId,
            sectionLabel,
            sections
        );
        
        System.assertEquals(section.id, sectionId, '');
    }
    
    @isTest
    static void getSectionIdNotFound() {
        String sectionLabel = 'Welcome Guide';
        Long categoryId = 1000;
        ZendeskSection section = new ZendeskSection();
        section.id = 2000;
        section.category_id = 1000;
        section.name = 'Using Help Center';
        List<ZendeskSection> sections = new List<ZendeskSection>{ section };
            
            CategoryService categoryService = new CategoryService(null, null);
        Long sectionId = categoryService.getSectionId(
            categoryId,
            sectionLabel,
            sections
        );
        
        System.assertEquals(null, sectionId, '');
    }
    
    @isTest
    static void getUserSegmentIdOk() {
        String categoryLabel = 'Customers Help Center';
        ZendeskUserSegment userSegment = new ZendeskUserSegment();
        userSegment.id = 2000;
        userSegment.name = 'Customers Help Center';
        List<ZendeskUserSegment> userSegments = new List<ZendeskUserSegment>{
            userSegment
                };
                    
                    CategoryService categoryService = new CategoryService(null, null);
        System.Test.startTest();
        Long userSegmentId = categoryService.getUserSegmentId(
            categoryLabel,
            userSegments
        );
        System.Test.stopTest();
        
        System.assertEquals(userSegment.id, userSegmentId, '');
    }
    
    @isTest
    static void getCategorizationsForArticleOk() {
        // prepare DataCategoryDAO mock
        
        Knowledge__DataCategorySelection dataCategory = new Knowledge__DataCategorySelection();
        dataCategory.DataCategoryGroupName = 'External';
        dataCategory.DataCategoryName = 'Welcome_Guide';
        List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>{
            dataCategory
                };
                    
                    CategoryService.Categorization categorization = new CategoryService.Categorization();
        categorization.categoryLabel = 'Customers Help Center';
        categorization.sectionLabel = 'Welcome Guide';
        
        DataCategoryDAOMock dataCategoryDAOMock = new DataCategoryDAOMock();
        dataCategoryDAOMock.dataCategoriesToReturn = dataCategories;
        dataCategoryDAOMock.getCategorizationResponse = categorization;
        
        CategoryService categoryService = new CategoryService(null, null);
        
        categoryService.dataCategoryDAO = (DataCategoryDAO) Test.createStub(
            DataCategoryDAO.class,
            dataCategoryDAOMock
        );
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            LogHelperMock
        );
        
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategory category = new ZendeskCategory();
        category.id = 1000;
        category.name = 'Customers Help Center';
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>();
        zendeskCategoryAPIMock.getCategoriesResponse.add(category);
        
        categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
            ZendeskCategoryAPI.class,
            zendeskCategoryAPIMock
        );
        
        // prepare ZendeskSectionAPI mock
        
        ZendeskSection section = new ZendeskSection();
        section.id = 2000;
        section.category_id = category.id;
        section.name = 'Welcome Guide';
        
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>();
        zendeskSectionAPIMock.getSectionsResponse.add(section);
        
        categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
            ZendeskSectionAPI.class,
            zendeskSectionAPIMock
        );
        
        List<CategoryService.Categorization> categorizations = new List<CategoryService.Categorization>{
            categorization
                };
                    
                    List<CategoryService.Categorization> result = categoryService.getCategorizationsForArticle(
                        'kA05Y000001iZE0SAM',
                        false
                    );
        
        System.assertEquals(
            categorizations[0].categoryId,
            result[0].categoryId,
            ''
        );
        System.assertEquals(categorizations[0].sectionId, result[0].sectionId, '');
        System.assertEquals(
            categorizations[0].categoryLabel,
            result[0].categoryLabel,
            ''
        );
        System.assertEquals(
            categorizations[0].sectionLabel,
            result[0].sectionLabel,
            ''
        );
        System.assertEquals(
            categorizations[0].sectionName,
            result[0].sectionName,
            ''
        );
    }
    
    @isTest
    static void checkArticleCategoriesOk() {
        String ARTICLE_VERSION_ID = 'ka05Y000001nff4QAA';
        String ZENDESK_ARTICLE_ID = '1234';
        String GROUP_LABEL = 'External';
        String CATEGORY_LABEL = 'Customers Help Center';
        String CATEGORY_NAME = 'Customers_Help_Center';
        Long CATEGORY_ID = 1000;
        String SECTION_LABEL = 'Welcome Guide';
        String SECTION_ID = '2000';
        
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            LogHelperMock
        );
        
        // prepare ArticleService mock
        
        Knowledge__kav articleVersion = new Knowledge__kav();
        articleVersion.Id = ARTICLE_VERSION_ID;
        
        ArticleServiceMock articleServiceMock = new ArticleServiceMock();
        articleServiceMock.articleVersion = articleVersion;
        
        categoryService.articleService = (ArticleService) Test.createStub(
            ArticleService.class,
            articleServiceMock
        );
        
        // prepare SyncDataService mock
        
        List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();
        ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
        articleSyncData.ZendeskArticleId__c = ZENDESK_ARTICLE_ID;
        articleSyncData.ZendeskSectionId__c = SECTION_ID;
        articleSyncDataList.add(articleSyncData);
        
        SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();
        syncDataServiceMock.articleSyncDataList = articleSyncDataList;
        
        categoryService.syncDataService = (SyncDataService) Test.createStub(
            SyncDataService.class,
            syncDataServiceMock
        );
        
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategory category = new ZendeskCategory();
        category.id = CATEGORY_ID;
        category.name = CATEGORY_LABEL;
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>();
        zendeskCategoryAPIMock.getCategoriesResponse.add(category);
        
        categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
            ZendeskCategoryAPI.class,
            zendeskCategoryAPIMock
        );
        
        // prepare ZendeskSectionAPI mock
        
        ZendeskSection section = new ZendeskSection();
        section.id = Long.valueOf(SECTION_ID);
        section.category_id = CATEGORY_ID;
        section.name = SECTION_LABEL;
        
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>();
        zendeskSectionAPIMock.getSectionsResponse.add(section);
        
        categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
            ZendeskSectionAPI.class,
            zendeskSectionAPIMock
        );
        
        // prepare DataCategoryDAO mock
        
        Knowledge__DataCategorySelection dataCategory = new Knowledge__DataCategorySelection();
        dataCategory.DataCategoryGroupName = GROUP_LABEL;
        dataCategory.DataCategoryName = SECTION_LABEL;
        List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>{
            dataCategory
                };
                    
                    CategoryService.Categorization categorization = new CategoryService.Categorization();
        categorization.categoryLabel = CATEGORY_LABEL;
        categorization.categoryName = CATEGORY_NAME;
        categorization.sectionLabel = SECTION_LABEL;
        
        DataCategoryDAOMock dataCategoryDAOMock = new DataCategoryDAOMock();
        dataCategoryDAOMock.dataCategoriesToReturn = dataCategories;
        dataCategoryDAOMock.getCategorizationResponse = categorization;
        
        categoryService.dataCategoryDAO = (DataCategoryDAO) Test.createStub(
            DataCategoryDAO.class,
            dataCategoryDAOMock
        );
        
        // prepare SectionMappingDAO
        
        SectionMappingDAOMock sectionMappingDAOMock = new SectionMappingDAOMock();
        SectionMapping__c sectionMapping = new SectionMapping__c();
        sectionMapping.CategoryName__c = CATEGORY_NAME;
        sectionMapping.ZendeskSectionId__c = SECTION_ID;
        sectionMappingDAOMock.sectionToReturn = sectionMapping;
        
        categoryService.sectionMappingDAO = (SectionMappingDAO) Test.createStub(
            SectionMappingDAO.class,
            sectionMappingDAOMock
        );
        
        // test
        Boolean result = categoryService.checkArticleCategories(ARTICLE_VERSION_ID);
        System.assertEquals(false, result, '');
    }
    
    @isTest
    static void articleHasExternalCategoriesTrue() {
        String ARTICLE_VERSION_ID = 'ka05Y000001nff4QAA';
        
        // prepare DataCategoryDAO mock
        
        Knowledge__DataCategorySelection dataCategory = new Knowledge__DataCategorySelection();
        dataCategory.DataCategoryGroupName = 'External';
        dataCategory.DataCategoryName = 'Welcome_Guide';
        List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>{
            dataCategory
                };
                    
                    DataCategoryDAOMock dataCategoryDAOMock = new DataCategoryDAOMock();
        dataCategoryDAOMock.dataCategoriesToReturn = dataCategories;
        
        CategoryService categoryService = new CategoryService(null, null);
        
        categoryService.dataCategoryDAO = (DataCategoryDAO) Test.createStub(
            DataCategoryDAO.class,
            dataCategoryDAOMock
        );
        
        Boolean hasExternal = categoryService.articleHasExternalCategories(
            ARTICLE_VERSION_ID
        );
        
        System.assertEquals(hasExternal, true, '');
    }
    
    @isTest
    static void articleHasExternalCategoriesFalse() {
        String ARTICLE_VERSION_ID = 'ka05Y000001nff4QAA';
        
        // prepare DataCategoryDAO mock
        
        Knowledge__DataCategorySelection dataCategory = new Knowledge__DataCategorySelection();
        dataCategory.DataCategoryGroupName = 'Internal';
        dataCategory.DataCategoryName = 'Welcome_Guide';
        List<Knowledge__DataCategorySelection> dataCategories = new List<Knowledge__DataCategorySelection>{
            dataCategory
                };
                    
                    DataCategoryDAOMock dataCategoryDAOMock = new DataCategoryDAOMock();
        dataCategoryDAOMock.dataCategoriesToReturn = dataCategories;
        
        CategoryService categoryService = new CategoryService(null, null);
        
        categoryService.dataCategoryDAO = (DataCategoryDAO) Test.createStub(
            DataCategoryDAO.class,
            dataCategoryDAOMock
        );
        
        Boolean hasExternal = categoryService.articleHasExternalCategories(
            ARTICLE_VERSION_ID
        );
        
        System.assertEquals(hasExternal, false, '');
    }
    
    @isTest
    static void deleteSectionsOk() {
        CategoryService categoryService = new CategoryService(null, null);
        SectionMapping__c sectionMappingRec = new SectionMapping__c(SectionName__c = 'Welcome_to_G_P',SubSectionName__c ='Getting_Started_with_G_P',ZendeskSectionId__c = '123',ZendeskSubSectionId__c='1234');
        insert sectionMappingRec;
        // prepare SectionMappingDAOMock
        
        SectionMappingDAOMock sectionMappingDAOMock = new SectionMappingDAOMock();
        SectionMapping__c sectionMapping = new SectionMapping__c();
        sectionMapping.SectionName__c = 'Welcome_Guide';
        sectionMapping.ZendeskSectionId__c = '1111';
        sectionMappingDAOMock.getAllSectionMappingsReturn = new List<SectionMapping__c>{
            sectionMapping
                };
                    
                    categoryService.sectionMappingDAO = (SectionMappingDAO) Test.createStub(
                        SectionMappingDAO.class,
                        sectionMappingDAOMock
                    );
        
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategory category = new ZendeskCategory();
        category.id = 1111;
        category.name = 'Customers Help Center';
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>();
        zendeskCategoryAPIMock.getCategoriesResponse.add(category);
        
        categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
            ZendeskCategoryAPI.class,
            zendeskCategoryAPIMock
        );
        
        // prepare zendeskUserSegmentAPI mock
        
        ZendeskUserSegment user_segment = new ZendeskUserSegment();
        user_segment.id = 1111;
        user_segment.name = 'Customers';
        
        ZendeskUserSegmentAPIMock zendeskUserSegmentAPIMock = new ZendeskUserSegmentAPIMock();
        zendeskUserSegmentAPIMock.getUserSegmentsResponse = new List<ZendeskUserSegment>();
        zendeskUserSegmentAPIMock.getUserSegmentsResponse.add(user_segment);
        
        categoryService.zendeskUserSegmentAPI = (ZendeskUserSegmentAPI) Test.createStub(
            ZendeskUserSegmentAPI.class,
            zendeskUserSegmentAPIMock
        );
        
        // prepare ZendeskSectionAPI
        
        ZendeskSection section = new ZendeskSection();
        section.id = 1111;
        section.category_id = 1111;
        section.name = 'Welcome Guide';
        
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        zendeskSectionAPIMock.deleteSectionResponse = true;
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>();
        zendeskSectionAPIMock.getSectionsResponse.add(section);
        
        categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
            ZendeskSectionAPI.class,
            zendeskSectionAPIMock
        );
        
        // articleSyncDataDAO
        ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();
        
        ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
        articleSyncData.KnowledgeArticleId__c = 'ka05Y000001nff4QAA';
        articleSyncData.ArticleVersionId__c = 'ka05Y000001nff4QAA';
        articleSyncData.ZendeskSectionId__c = '1';
        articleSyncData.ZendeskArticleId__c = '1';
        
        articleSyncDataDAOMock.dataToReturn.add(articleSyncData);
        
        categoryService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
            ArticleSyncDataDAO.class,
            articleSyncDataDAOMock
        );
        
        // prepare ArticleService mock
        
        Knowledge__kav articleVersion = new Knowledge__kav();
        articleVersion.Title = 'This is the article\'s title';
        articleVersion.Question__c = 'A very useful question for the company members';
        articleVersion.Answer__c = 'The very well explained answer.';
        articleVersion.UrlName = 'unit-test-article';
        
        ArticleServiceMock articleServiceMock = new ArticleServiceMock();
        articleServiceMock.articleVersion = articleVersion;
        articleServiceMock.createEmptyArticleResponse = articleSyncData;
        
        categoryService.articleService = (ArticleService) Test.createStub(
            ArticleService.class,
            articleServiceMock
        );
        
        // prepare SyncDataService mock
        
        SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();
        syncDataServiceMock.articleSyncDataList.add(articleSyncData);
        
        categoryService.syncDataService = (SyncDataService) Test.createStub(
            SyncDataService.class,
            syncDataServiceMock
        );
        
        Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO
        
        System.Test.startTest();
        CategoryService.DeleteSectionsResponse deleteSectionsResponse = categoryService.deleteSections(
            articleVersionId,
            new List<SectionMapping__c>{sectionMappingRec}
        );
        System.Test.stopTest();
        
        System.assertEquals(
            deleteSectionsResponse.sectionMappingsToDelete.get(0).SectionName__c,
            sectionMapping.SectionName__c,
            ''
        );
        System.assertEquals(
            deleteSectionsResponse.syncDataListToDelete.get(0).ArticleVersionId__c,
            articleSyncData.ArticleVersionId__c,
            ''
        );
    }
    
    @isTest
    static void upsertSectionMappingsOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare SectionMappingDAO mock
        
        SectionMappingDAOMock sectionMappingDAOMock = new SectionMappingDAOMock();
        
        categoryService.sectionMappingDAO = (SectionMappingDAO) Test.createStub(
            SectionMappingDAO.class,
            sectionMappingDAOMock
        );
        
        // prepare params
        
        List<SectionMapping__c> sectionMappings = new List<SectionMapping__c>();
        
        SectionMapping__c sectionMapping1 = new SectionMapping__c();
        sectionMappings.add(sectionMapping1);
        
        SectionMapping__c sectionMapping2 = new SectionMapping__c();
        sectionMappings.add(sectionMapping2);
        
        System.Test.startTest();
        categoryService.upsertSectionMappings(sectionMappings);
        System.Test.stopTest();
        
        System.assertEquals(sectionMappingDAOMock.upsertSectionMappingCalls, 2, '');
    }
    
    @isTest
    static void deleteSectionMappingsOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare SectionMappingDAO mock
        
        SectionMappingDAOMock sectionMappingDAOMock = new SectionMappingDAOMock();
        
        categoryService.sectionMappingDAO = (SectionMappingDAO) Test.createStub(
            SectionMappingDAO.class,
            sectionMappingDAOMock
        );
        
        // prepare params
        
        List<SectionMapping__c> sectionMappings = new List<SectionMapping__c>();
        
        SectionMapping__c sectionMapping1 = new SectionMapping__c();
        sectionMappings.add(sectionMapping1);
        
        SectionMapping__c sectionMapping2 = new SectionMapping__c();
        sectionMappings.add(sectionMapping2);
        
        System.Test.startTest();
        categoryService.deleteSectionMappings(sectionMappings);
        System.Test.stopTest();
        
        System.assertEquals(sectionMappingDAOMock.deleteSectionMappingCalls, 2, '');
    }
    
    @isTest
    static void createSectionOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare params
        Long categoryId = 123;
        String sectionLabel = 'Welcome guide';
        
        // prepare ZendeskSectionAPI mock
        
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        
        ZendeskSection zendeskSection = new ZendeskSection();
        zendeskSection.category_id = categoryId;
        zendeskSection.name = sectionLabel;
        zendeskSectionAPIMock.sectionResponse = zendeskSection;
        
        categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
            ZendeskSectionAPI.class,
            zendeskSectionAPIMock
        );
        
        System.Test.startTest();
        ZendeskSection response = categoryService.createSection(
            categoryId,
            sectionLabel
        );
        System.Test.stopTest();
        
        System.assertEquals(response.category_id, categoryId, '');
        System.assertEquals(response.name, sectionLabel, '');
    }
    
    @isTest
    static void createSectionFail() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare params
        Long categoryId = 123;
        String sectionLabel = 'Welcome guide';
        
        // prepare ZendeskSectionAPI mock
        
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        
        zendeskSectionAPIMock.sectionResponse = null;
        
        categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
            ZendeskSectionAPI.class,
            zendeskSectionAPIMock
        );
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        ZendeskSection response = categoryService.createSection(
            categoryId,
            sectionLabel
        );
        System.Test.stopTest();
        
        System.assertEquals(response, null, '');
    }
    
    @isTest
    static void updateSectionLabelOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare params
        Long sectionId = 123;
        String sectionLabel = 'Welcome guide';
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ZendeskTranslationAPI mock
        ZendeskTranslationAPIMock zendeskTranslationAPIMock = new ZendeskTranslationAPIMock();
        
        ZendeskTranslation zendeskTranslation = new ZendeskTranslation();
        zendeskTranslation.title = sectionLabel;
        zendeskTranslationAPIMock.updateSectionTranslationResponse = zendeskTranslation;
        
        categoryService.zendeskTranslationAPI = (ZendeskTranslationAPI) Test.createStub(
            ZendeskTranslationAPI.class,
            zendeskTranslationAPIMock
        );
        
        System.Test.startTest();
        Boolean updateOk = categoryService.updateSectionLabel(
            sectionId,
            sectionLabel
        );
        System.Test.stopTest();
        
        System.assertEquals(true, updateOk, '');
    }
    
    @isTest
    static void updateSectionLabelFail() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare params
        Long sectionId = 123;
        String sectionLabel = 'Welcome guide';
        
        // prepare LogHelper mock
        
        LogHelperMock logHelperMock = new LogHelperMock();
        
        categoryService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        // prepare ZendeskTranslationAPI mock
        ZendeskTranslationAPIMock zendeskTranslationAPIMock = new ZendeskTranslationAPIMock();
        
        zendeskTranslationAPIMock.updateSectionTranslationResponse = null;
        
        categoryService.zendeskTranslationAPI = (ZendeskTranslationAPI) Test.createStub(
            ZendeskTranslationAPI.class,
            zendeskTranslationAPIMock
        );
        
        System.Test.startTest();
        Boolean updateOk = categoryService.updateSectionLabel(
            sectionId,
            sectionLabel
        );
        System.Test.stopTest();
        
        System.assertEquals(false, updateOk, '');
    }
    
    @isTest
    static void updateCategoriesOk() {
        CategoryService categoryService = new CategoryService(null, null);
        
        // prepare ZendeskSectionAPI mock
        List<ZendeskSection> zendeskSectionList = new List<ZendeskSection>();
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        
        ZendeskSection zendeskSection = new ZendeskSection();
        zendeskSection.category_id = 123;
         zendeskSection.id = 1234;
        zendeskSection.name = 'Welcome Guide';
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>{
            zendeskSection
                };
      
                    categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
                        ZendeskSectionAPI.class,
                        zendeskSectionAPIMock
                    );
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        
        ZendeskCategory zendeskCategory = new ZendeskCategory();
        zendeskCategory.id = 123;
        zendeskCategory.name = 'Professional Help Center';
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>{
            zendeskCategory
                };
                    
                    categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
                        ZendeskCategoryAPI.class,
                        zendeskCategoryAPIMock
                    );
        System.Test.startTest();
        List<SectionMapping__c> response = categoryService.updateCategories();
        System.Test.stopTest();
    }
    
    @isTest
    static void updateCategoriesOkTest() {
        CategoryService categoryService = new CategoryService(null, null);
        SectionMapping__c sectionMapping = new SectionMapping__c(SubSectionName__c = 'Welcome_to_G_P',ZendeskSubSectionId__c = '1234',ZendeskSectionId__c = '123');
        insert sectionMapping;
        // prepare ZendeskSectionAPI mock
        List<ZendeskSection> zendeskSectionList = new List<ZendeskSection>();
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        
        ZendeskSection zendeskSection = new ZendeskSection();
        zendeskSection.category_id = 123;
         zendeskSection.id = 123;
        zendeskSection.name = 'Welcome to G P';
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>{
            zendeskSection
                };
      
                    categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
                        ZendeskSectionAPI.class,
                        zendeskSectionAPIMock
                    );
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        
        ZendeskCategory zendeskCategory = new ZendeskCategory();
        zendeskCategory.id = 123;
        zendeskCategory.name = 'Customer Help Center';
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>{
            zendeskCategory
                };
                    
                    categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
                        ZendeskCategoryAPI.class,
                        zendeskCategoryAPIMock
                    );
        System.Test.startTest();
        List<SectionMapping__c> response = categoryService.updateCategories();
        System.Test.stopTest();
    }
    @isTest
    static void updateCategoriesOkSubSecnull() {
        CategoryService categoryService = new CategoryService(null, null);
        SectionMapping__c sectionMapping = new SectionMapping__c(SectionName__c = 'Customer_Invoices',ZendeskSectionId__c = '123');
        insert sectionMapping;
        // prepare ZendeskSectionAPI mock
        List<ZendeskSection> zendeskSectionList = new List<ZendeskSection>();
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        
        ZendeskSection zendeskSection = new ZendeskSection();
        zendeskSection.category_id = 123;
         zendeskSection.id = 123;
        zendeskSection.name = 'Invoices';
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>{
            zendeskSection
                };
      
                    categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
                        ZendeskSectionAPI.class,
                        zendeskSectionAPIMock
                    );
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        
        ZendeskCategory zendeskCategory = new ZendeskCategory();
        zendeskCategory.id = 123;
        zendeskCategory.name = 'Customer Help Center';
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>{
            zendeskCategory
                };
                    
                    categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
                        ZendeskCategoryAPI.class,
                        zendeskCategoryAPIMock
                    );
        System.Test.startTest();
        List<SectionMapping__c> response = categoryService.updateCategories();
        System.Test.stopTest();
    }
    
    @isTest
    static void updateCategoriesOkSecAndSubSecNotNull() {
       
        CategoryService categoryService = new CategoryService(null, null);
        List<SectionMapping__c> listsectionMapping = new List<SectionMapping__c>();
        SectionMapping__c sectionMapping = new SectionMapping__c(SectionName__c = 'Welcome_to_G_P', ZendeskSectionId__c = '123');
        SectionMapping__c sectionMapping1 = new SectionMapping__c(SectionName__c = 'Welcome_to_G_P',SubSectionName__c ='Customer_Invoices',ZendeskSectionId__c = '123',ZendeskSubSectionId__c='1234');
        listsectionMapping.add(sectionMapping);
        listsectionMapping.add(sectionMapping1);
        insert listsectionMapping;
        // prepare ZendeskSectionAPI mock
        List<ZendeskSection> zendeskSectionList = new List<ZendeskSection>();
        ZendeskSectionAPIMock zendeskSectionAPIMock = new ZendeskSectionAPIMock();
        
        ZendeskSection zendeskSection = new ZendeskSection();
        zendeskSection.category_id = 123;
         zendeskSection.id = 123;
        zendeskSection.name = 'Invoices';
        zendeskSectionAPIMock.getSectionsResponse = new List<ZendeskSection>{
            zendeskSection
                };
      
                    categoryService.zendeskSectionAPI = (ZendeskSectionAPI) Test.createStub(
                        ZendeskSectionAPI.class,
                        zendeskSectionAPIMock
                    );
        // prepare ZendeskCategoryAPI mock
        
        ZendeskCategoryAPIMock zendeskCategoryAPIMock = new ZendeskCategoryAPIMock();
        
        ZendeskCategory zendeskCategory = new ZendeskCategory();
        zendeskCategory.id = 123;
        zendeskCategory.name = 'Customer Help Center';
        zendeskCategoryAPIMock.getCategoriesResponse = new List<ZendeskCategory>{
            zendeskCategory
                };
                    
                    categoryService.zendeskCategoryAPI = (ZendeskCategoryAPI) Test.createStub(
                        ZendeskCategoryAPI.class,
                        zendeskCategoryAPIMock
                    );
         String sectionLabel = 'Welcome guide';
        
        // prepare ZendeskTranslationAPI mock
        ZendeskTranslationAPIMock zendeskTranslationAPIMock = new ZendeskTranslationAPIMock();
        
        ZendeskTranslation zendeskTranslation = new ZendeskTranslation();
        zendeskTranslation.title = sectionLabel;
        zendeskTranslationAPIMock.updateSectionTranslationResponse = zendeskTranslation;
        
        categoryService.zendeskTranslationAPI = (ZendeskTranslationAPI) Test.createStub(
            ZendeskTranslationAPI.class,
            zendeskTranslationAPIMock
        );
        System.Test.startTest();
        List<SectionMapping__c> response = categoryService.updateCategories();
        System.Test.stopTest();
    }   
}