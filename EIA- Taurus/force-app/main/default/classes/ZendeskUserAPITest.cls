@isTest(IsParallel=true)
public class ZendeskUserAPITest {
  private static ZendeskUserAPI zendeskUserAPI = new ZendeskUserAPI();

  @isTest
  static void getUser200() {
    ZendeskUser user = new ZendeskUser();
    user.email = 'test@test.com';
    List<ZendeskUser> users = new List<ZendeskUser>{ user };
    GetUserResponse response = new GetUserResponse();
    response.users = users;

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    ZendeskUser responseUser;
    Test.startTest();
    responseUser = zendeskUserAPI.getUser('test@test.com');
    Test.stopTest();

    system.assertNotEquals(null, responseUser);
    system.assertEquals('test@test.com', responseUser.email);
  }

  @isTest
  static void getUserNotFound() {
    List<ZendeskUser> users = new List<ZendeskUser>();
    GetUserResponse response = new GetUserResponse();
    response.users = users;

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    ZendeskUser responseUser;
    Test.startTest();
    responseUser = zendeskUserAPI.getUser('test@test.com');
    Test.stopTest();

    system.assertEquals(null, responseUser);
  }

  @isTest
  static void getUserNot200() {
    ZendeskUser user = new ZendeskUser();
    user.email = 'test@test.com';
    List<ZendeskUser> users = new List<ZendeskUser>{ user };
    GetUserResponse response = new GetUserResponse();
    response.users = users;

    HttpMockFactory mock = new HttpMockFactory(
      400,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    ZendeskUser responseUser;
    Test.startTest();
    responseUser = zendeskUserAPI.getUser('test@test.com');
    Test.stopTest();

    system.assertEquals(null, responseUser);
  }
}