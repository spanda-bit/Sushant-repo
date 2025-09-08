@isTest
public class ArticleServiceMock implements StubProvider {
  public Knowledge__kav articleVersion;
  public List<ArticleSyncData__c> createEmptyArticlesResponse = new List<ArticleSyncData__c>();
  public ArticleSyncData__c createEmptyArticleResponse;
  public List<String> archiveArticlesList = new List<String>();
  public Integer createEmptyArticlesCallCount = 0;
  public Integer cloneSyncStatusesCallCount = 0;
  public Integer archiveArticlesCallCount = 0;
  public Integer updateArticlePropertiesCallCount = 0;
  public Boolean existsDraftVersionOfArticle;
  public Boolean returnGenericException = false;
  public Boolean returnGPUserException = false;
  public String gpUserExceptionMessage = '';

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ArticleService) {
      if (returnGenericException) {
        throw new NullPointerException();
      }
      if (returnGPUserException) {
        throw new GPUserException(gpUserExceptionMessage);
      }
      if (stubbedMethodName == 'setOAuthToken') {
        return null;
      }
      if (stubbedMethodName == 'setUser') {
        return null;
      }
      if (stubbedMethodName == 'findArticleVersionById') {
        return articleVersion;
      }
      if (stubbedMethodName == 'createEmptyArticles') {
        createEmptyArticlesCallCount++;
        return createEmptyArticlesResponse;
      }
      if (stubbedMethodName == 'createEmptyArticle') {
        return createEmptyArticleResponse;
      }
      if (stubbedMethodName == 'cloneSyncStatuses') {
        cloneSyncStatusesCallCount++;
        return createEmptyArticlesResponse;
      }
      if (stubbedMethodName == 'archiveArticles') {
        archiveArticlesCallCount++;
        return archiveArticlesList;
      }
      if (stubbedMethodName == 'updateArticleProperties') {
        updateArticlePropertiesCallCount++;
        return null;
      }
      if (stubbedMethodName == 'existsDraftVersionOfArticle') {
        return existsDraftVersionOfArticle;
      }
      return null;
    } else {
      return null;
    }
  }
}