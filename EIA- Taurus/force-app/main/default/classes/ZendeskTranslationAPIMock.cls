@isTest
public class ZendeskTranslationAPIMock implements StubProvider {
  public ZendeskTranslation updateTranslationResponse;
  public ZendeskTranslation updateSectionTranslationResponse;
  public Integer updateTranslationCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskTranslationAPI) {
      if (stubbedMethodName == 'updateTranslation') {
        updateTranslationCalls++;
        return updateTranslationResponse;
      }
      if (stubbedMethodName == 'setOAuthToken') {
        return null;
      }
      if (stubbedMethodName == 'setUser') {
        return null;
      }
      if (stubbedMethodName == 'updateSectionTranslation') {
        return updateSectionTranslationResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}