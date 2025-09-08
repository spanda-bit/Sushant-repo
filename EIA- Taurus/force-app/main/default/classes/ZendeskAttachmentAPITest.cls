@isTest(IsParallel=true)
public class ZendeskAttachmentAPITest {
	private static ZendeskAttachmentAPI zendeskAttachmentAPI = new ZendeskAttachmentAPI(null, null);

	@isTest
	static void getArticleAttachmentsOk() {
		GetArticleInlineAttachmentsResponse mockedResponse = new GetArticleInlineAttachmentsResponse();
		mockedResponse.article_attachments = new List<ZendeskAttachment>();
		ZendeskAttachment attachment = new ZendeskAttachment();
		attachment.id = 12345;
		attachment.file_name = 'fileName.jpg';
		mockedResponse.article_attachments.add(attachment);

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskAttachment> attachments = zendeskAttachmentAPI.getArticleAttachments('123', 'en-us');
		Test.stopTest();

		system.assertEquals(attachment.id, attachments[0].id, '');
		system.assertEquals(attachment.file_name, attachments[0].file_name, '');
	}

	@isTest
	static void getArticleAttachmentsFail() {
		GetArticleInlineAttachmentsResponse mockedResponse = new GetArticleInlineAttachmentsResponse();
		mockedResponse.article_attachments = new List<ZendeskAttachment>();
		ZendeskAttachment attachment = new ZendeskAttachment();
		attachment.id = 12345;
		attachment.file_name = 'fileName.jpg';
		mockedResponse.article_attachments.add(attachment);

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskAttachment> attachments = zendeskAttachmentAPI.getArticleAttachments('123', 'en-us');
		Test.stopTest();

		system.assertEquals(null, attachments, '');
	}

	@isTest
	static void getArticleInlineAttachmentsOk() {
		GetArticleInlineAttachmentsResponse mockedResponse = new GetArticleInlineAttachmentsResponse();
		mockedResponse.article_attachments = new List<ZendeskAttachment>();
		ZendeskAttachment attachment = new ZendeskAttachment();
		attachment.id = 12345;
		attachment.file_name = 'fileName.jpg';
		mockedResponse.article_attachments.add(attachment);

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskAttachment> attachments = zendeskAttachmentAPI.getArticleInlineAttachments('123', 'en-us');
		Test.stopTest();

		system.assertEquals(attachment.id, attachments[0].id, '');
		system.assertEquals(attachment.file_name, attachments[0].file_name, '');
	}

	@isTest
	static void getArticleInlineAttachmentsFail() {
		GetArticleInlineAttachmentsResponse mockedResponse = new GetArticleInlineAttachmentsResponse();
		mockedResponse.article_attachments = new List<ZendeskAttachment>();
		ZendeskAttachment attachment = new ZendeskAttachment();
		attachment.id = 12345;
		attachment.file_name = 'fileName.jpg';
		mockedResponse.article_attachments.add(attachment);

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		Test.startTest();
		List<ZendeskAttachment> attachments = zendeskAttachmentAPI.getArticleInlineAttachments('123', 'en-us');
		Test.stopTest();

		system.assertEquals(null, attachments, '');
	}

	@isTest
	static void deleteArticleAttachmentOk() {
		HttpMockFactory mock = new HttpMockFactory(204, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskAttachmentAPI zendeskAttachmentAPII = new ZendeskAttachmentAPI(token, null);

		zendeskAttachmentAPII.metadataDAO = mockMetadataDAO;

		Test.startTest();
		Boolean result = zendeskAttachmentAPII.deleteArticleAttachment(Long.valueOf('0'));
		Test.stopTest();

		system.assertEquals(true, result, '');
	}

	@isTest
	static void deleteArticleAttachmentFail() {
		HttpMockFactory mock = new HttpMockFactory(400, 'OK', '', new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskAttachmentAPI zendeskAttachmentAPII = new ZendeskAttachmentAPI(token, null);

		zendeskAttachmentAPII.metadataDAO = mockMetadataDAO;

		Test.startTest();
		Boolean result = zendeskAttachmentAPII.deleteArticleAttachment(Long.valueOf('0'));
		Test.stopTest();

		system.assertEquals(false, result, '');
	}

	@isTest
	static void createInlineArticleAttachmentOk() {
		CreateArticleAttachmentResponse mockedResponse = new CreateArticleAttachmentResponse();
		mockedResponse.article_attachment = new ZendeskAttachment();
		mockedResponse.article_attachment.id = 12345;
		mockedResponse.article_attachment.file_name = 'fileName.jpg';

		HttpMockFactory mock = new HttpMockFactory(201, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskAttachmentAPI zendeskAttachmentAPII = new ZendeskAttachmentAPI(token, null);

		zendeskAttachmentAPII.metadataDAO = mockMetadataDAO;

		Test.startTest();
		ZendeskAttachment attachment = zendeskAttachmentAPII.createArticleAttachment(
			'en-us',
			null,
			null,
			Blob.valueOf(''),
			true
		);
		Test.stopTest();

		system.assertEquals(mockedResponse.article_attachment.id, attachment.id, '');
		system.assertEquals(mockedResponse.article_attachment.file_name, attachment.file_name, '');
	}

	@isTest
	static void createArticleAttachmentOk() {
		CreateArticleAttachmentResponse mockedResponse = new CreateArticleAttachmentResponse();
		mockedResponse.article_attachment = new ZendeskAttachment();
		mockedResponse.article_attachment.id = 12345;
		mockedResponse.article_attachment.file_name = 'fileName.jpg';

		HttpMockFactory mock = new HttpMockFactory(201, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskAttachmentAPI zendeskAttachmentAPII = new ZendeskAttachmentAPI(token, null);

		zendeskAttachmentAPII.metadataDAO = mockMetadataDAO;

		Test.startTest();
		ZendeskAttachment attachment = zendeskAttachmentAPII.createArticleAttachment(
			'en-us',
			null,
			null,
			Blob.valueOf(''),
			false
		);
		Test.stopTest();

		system.assertEquals(mockedResponse.article_attachment.id, attachment.id, '');
		system.assertEquals(mockedResponse.article_attachment.file_name, attachment.file_name, '');
	}

	@isTest
	static void createArticleAttachmentFail() {
		CreateArticleAttachmentResponse mockedResponse = new CreateArticleAttachmentResponse();
		mockedResponse.article_attachment = new ZendeskAttachment();
		mockedResponse.article_attachment.id = 12345;
		mockedResponse.article_attachment.file_name = 'fileName.jpg';

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(mockedResponse), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
			CustomMetadataDAO.class,
			new CustomMetadataDAOMock()
		);

		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';

		ZendeskAttachmentAPI zendeskAttachmentAPII = new ZendeskAttachmentAPI(token, null);

		zendeskAttachmentAPII.metadataDAO = mockMetadataDAO;

		Test.startTest();
		ZendeskAttachment attachment = zendeskAttachmentAPII.createArticleAttachment(
			'en-us',
			null,
			null,
			Blob.valueOf(''),
			true
		);
		Test.stopTest();

		system.assertEquals(null, attachment, '');
	}
}