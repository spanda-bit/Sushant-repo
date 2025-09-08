@isTest
public class SyncDataServiceMock implements StubProvider {
  public List<ArticleSyncData__c> articleSyncDataList = new List<ArticleSyncData__c>();
  public ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
  public Integer clearArticleSyncedVersionCallCount = 0;
  public Integer upsertZendeskArchivedCallCount = 0;
  public Integer updateZendeskArchivedCallCount = 0;
  public Boolean isArticleVersionSynced;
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
    if (stubbedObject instanceof SyncDataService) {
      if (returnGenericException) {
        throw new NullPointerException();
      }
      if (returnGPUserException) {
        throw new GPUserException(gpUserExceptionMessage);
      }
      if (stubbedMethodName == 'getSyncedArticles') {
        return articleSyncDataList;
      }
      if (stubbedMethodName == 'clearArticleSyncedVersion') {
        clearArticleSyncedVersionCallCount++;
        return null;
      }
      if (stubbedMethodName == 'upsertArticleSyncDataList') {
        upsertZendeskArchivedCallCount++;
        return null;
      }
      if (stubbedMethodName == 'updateZendeskArchived') {
        updateZendeskArchivedCallCount++;
        return null;
      }
      if (stubbedMethodName == 'findSyncData') {
        if (listOfParamTypes.size() == 1) {
          return articleSyncDataList;
        } else if (listOfParamTypes.size() == 2) {
          return articleSyncData;
        }
      }
      if (stubbedMethodName == 'deleteArticleSyncData') {
        return null;
      }
      if (stubbedMethodName == 'deleteArticleSyncDataByArticleVersionId') {
        return null;
      }
      if (stubbedMethodName == 'isArticleVersionSynced') {
        return isArticleVersionSynced;
      }
      if (stubbedMethodName == 'createArticleSyncDataSuccess') {
        return articleSyncData;
      }
      return null;
    } else {
      return null;
    }
  }
}