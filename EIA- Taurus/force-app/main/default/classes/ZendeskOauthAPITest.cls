@isTest(IsParallel=true)
public class ZendeskOauthAPITest {
	private static ZendeskOauthAPI zendeskOauthAPI = new ZendeskOauthAPI();

	@isTest
	static void createOAuthTokenOk() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		CreateOAuthTokenResponse response = new CreateOAuthTokenResponse();
		response.token = token;

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(response), new Map<String, String>());

		CreateTokenRequest request = new CreateTokenRequest();
		request.token = token;

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskOAuthToken responseToken;
		Test.startTest();
		responseToken = zendeskOauthAPI.createOAuthToken(request);
		Test.stopTest();

		system.assertNotEquals(null, responseToken);
	}

	@isTest
	static void createOAuthTokenNot200() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		CreateOAuthTokenResponse response = new CreateOAuthTokenResponse();
		response.token = token;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		CreateTokenRequest request = new CreateTokenRequest();
		request.token = token;

		Test.setMock(HttpCalloutMock.class, mock);

		ZendeskOAuthToken responseToken;
		Test.startTest();
		responseToken = zendeskOauthAPI.createOAuthToken(request);
		Test.stopTest();

		system.assertEquals(null, responseToken);
	}
}