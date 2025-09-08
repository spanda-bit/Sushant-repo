@isTest
public class IntercomArticleSyncMock implements StubProvider {
  public List<SideEffect> syncArticleResponse;
  public Integer syncArticleCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomArticleSync) {
      if (stubbedMethodName == 'syncArticle') {
        syncArticleCallCount++;
        return syncArticleResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}