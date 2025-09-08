@isTest
public class IntercomArticlesAPIMock implements StubProvider {
  public Integer setAccessTokenCallCount = 0;
  public IntercomArticle getArticleResponse;
  public IntercomArticle createArticleResponse;
  public IntercomArticle updateArticleResponse;
  public DeleteIntercomArticleResponse archiveArticleResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomArticlesAPI) {
      if (stubbedMethodName == 'getArticle') {
        return getArticleResponse;
      }
      if (stubbedMethodName == 'setAccessToken') {
        setAccessTokenCallCount++;
        return null;
      }
      if (stubbedMethodName == 'createArticle') {
        return createArticleResponse;
      }
      if (stubbedMethodName == 'updateArticle') {
        return updateArticleResponse;
      }
      if (stubbedMethodName == 'archiveArticle') {
        return archiveArticleResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}