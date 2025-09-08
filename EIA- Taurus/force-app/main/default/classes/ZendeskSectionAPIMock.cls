@isTest
public class ZendeskSectionAPIMock implements StubProvider {
  public List<ZendeskSection> getSectionsResponse;
  public ZendeskSection sectionResponse;
  public Boolean deleteSectionResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskSectionAPI) {
      if (stubbedMethodName == 'getSections') {
        return getSectionsResponse;
      }
      if (stubbedMethodName == 'createSection') {
        return sectionResponse;
      }
      if (stubbedMethodName == 'setOAuthToken') {
        return null;
      }
      if (stubbedMethodName == 'setUser') {
        return null;
      }
      if (stubbedMethodName == 'deleteSection') {
        return deleteSectionResponse;
      }
      if (stubbedMethodName == 'updateSection') {
        return sectionResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}