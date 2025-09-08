@isTest
public class ZendeskArticleAPIMock implements StubProvider {
  public ZendeskArticle createArticleResponse;
  public Boolean archiveArticleResponse;
  public Integer updateArticleCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskArticleAPI) {
      if (stubbedMethodName == 'setUser') {
        return null;
      }
      if (stubbedMethodName == 'setOAuthToken') {
        return null;
      }
      if (stubbedMethodName == 'createArticle') {
        return createArticleResponse;
      }
      if (stubbedMethodName == 'archiveArticle') {
        return archiveArticleResponse;
      }
      if (stubbedMethodName == 'listForSection') {
        return new List<ZendeskArticle>{ createArticleResponse };
      }
      if (stubbedMethodName == 'updateArticle') {
        updateArticleCalls++;
        return createArticleResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}