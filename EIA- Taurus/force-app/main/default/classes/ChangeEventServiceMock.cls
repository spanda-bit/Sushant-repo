@isTest
public class ChangeEventServiceMock implements StubProvider {
  public List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();
  public Integer createChangeEventCount = 0;
  public Integer getArticleEventCountCount = 0;
  public Integer clearAllEventsForArticleCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ChangeEventService) {
      if (stubbedMethodName == 'createChangeEvent') {
        return createChangeEventCount;
      }
      if (stubbedMethodName == 'getArticleEventCount') {
        getArticleEventCountCount++;
        return null;
      }
      if (stubbedMethodName == 'clearAllEventsForArticle') {
        clearAllEventsForArticleCount++;
        return null;
      }
      return null;
    } else {
      return null;
    }
  }
}