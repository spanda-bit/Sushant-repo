@isTest
public class ZendeskUserSegmentAPIMock implements StubProvider {
  public List<ZendeskUserSegment> getUserSegmentsResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskUserSegmentAPI) {
      if (stubbedMethodName == 'getUserSegments') {
        return getUserSegmentsResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}