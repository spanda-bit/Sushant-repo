@isTest
public class BaseServiceTest {
  @isTest
  static void BaseServiceTest() {
    BaseService service = new BaseService();
    service.setOAuthToken(new ZendeskOAuthToken());
    service.setUser(new ZendeskUser());
  }
}