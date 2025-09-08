@isTest(IsParallel=true)
public class ZendeskTranslationAPITest {
	private static ZendeskTranslationAPI zendeskTranslationAPI = new ZendeskTranslationAPI(null, null);

	@isTest
	static void updateTranslationOk() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskTranslationAPI.setOAuthToken(token);

		UpdateTranslationResponse response = new UpdateTranslationResponse();
		response.translation = new ZendeskTranslation();
		response.translation.title = 'Updated title';
		response.translation.body = '<p>Updated body</p>';

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskTranslation translation = null;
		Test.startTest();
		translation = zendeskTranslationAPI.updateTranslation('', '', null);
		Test.stopTest();

		system.assertEquals(response.translation.title, translation.title);
		system.assertEquals(response.translation.body, translation.body);
	}

	@isTest
	static void updateTranslationFail() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskTranslationAPI.setOAuthToken(token);

		UpdateTranslationResponse response = new UpdateTranslationResponse();
		response.translation = new ZendeskTranslation();
		response.translation.title = 'Updated title';
		response.translation.body = '<p>Updated body</p>';

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskTranslation translation = null;
		Test.startTest();
		translation = zendeskTranslationAPI.updateTranslation('', '', null);
		Test.stopTest();

		system.assertEquals(null, translation);
	}

	@isTest
	static void updateSectionTranslationOk() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskTranslationAPI.setOAuthToken(token);

		UpdateTranslationResponse response = new UpdateTranslationResponse();
		response.translation = new ZendeskTranslation();
		response.translation.title = 'Updated title';

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskTranslation translation = null;
		Test.startTest();
		translation = zendeskTranslationAPI.updateSectionTranslation('', '', null);
		Test.stopTest();

		system.assertEquals(response.translation.title, translation.title);
	}

	@isTest
	static void updateSectionTranslationFail() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.full_token = '';
		zendeskTranslationAPI.setOAuthToken(token);

		UpdateTranslationResponse response = new UpdateTranslationResponse();
		response.translation = new ZendeskTranslation();
		response.translation.title = 'Updated title';

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskTranslation translation = null;
		Test.startTest();
		translation = zendeskTranslationAPI.updateSectionTranslation('', '', null);
		Test.stopTest();

		system.assertEquals(null, translation);
	}
}