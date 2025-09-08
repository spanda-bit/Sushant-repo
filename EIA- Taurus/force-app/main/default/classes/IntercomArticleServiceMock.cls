@isTest
public class IntercomArticleServiceMock implements StubProvider {
  public IntercomArticle getArticleResponse;
  public IntercomArticle createArticleResponse;
  public DeleteIntercomArticleResponse archiveArticleResponse;
  public IntercomArticle updateArticleResponse;
  public String createArticleArgSectionIdFirst;
  public String createArticleArgSectionIdLast;
  public String argLastSectionId;
  public Integer authenticateCallCount = 0;
  public Integer createArticleCallCount = 0;
  public Integer archiveArticleCallCount = 0;
  public Integer updateArticleCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomArticleService) {
      if (stubbedMethodName == 'authenticate') {
        authenticateCallCount++;
        return null;
      }
      if (stubbedMethodName == 'getArticle') {
        return getArticleResponse;
      }
      if (stubbedMethodName == 'createArticle') {
        if (createArticleCallCount == 0) {
          createArticleArgSectionIdFirst = (String) listOfArgs[1];
        } else {
          createArticleArgSectionIdLast = (String) listOfArgs[1];
        }
        createArticleCallCount++;
        return createArticleResponse;
      }
      if (stubbedMethodName == 'archiveArticle') {
        archiveArticleCallCount++;
        return archiveArticleResponse;
      }
      if (stubbedMethodName == 'updateArticle') {
        updateArticleCallCount++;
        return updateArticleResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}