public class SetupService {
  @testVisible
  private static ZendeskOauthAPI zendeskOauthAPI = new ZendeskOauthAPI();

  @testVisible
  private static ZendeskUserAPI zendeskUserAPI = new ZendeskUserAPI();

  public SetupService() {
  }

  public ZendeskOauthToken getToken() {
    CreateTokenRequest tokenRequest = new CreateTokenRequest();
    tokenRequest.token = new ZendeskOAuthToken();
    tokenRequest.token.scopes = new List<String>{
      'impersonate',
      'read',
      'write'
    };
    ZendeskOAuthToken token = zendeskOauthAPI.createOAuthToken(tokenRequest);
    return token;
  }

  public ZendeskUser getUser() {
    String userEmail = UserInfo.getUserEmail();
    ZendeskUser user = zendeskUserAPI.getUser(userEmail);
    return user;
  }
}