@isTest(IsParallel=true)
public class ZendeskOAuthTokenTest {
	@isTest
	static void ZendeskOAuthTokenTest() {
		ZendeskOAuthToken token = new ZendeskOAuthToken();
		token.client_id = 1;
		token.full_token = 'token';
		token.id = 1;
		token.scopes = new List<String>();
	}
}