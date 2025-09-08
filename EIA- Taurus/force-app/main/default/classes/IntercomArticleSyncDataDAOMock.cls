@isTest
public class IntercomArticleSyncDataDAOMock implements StubProvider {
  public List<IntercomArticleSyncData__c> syncedArticlesToReturn;
  public List<IntercomArticleSyncData__c> findSyncDataBySectionResponse;
  public List<IntercomArticleSyncData__c> findSyncedSyncDataResponse;
  public List<IntercomArticleSyncData__c> syncDataResponse = new List<IntercomArticleSyncData__c>();
  public Integer insertSyncDataCalls = 0;
  public Integer updateSyncDataCalls = 0;
  public Integer deleteSyncDataCalls = 0;
  public Integer findSyncDataBySectionCalls = 0;
  public Integer findSyncedSyncDataCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomArticleSyncDataDAO) {
      if (stubbedMethodName == 'getSyncedArticles') {
        return syncedArticlesToReturn;
      }
      if (stubbedMethodName == 'insertSyncData') {
        insertSyncDataCalls++;
        return null;
      }
      if (stubbedMethodName == 'updateSyncData') {
        updateSyncDataCalls++;
        return null;
      }
      if (stubbedMethodName == 'deleteSyncData') {
        deleteSyncDataCalls++;
        return null;
      }
      if (stubbedMethodName == 'findSyncDataBySection') {
        findSyncDataBySectionCalls++;
        return findSyncDataBySectionResponse;
      }
      if (stubbedMethodName == 'findSyncedSyncData') {
        findSyncedSyncDataCalls++;
        return findSyncedSyncDataResponse;
      }
      if (stubbedMethodName == 'findSyncData') {
        return syncDataResponse;
      }
      if (stubbedMethodName == 'insertSyncData') {
        insertSyncDataCalls++;
        return null;
      }
      return null;
    } else {
      return null;
    }
  }
}