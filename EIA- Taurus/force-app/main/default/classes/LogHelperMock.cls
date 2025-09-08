@isTest
public class LogHelperMock implements System.StubProvider {
  public Integer addLogCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    Type returnType,
    List<Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof LogHelper) {
      if (stubbedMethodName == 'addLog') {
        addLogCount++;
        return null;
      }
      return null;
    } else
      return null;
  }
}