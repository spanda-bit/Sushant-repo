@isTest
public class SetupServiceMock implements StubProvider {
  ZendeskUser user = new ZendeskUser();

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof CategoryService) {
      if (stubbedMethodName == 'getToken') {
        return '';
      }
      if (stubbedMethodName == 'getUser') {
        return user;
      }
      return null;
    } else {
      return null;
    }
  }
}