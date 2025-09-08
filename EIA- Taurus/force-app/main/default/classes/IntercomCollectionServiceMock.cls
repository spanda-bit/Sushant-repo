@isTest
public class IntercomCollectionServiceMock implements StubProvider {
  public List<IntercomCollection> getCollectionsResponse;
  public Integer authenticateCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomCollectionService) {
      if (stubbedMethodName == 'authenticate') {
        authenticateCallCount++;
        return null;
      }
      if (stubbedMethodName == 'getCollections') {
        return getCollectionsResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}