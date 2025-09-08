@isTest(IsParallel=true)
public class ZendeskArticleAPITest {
	@isTest
	static void createArticleOk() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI(token, null);
		zendeskArticleAPI.metadataDAO = mockMetadataDAO;

		CreateArticleResponse mockedResponse = new CreateArticleResponse();
		mockedResponse.article = new ZendeskArticle();
		mockedResponse.article.id = 12345;
		mockedResponse.article.title = 'Article title';

		HttpMockFactory mock = new HttpMockFactory(201, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		ZendeskArticle article = zendeskArticleAPI.createArticle('en-us', '789', new ZendeskArticle());
		Test.stopTest();

		system.assertEquals(article.id, mockedResponse.article.id, '');
		system.assertEquals(article.title, mockedResponse.article.title, '');
	}

	@isTest
	static void archiveArticleOk() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI(token, null);
		zendeskArticleAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(204, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean response = zendeskArticleAPI.archiveArticle('en-us', '1234');
		Test.stopTest();

		system.assertEquals(true, response, '');
	}

	@isTest
	static void archiveArticleFail() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI(token, null);
		zendeskArticleAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean response = zendeskArticleAPI.archiveArticle('en-us', '1234');
		Test.stopTest();

		system.assertEquals(false, response, '');
	}

	@isTest
	static void updateArticleOk() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI(token, null);

		UpdateArticleResponse mockedResponse = new UpdateArticleResponse();
		mockedResponse.article = new ZendeskArticle();
		mockedResponse.article.id = 12345;
		mockedResponse.article.title = 'Article title';

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		ZendeskArticle article = zendeskArticleAPI.updateArticle('en-us', new ZendeskArticle());
		Test.stopTest();

		system.assertEquals(article.id, mockedResponse.article.id, '');
		system.assertEquals(article.title, mockedResponse.article.title, '');
	}

	@isTest
	static void updateArticleFail() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI(token, null);

		UpdateArticleResponse mockedResponse = new UpdateArticleResponse();
		mockedResponse.article = new ZendeskArticle();
		mockedResponse.article.id = 12345;
		mockedResponse.article.title = 'Article title';

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		ZendeskArticle article = zendeskArticleAPI.updateArticle('en-us', new ZendeskArticle());
		Test.stopTest();

		system.assertEquals(article, null);
	}

	@isTest
	static void listForSectionOk() {
		ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI(null, null);

		GetSectionArticlesResponse mockedResponse = new GetSectionArticlesResponse();

		mockedResponse.articles = new List<ZendeskArticle>();

		ZendeskArticle article1 = new ZendeskArticle();
		article1.id = 123;
		article1.title = 'Article title 1';
		mockedResponse.articles.add(article1);

		ZendeskArticle article2 = new ZendeskArticle();
		article2.id = 456;
		article2.title = 'Article title 2';
		mockedResponse.articles.add(article2);

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskArticle> articles = zendeskArticleAPI.listForSection('en-us', 1234);
		Test.stopTest();

		system.assertEquals(articles[0].id, article1.id);
		system.assertEquals(articles[0].title, article1.title);

		system.assertEquals(articles[1].id, article2.id);
		system.assertEquals(articles[1].title, article2.title);
	}
}