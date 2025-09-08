@isTest
public class ZendeskUserAPIMock implements StubProvider {
  public ZendeskUser getUserResponse;
  public Integer getUserCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskUserAPI) {
      if (stubbedMethodName == 'getUser') {
        getUserCalls++;
        return getUserResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}