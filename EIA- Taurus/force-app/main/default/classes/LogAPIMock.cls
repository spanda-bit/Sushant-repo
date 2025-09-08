@isTest
public class LogAPIMock implements StubProvider {
  public Integer logCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof LogAPI) {
      if (stubbedMethodName == 'log') {
        logCalls++;
      }
      if (stubbedMethodName == 'bulkLog') {
        logCalls++;
      }
      return null;
    } else {
      return null;
    }
  }
}