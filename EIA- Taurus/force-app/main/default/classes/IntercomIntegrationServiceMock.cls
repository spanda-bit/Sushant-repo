@isTest
public class IntercomIntegrationServiceMock implements StubProvider {
  public List<SideEffect> syncArticleResponse;
  public List<SideEffect> archiveArticleResponse;
  public Integer syncArticleCallCount = 0;
  public Integer archiveArticleCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomIntegrationService) {
      if (stubbedMethodName == 'syncArticle') {
        syncArticleCallCount++;
        return syncArticleResponse;
      }
      if (stubbedMethodName == 'archiveArticle') {
        archiveArticleCallCount++;
        return archiveArticleResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}