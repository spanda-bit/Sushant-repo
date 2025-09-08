public without sharing class IntercomArticleSyncDataDAO {
  public List<IntercomArticleSyncData__c> getSyncedArticles(
    String knowledgeArticleId
  ) {
    List<IntercomArticleSyncData__c> dataList = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        IntercomArticleId__c,
        ArticleVersionId__c,
        IntercomSyncStatus__c,
        LastSync__c,
        StatusMessage__c,
        IntercomSectionId__c,
        IsSynced__c,
        IntercomArchived__c
      FROM IntercomArticleSyncData__c
      WHERE
        KnowledgeArticleId__c = :knowledgeArticleId
        AND IsSynced__c = TRUE
        AND IntercomArchived__c = FALSE
    ];
    return dataList;
  }

  public List<IntercomArticleSyncData__c> findSyncData(
    String articleVersionId
  ) {
    List<IntercomArticleSyncData__c> dataList = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        IntercomArticleId__c,
        ArticleVersionId__c,
        IntercomSyncStatus__c,
        LastSync__c,
        StatusMessage__c,
        IntercomSectionId__c,
        IsSynced__c,
        IntercomArchived__c
      FROM IntercomArticleSyncData__c
      WHERE ArticleVersionId__c = :articleVersionId
      ORDER BY LastSync__c DESC
    ];
    return dataList;
  }

  public List<IntercomArticleSyncData__c> findSyncedSyncData(
    String articleVersionId
  ) {
    List<IntercomArticleSyncData__c> dataList = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        IntercomArticleId__c,
        ArticleVersionId__c,
        IntercomSyncStatus__c,
        LastSync__c,
        StatusMessage__c,
        IntercomSectionId__c,
        IsSynced__c,
        IntercomArchived__c
      FROM IntercomArticleSyncData__c
      WHERE
        ArticleVersionId__c = :articleVersionId
        AND IsSynced__c = TRUE
        AND IntercomArchived__c = FALSE
    ];
    return dataList;
  }

  public void insertSyncData(IntercomArticleSyncData__c syncData) {
    syncData.LastSync__c = Datetime.now();
    if (syncData.IntercomSyncStatus__c == Enums.SyncStatus.SUCCESS.ordinal()) {
      syncData.IsSynced__c = true;
    } else {
      syncData.IsSynced__c = false;
    }
    insert syncData;
  }

  public void updateSyncData(IntercomArticleSyncData__c syncData) {
    update syncData;
  }

  public List<IntercomArticleSyncData__c> findSyncDataBySection(
    String sectionId
  ) {
    List<IntercomArticleSyncData__c> data = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        IntercomArticleId__c,
        ArticleVersionId__c,
        IntercomSyncStatus__c,
        LastSync__c,
        StatusMessage__c,
        IntercomSectionId__c,
        IsSynced__c,
        IntercomArchived__c
      FROM IntercomArticleSyncData__c
      WHERE
        IntercomSectionId__c = :sectionId
        AND IsSynced__c = TRUE
        AND IntercomArchived__c = FALSE
    ];
    return data;
  }

  public void deleteSyncData(IntercomArticleSyncData__c syncData) {
    IntercomArticleSyncData__c syncDataToDelete = [
      SELECT Id
      FROM IntercomArticleSyncData__c
      WHERE
        Id = :syncData.Id
        AND ArticleVersionId__c = :syncData.ArticleVersionId__c
        AND IntercomArticleId__c = :syncData.IntercomArticleId__c
      LIMIT 1
    ];
    delete syncDataToDelete;
  }

  @AuraEnabled
  public static List<IntercomArticleSyncData__c> getSyncDataForArticleVersions(
    List<String> articleVersionIds
  ) {
    IntercomArticleSyncDataDAO dao = new IntercomArticleSyncDataDAO();

    List<IntercomArticleSyncData__c> allData = new List<IntercomArticleSyncData__c>();

    for (String articleVersionId : articleVersionIds) {
      List<IntercomArticleSyncData__c> dataList = dao.findSyncData(
        articleVersionId
      );

      if (dataList.size() == 0) {
        IntercomArticleSyncData__c data = new IntercomArticleSyncData__c();
        data.IntercomSyncStatus__c = 0;
        data.IsSynced__c = false;
        data.ArticleVersionId__c = articleVersionId;

        allData.add(data);
      } else {
        allData.add(dataList[0]);
      }
    }

    return allData;
  }
}