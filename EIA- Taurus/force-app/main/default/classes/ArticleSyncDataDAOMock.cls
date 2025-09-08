@isTest
public class ArticleSyncDataDAOMock implements StubProvider {
  public List<ArticleSyncData__c> dataToReturn = new List<ArticleSyncData__c>();
  public Decimal syncCount = 0;
  public Integer deleteArticleSyncDataCalls = 0;
  public Integer deleteArticleSyncDataByArticleVersionIdCalls = 0;
  public Integer updateSyncDataSuccessCalls = 0;
  public Integer insertSyncDataCalls = 0;
  public Integer updateArticleSyncDataCalls = 0;
  public Integer updateZendeskArchivedCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ArticleSyncDataDAO) {
      if (stubbedMethodName == 'findSyncData') {
        return dataToReturn;
      }
      if (stubbedMethodName == 'findSyncDataBySection') {
        return dataToReturn;
      }
      if (stubbedMethodName == 'findSyncedSyncData') {
        return dataToReturn;
      }
      if (stubbedMethodName == 'insertSyncData') {
        insertSyncDataCalls++;
        ArticleSyncData__c article = (ArticleSyncData__c) listOfArgs[0];
        return null;
      }
      if (stubbedMethodName == 'clearArticleSyncedVersion') {
        return null;
      }
      if (stubbedMethodName == 'getArticleSyncDataCount') {
        return syncCount;
      }
      if (stubbedMethodName == 'getSyncedArticles') {
        return dataToReturn;
      }
      if (stubbedMethodName == 'deleteArticleSyncData') {
        deleteArticleSyncDataCalls++;
      }
      if (stubbedMethodName == 'deleteArticleSyncDataByArticleVersionId') {
        deleteArticleSyncDataByArticleVersionIdCalls++;
      }
      if (stubbedMethodName == 'updateSyncDataSuccess') {
        updateSyncDataSuccessCalls++;
      }
      if (stubbedMethodName == 'updateArticleSyncData') {
        updateArticleSyncDataCalls++;
      }
      if (stubbedMethodName == 'updateZendeskArchived') {
        updateZendeskArchivedCalls++;
      }
      return null;
    } else {
      return null;
    }
  }
}