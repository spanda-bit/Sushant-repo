public with sharing class IntercomStateArticleDelete implements SideEffect {
  @testVisible
  private IntercomArticleSyncDataDAO intercomArticleSyncDataDAO = new IntercomArticleSyncDataDAO();

  @testVisible
  private IntercomArticleSyncData__c intercomArticleSyncData = new IntercomArticleSyncData__c();

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  public IntercomStateArticleDelete() {
  }

  public IntercomStateArticleDelete(IntercomArticleSyncData__c syncData) {
    intercomArticleSyncData = syncData;
    logHelperInstance.addLog(
      'IntercomStateArticleDelete',
      'constructor',
      'SyncData: ' + syncData
    );
  }

  public void operate() {
    intercomArticleSyncDataDAO.deleteSyncData(intercomArticleSyncData);
  }
}