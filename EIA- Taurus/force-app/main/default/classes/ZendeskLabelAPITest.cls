@isTest(IsParallel=true)
public class ZendeskLabelAPITest {
	@isTest
	static void createLabelOk() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI(token, null);
		zendeskLabelAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(201, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean labelCreated = zendeskLabelAPI.createLabel('en-us', '789', new ZendeskLabel());
		Test.stopTest();

		system.assertEquals(labelCreated, true);
	}

	@isTest
	static void createLabelFail() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI(token, null);
		zendeskLabelAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean labelCreated = zendeskLabelAPI.createLabel('en-us', '789', new ZendeskLabel());
		Test.stopTest();

		system.assertEquals(labelCreated, false);
	}

	@isTest
	static void getLabelsOk() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		GetArticleLabelsResponse mockedResponse = new GetArticleLabelsResponse();
		mockedResponse.labels = new List<ZendeskLabel>();
		ZendeskLabel label = new ZendeskLabel();
		label.id = 12345;
		label.name = 'Label 1';
		mockedResponse.labels.add(label);

		ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI(token, null);
		zendeskLabelAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskLabel> labels = zendeskLabelAPI.getArticleLabels('789', 'en-us');
		Test.stopTest();

		system.assertEquals(label.id, labels[0].id, '');
		system.assertEquals(label.name, labels[0].name, '');
	}

	@isTest
	static void getLabelsFail() {
		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		GetArticleLabelsResponse mockedResponse = new GetArticleLabelsResponse();
		mockedResponse.labels = new List<ZendeskLabel>();
		ZendeskLabel label = new ZendeskLabel();
		label.id = 12345;
		label.name = 'Label 1';
		mockedResponse.labels.add(label);

		ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI(token, null);
		zendeskLabelAPI.metadataDAO = mockMetadataDAO;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskLabel> labels = zendeskLabelAPI.getArticleLabels('789', 'en-us');
		Test.stopTest();

		system.assertEquals(null, labels, '');
	}

	@isTest
	static void deleteLabelOk() {
		HttpMockFactory mock = new HttpMockFactory(204, 'OK', '', new Map<String, String>());

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI(token, null);
		zendeskLabelAPI.metadataDAO = mockMetadataDAO;

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean result = zendeskLabelAPI.deleteArticleLabel(0);
		Test.stopTest();

		system.assertEquals(true, result, '');
	}

	@isTest
	static void deleteLabelFail() {
		HttpMockFactory mock = new HttpMockFactory(400, 'OK', '', new Map<String, String>());

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI(token, null);
		zendeskLabelAPI.metadataDAO = mockMetadataDAO;

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		Boolean result = zendeskLabelAPI.deleteArticleLabel(0);
		Test.stopTest();

		system.assertEquals(false, result, '');
	}
}