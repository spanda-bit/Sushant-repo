@isTest
public class ZendeskOauthAPIMock implements StubProvider {
  public Integer createOAuthTokenCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskOauthAPI) {
      if (stubbedMethodName == 'createOAuthToken') {
        createOAuthTokenCalls++;
        return null;
      }
      return null;
    } else {
      return null;
    }
  }
}