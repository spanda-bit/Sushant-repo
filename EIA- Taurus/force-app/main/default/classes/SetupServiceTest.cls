@isTest(IsParallel=true)
public class SetupServiceTest {
  @isTest
  static void getTokenOk() {
    SetupService setupServiceInstance = new SetupService();

    ZendeskOauthAPIMock apiMock = new ZendeskOauthAPIMock();

    SetupService.zendeskOauthAPI = (ZendeskOauthAPI) Test.createStub(
      ZendeskOauthAPI.class,
      apiMock
    );

    // test

    setupServiceInstance.getToken();

    System.assertEquals(1, apiMock.createOAuthTokenCalls);
  }

  @isTest
  static void getUserOk() {
    SetupService setupServiceInstance = new SetupService();

    ZendeskUserAPIMock zendeskUserAPIMock = new ZendeskUserAPIMock();

    SetupService.zendeskUserAPI = (ZendeskUserAPI) Test.createStub(
      ZendeskUserAPI.class,
      zendeskUserAPIMock
    );

    // test

    setupServiceInstance.getUser();

    System.assertEquals(1, zendeskUserAPIMock.getUserCalls);
  }
}