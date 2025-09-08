@isTest
public class IntercomSyncDataServiceMock implements StubProvider {
  public List<IntercomArticleSyncData__c> articleSyncData = new List<IntercomArticleSyncData__c>();
  public Knowledge__kav syncedVersionForArticle;
  public Boolean articleCategories;
  public Boolean isArticleVersionSynced;
  public IntercomArticleSyncData__c findBySectionIdResponse;
  public List<IntercomArticleSyncData__c> syncedArticlesToReturn;
  public List<IntercomArticleSyncData__c> findSyncDataBySectionResponse;
  public List<IntercomArticleSyncData__c> removeFromListResponse = new List<IntercomArticleSyncData__c>();
  public Integer findSyncDataBySectionCalls = 0;
  public String insertArticleSyncDataException;
  public Integer insertArticleSyncDataExceptionCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomSyncDataService) {
      if (stubbedMethodName == 'findSyncData') {
        return articleSyncData;
      }

      if (stubbedMethodName == 'getSyncedVersionForArticle') {
        return syncedVersionForArticle;
      }

      if (stubbedMethodName == 'checkArticleCategories') {
        return articleCategories;
      }

      if (stubbedMethodName == 'isArticleVersionSynced') {
        return isArticleVersionSynced;
      }

      if (stubbedMethodName == 'removeFromList') {
        return removeFromListResponse;
      }

      if (stubbedMethodName == 'findBySectionId') {
        return findBySectionIdResponse;
      }

      if (stubbedMethodName == 'findSyncDataBySection') {
        findSyncDataBySectionCalls++;
        return findSyncDataBySectionResponse;
      }

      if (stubbedMethodName == 'getSyncedArticles') {
        return syncedArticlesToReturn;
      }

      if (stubbedMethodName == 'insertArticleSyncDataException') {
        insertArticleSyncDataException = (String) listOfArgs[2];
        insertArticleSyncDataExceptionCalls++;
        return null;
      }

      return null;
    } else {
      return null;
    }
  }
}