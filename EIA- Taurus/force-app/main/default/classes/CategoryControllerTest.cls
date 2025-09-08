@isTest(IsParallel=true)
public with sharing class CategoryControllerTest {
	private static EventHelperMock eventHelperMock = new EventHelperMock();

	private static void setup() {
		// prepare SetupService mock

		CategoryController.setupService = (SetupService) Test.createStub(SetupService.class, new SetupServiceMock());

		// prepare LogHelper mock

		LogHelperMock logHelperMock = new LogHelperMock();

		CategoryController.logHelperInstance = (LogHelper) Test.createStub(LogHelper.class, LogHelperMock);
	}

	@isTest
	static void getCategoryOrderedArticlesOk() {
		setup();

		ZendeskArticle article = new ZendeskArticle();
		article.id = 12345;

		// prepare CategoryService mock
		CategoryService.Categorization getCategorizationResponse = new CategoryService.Categorization();
		getCategorizationResponse.categoryLabel = 'Customers Help Center';
		getCategorizationResponse.sectionLabel = 'Welcome Guide';
		getCategorizationResponse.sectionId = 1;

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.getCategorizationResponse = getCategorizationResponse;
		categoryServiceMock.getCategoryIdResponse = 1000;
		categoryServiceMock.getSectionIdResponse = 1000;
		categoryServiceMock.articles = new List<ZendeskArticle>{ article };

		CategoryController.categoryService = (CategoryService) Test.createStub(categoryService.class, categoryServiceMock);

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.getCategoryOrderedArticles(articleVersionId);
		System.Test.stopTest();

		ArticleOrderDTO dto = new ArticleOrderDTO();
		Map<String, Map<String, List<ZendeskArticle>>> articlesByCategoryAndSection = new Map<String, Map<String, List<ZendeskArticle>>>();
		Map<String, List<ZendeskArticle>> articlesBySection = new Map<String, List<ZendeskArticle>>();
		articlesBySection.put(
			categoryServiceMock.getCategorizationResponse.sectionLabel,
			new List<ZendeskArticle>{ article }
		);
		articlesByCategoryAndSection.put(categoryServiceMock.getCategorizationResponse.categoryLabel, articlesBySection);
		dto.articles = articlesByCategoryAndSection;
		dto.show = true;

		System.assertEquals(response.ok, true, '');
		String articleJson = (String) response.successObject;
		System.assertEquals(JSON.serialize(dto), articleJson, '');
	}

	@isTest
	static void getCategoryOrderedArticlesGenericException() {
		setup();

		// prepare CategoryService mock
		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.returnGenericException = true;

		CategoryController.categoryService = (CategoryService) Test.createStub(categoryService.class, categoryServiceMock);

		GenericResponse response = new GenericResponse();

		System.Test.startTest();
		response = CategoryController.getCategoryOrderedArticles('ka05Y000001nff4QAA');
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, CustomMessages.GENERIC_GET_ORDERED_ARTICLES_FAIL, '');
	}

	@isTest
	static void getCategoryOrderedArticlesUserException() {
		setup();

		// prepare CategoryService mock
		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.returnGPUserException = true;
		categoryServiceMock.gpUserExceptionMessage = 'Some specific message for the user';

		CategoryController.categoryService = (CategoryService) Test.createStub(categoryService.class, categoryServiceMock);

		GenericResponse response = new GenericResponse();

		System.Test.startTest();
		response = CategoryController.getCategoryOrderedArticles('ka05Y000001nff4QAA');
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, categoryServiceMock.gpUserExceptionMessage, '');
	}

	@isTest
	static void updateArticlePositionsOk() {
		setup();

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();

		CategoryController.categoryService = (CategoryService) Test.createStub(categoryService.class, categoryServiceMock);

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		Map<Long, Integer> positions = new Map<Long, Integer>();

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.updateArticlePositions(positions);
		System.Test.stopTest();

		System.assertEquals(response.ok, true, '');
		System.assertEquals(categoryServiceMock.updateArticlePostionCalledCount, 1, '');
	}

	@isTest
	static void updateArticlePositionsGenericException() {
		setup();

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.returnGenericException = true;

		CategoryController.categoryService = (CategoryService) Test.createStub(categoryService.class, categoryServiceMock);

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		Map<Long, Integer> positions = new Map<Long, Integer>();

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.updateArticlePositions(positions);
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, CustomMessages.GENERIC_UPDATE_ARTICLE_POSITIONS_FAIL, '');
	}

	@isTest
	static void updateArticlePositionsUserException() {
		setup();

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.returnGPUserException = true;
		categoryServiceMock.gpUserExceptionMessage = 'Some specific message for the user';

		CategoryController.categoryService = (CategoryService) Test.createStub(categoryService.class, categoryServiceMock);

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		Map<Long, Integer> positions = new Map<Long, Integer>();

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.updateArticlePositions(positions);
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, categoryServiceMock.gpUserExceptionMessage, '');
	}

	@isTest
	static void getArticlePropertiesOk() {
		setup();

		// prepare CategoryService mock

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();

		CategoryService.Categorization getCategorizationResponse = new CategoryService.Categorization();
		getCategorizationResponse.categoryLabel = 'Customers Help Center';
		getCategorizationResponse.sectionLabel = 'Welcome Guide';
		getCategorizationResponse.sectionId = 1;

		categoryServiceMock.getCategorizationResponse = getCategorizationResponse;

		CategoryController.categoryService = (CategoryService) Test.createStub(CategoryService.class, categoryServiceMock);

		// prepare SyncDataService mock

		SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

		ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
		articleSyncData.ZendeskPromoted__c = true;
		articleSyncData.ZendeskComments__c = true;

		syncDataServiceMock.articleSyncData = articleSyncData;

		CategoryController.syncDataService = (SyncDataService) Test.createStub(SyncDataService.class, syncDataServiceMock);

		//

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.getArticleProperties(articleVersionId);
		System.Test.stopTest();

		// expected output

		ArticleAllPropertiesDTO articleAllPropertiesDTO = new ArticleAllPropertiesDTO();
		articleAllPropertiesDTO.show = true;
		articleAllPropertiesDTO.articlePropertiesByCategory = new Map<String, List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>>();

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> articlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();
		ArticleAllPropertiesDTO.ArticlePropertiesDTO articleProperties = new ArticleAllPropertiesDTO.ArticlePropertiesDTO();
		articleProperties.sectionId = 1;
		articleProperties.sectionLabel = 'Welcome Guide';
		articleProperties.promoted = true;
		articleProperties.comments = true;
		articlePropertiesList.add(articleProperties);

		articleAllPropertiesDTO.articlePropertiesByCategory.put('Customers Help Center', articlePropertiesList);

		System.assertEquals(response.ok, true, '');
		String articleAllPropertiesDTOString = (String) response.successObject;
		System.assertEquals(Json.serialize(articleAllPropertiesDTO), articleAllPropertiesDTOString);
	}

	@isTest
	static void getArticlePropertiesGenericException() {
		setup();

		// prepare CategoryService mock

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.returnGenericException = true;

		CategoryController.categoryService = (CategoryService) Test.createStub(CategoryService.class, categoryServiceMock);

		// prepare SyncDataService mock

		SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

		ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
		articleSyncData.ZendeskPromoted__c = true;
		articleSyncData.ZendeskComments__c = true;

		syncDataServiceMock.articleSyncData = articleSyncData;

		CategoryController.syncDataService = (SyncDataService) Test.createStub(SyncDataService.class, syncDataServiceMock);

		//

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.getArticleProperties(articleVersionId);
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, CustomMessages.GENERIC_GET_ARTICLE_PROPERTIES_FAIL, '');
	}

	@isTest
	static void getArticlePropertiesUserException() {
		setup();

		// prepare CategoryService mock

		CategoryServiceMock categoryServiceMock = new CategoryServiceMock();
		categoryServiceMock.returnGPUserException = true;
		categoryServiceMock.gpUserExceptionMessage = 'Some specific message for the user';

		CategoryController.categoryService = (CategoryService) Test.createStub(CategoryService.class, categoryServiceMock);

		// prepare SyncDataService mock

		SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

		ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
		articleSyncData.ZendeskPromoted__c = true;
		articleSyncData.ZendeskComments__c = true;

		syncDataServiceMock.articleSyncData = articleSyncData;

		CategoryController.syncDataService = (SyncDataService) Test.createStub(SyncDataService.class, syncDataServiceMock);

		//

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.getArticleProperties(articleVersionId);
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, categoryServiceMock.gpUserExceptionMessage, '');
	}

	@isTest
	static void updateArticlePropertiesOk() {
		setup();

		// prepare ArticleService mock

		ArticleServiceMock articleServiceMock = new ArticleServiceMock();

		CategoryController.articleService = (ArticleService) Test.createStub(ArticleService.class, articleServiceMock);

		// prepare SyncDataService mock

		SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

		CategoryController.syncDataService = (SyncDataService) Test.createStub(SyncDataService.class, syncDataServiceMock);

		// prepare EventHelper mock

		CategoryController.eventHelper = (EventHelper) Test.createStub(EventHelper.class, EventHelperMock);

		// params

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> articlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();

		ArticleAllPropertiesDTO.ArticlePropertiesDTO articleProperties1 = new ArticleAllPropertiesDTO.ArticlePropertiesDTO();
		articleProperties1.sectionId = 1;
		articleProperties1.sectionLabel = 'AAA';
		articleProperties1.promoted = false;
		articleProperties1.comments = false;
		articlePropertiesList.add(articleProperties1);

		ArticleAllPropertiesDTO.ArticlePropertiesDTO articleProperties2 = new ArticleAllPropertiesDTO.ArticlePropertiesDTO();
		articleProperties2.sectionId = 2;
		articleProperties2.sectionLabel = 'BBB';
		articleProperties2.promoted = true;
		articleProperties2.comments = false;
		articlePropertiesList.add(articleProperties2);

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> newArticlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();

		ArticleAllPropertiesDTO.ArticlePropertiesDTO newArticleProperties1 = new ArticleAllPropertiesDTO.ArticlePropertiesDTO();
		newArticleProperties1.sectionId = 1;
		newArticleProperties1.sectionLabel = 'AAA';
		newArticleProperties1.promoted = true;
		newArticleProperties1.comments = false;
		newArticlePropertiesList.add(newArticleProperties1);

		ArticleAllPropertiesDTO.ArticlePropertiesDTO newArticleProperties2 = new ArticleAllPropertiesDTO.ArticlePropertiesDTO();
		newArticleProperties2.sectionId = 2;
		newArticleProperties2.sectionLabel = 'BBB';
		newArticleProperties2.promoted = true;
		newArticleProperties2.comments = false;
		newArticlePropertiesList.add(newArticleProperties2);

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.updateArticleProperties(
			articleVersionId,
			articlePropertiesList,
			newArticlePropertiesList
		);
		System.Test.stopTest();

		System.assertEquals(response.ok, true, '');
		System.assertEquals(articleServiceMock.updateArticlePropertiesCallCount, 1, '');
	}

	@isTest
	static void updateArticlePropertiesGenericException() {
		setup();

		// prepare ArticleService mock

		ArticleServiceMock articleServiceMock = new ArticleServiceMock();
		articleServiceMock.returnGenericException = true;

		CategoryController.articleService = (ArticleService) Test.createStub(ArticleService.class, articleServiceMock);

		// prepare SyncDataService mock

		SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

		CategoryController.syncDataService = (SyncDataService) Test.createStub(SyncDataService.class, syncDataServiceMock);

		// prepare EventHelper mock

		CategoryController.eventHelper = (EventHelper) Test.createStub(EventHelper.class, EventHelperMock);

		// params

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> articlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> newArticlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.updateArticleProperties(
			articleVersionId,
			articlePropertiesList,
			newArticlePropertiesList
		);
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, CustomMessages.GENERIC_UPDATE_ARTICLE_PROPERTIES_FAIL, '');
	}

	@isTest
	static void updateArticlePropertiesUserException() {
		setup();

		// prepare ArticleService mock

		ArticleServiceMock articleServiceMock = new ArticleServiceMock();
		articleServiceMock.returnGPUserException = true;
		articleServiceMock.gpUserExceptionMessage = 'Some specific message for the user';

		CategoryController.articleService = (ArticleService) Test.createStub(ArticleService.class, articleServiceMock);

		// prepare SyncDataService mock

		SyncDataServiceMock syncDataServiceMock = new SyncDataServiceMock();

		CategoryController.syncDataService = (SyncDataService) Test.createStub(SyncDataService.class, syncDataServiceMock);

		// prepare EventHelper mock

		CategoryController.eventHelper = (EventHelper) Test.createStub(EventHelper.class, EventHelperMock);

		// params

		Id articleVersionId = 'ka05Y000001nff4QAA'; // dummy id. it won't be used since we mocked the DAO

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> articlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();

		List<ArticleAllPropertiesDTO.ArticlePropertiesDTO> newArticlePropertiesList = new List<ArticleAllPropertiesDTO.ArticlePropertiesDTO>();

		GenericResponse response = new GenericResponse();
		System.Test.startTest();
		response = CategoryController.updateArticleProperties(
			articleVersionId,
			articlePropertiesList,
			newArticlePropertiesList
		);
		System.Test.stopTest();

		System.assertEquals(response.ok, false, '');
		System.assertEquals(response.errorMsg, articleServiceMock.gpUserExceptionMessage, '');
	}
}