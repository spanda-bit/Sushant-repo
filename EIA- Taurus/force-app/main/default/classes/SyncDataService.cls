public class SyncDataService extends BaseService {
  @testVisible
  private static ArticleSyncDataDAO articleSyncDataDAO = new ArticleSyncDataDAO();

  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public SyncDataService() {
  }

  public Boolean isArticleVersionSynced(
    List<ArticleSyncData__c> articleSyncDataList
  ) {
    Boolean isSynced = true;
    if (articleSyncDataList == null || articleSyncDataList.isEmpty()) {
      isSynced = false;
    } else {
      for (ArticleSyncData__c articleSyncData : articleSyncDataList) {
        if (!articleSyncData.Is_Synced__c) {
          isSynced = false;
          break;
        }
      }
    }
    return isSynced;
  }

  public ArticleSyncData__c createArticleSyncDataSuccess(
    Knowledge__kav articleVersion,
    Long sectionId,
    Long zendeskArticleId,
    Boolean zendeskPromoted,
    Boolean zendeskComments
  ) {
    ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
    articleSyncData.KnowledgeArticleId__c = articleVersion.KnowledgeArticleId;
    articleSyncData.ArticleVersionId__c = articleVersion.Id;
    articleSyncData.ZendeskSectionId__c = String.valueOf(sectionId);
    articleSyncData.ZendeskArticleId__c = String.valueOf(zendeskArticleId);
    articleSyncData.ZendeskPromoted__c = zendeskPromoted;
    articleSyncData.ZendeskComments__c = zendeskComments;
    articleSyncData.User_Segment_Id__c = articleVersion.User_Segment_Id__c;
    articleSyncData.Status_message__c = '';
    articleSyncData.Zendesk_Sync_Status__c = Enums.SyncStatus.SUCCESS.ordinal();
    return articleSyncData;
  }

  public void updateSyncDataSuccess(ArticleSyncData__c syncData) {
    articleSyncDataDAO.updateSyncDataSuccess(syncData);
  }

  public void upsertArticleSyncDataList(
    List<ArticleSyncData__c> articleSyncDataList
  ) {
    for (ArticleSyncData__c articleSyncData : articleSyncDataList) {
      this.upsertArticleSyncData(articleSyncData);
    }
  }

  public void upsertArticleSyncData(ArticleSyncData__c articleSyncData) {
    logHelperInstance.addLog(
      'SyncDataService',
      'upsertArticleSyncDataList',
      'ArticleVersionId__c ' +
      articleSyncData.ArticleVersionId__c +
      ' ZendeskArticleId__c: ' +
      articleSyncData.ZendeskArticleId__c +
      ' ZendeskSectionId__c: ' +
      articleSyncData.ZendeskSectionId__c +
      ' ZendeskPromoted__c: ' +
      articleSyncData.ZendeskPromoted__c
    );

    ArticleSyncData__c existingSyncData = this.findSyncData(
      articleSyncData.ArticleVersionId__c,
      articleSyncData.ZendeskSectionId__c
    );
    if (existingSyncData == null) {
      articleSyncDataDAO.insertSyncData(articleSyncData);
    } else {
      articleSyncDataDAO.updateSyncDataSuccess(existingSyncData);
    }
  }

  public void updateArticleSyncDataList(
    List<ArticleSyncData__c> articleSyncDataList
  ) {
    for (ArticleSyncData__c articleSyncData : articleSyncDataList) {
      logHelperInstance.addLog(
        'SyncDataService',
        'upsertArticleSyncDataList',
        'ArticleVersionId__c ' +
        articleSyncData.ArticleVersionId__c +
        ' ZendeskArticleId__c: ' +
        articleSyncData.ZendeskArticleId__c +
        ' ZendeskSectionId__c: ' +
        articleSyncData.ZendeskSectionId__c +
        ' ZendeskPromoted__c: ' +
        articleSyncData.ZendeskPromoted__c
      );

      articleSyncDataDAO.updateArticleSyncData(articleSyncData);
    }
  }

  public void insertArticleSyncDataException(
    Knowledge__kav articleVersion,
    String message,
    String exceptionMessage
  ) {
    // delete previous ArticleSyncData corresponding to this same version
    deleteArticleSyncDataByArticleVersionId(articleVersion.Id);

    // create new ArticleSyncData with exception message
    ArticleSyncData__c articleSyncData = new ArticleSyncData__c();
    articleSyncData.KnowledgeArticleId__c = articleVersion.KnowledgeArticleId;
    articleSyncData.ArticleVersionId__c = articleVersion.Id;
    articleSyncData.ZendeskSectionId__c = '0';
    articleSyncData.ZendeskArticleId__c = '0';
    articleSyncData.Status_message__c = message;
    articleSyncData.User_Segment_Id__c = articleVersion.User_Segment_Id__c;
    articleSyncData.Zendesk_Sync_Status__c = Enums.SyncStatus.ERROR.ordinal();
    articleSyncDataDAO.insertSyncData(articleSyncData);

    String logMessage = (exceptionMessage != null)
      ? message + ' Exception: ' + exceptionMessage
      : message;
    logHelperInstance.addLog(
      'SyncDataService',
      'insertArticleSyncDataException',
      logMessage
    );
  }

  public void clearArticleSyncedVersion(Id articleId) {
    articleSyncDataDAO.clearArticleSyncedVersion(articleId);
  }

  public void updateZendeskArchived(
    String articleVersionId,
    List<String> zendeskArticleIds
  ) {
    for (String zendeskArticleId : zendeskArticleIds) {
      logHelperInstance.addLog(
        'SyncDataService',
        'updateZendeskArchived',
        'updateZendeskArchivedByKnowledgeArticleId : ' +
        articleVersionId +
        ' articleSyncDataObject.ZendeskArticleId__c' +
        zendeskArticleId
      );

      articleSyncDataDAO.updateZendeskArchived(
        articleVersionId,
        zendeskArticleId,
        true
      );
    }
  }

  public List<ArticleSyncData__c> getSyncedArticles(Id articleId) {
    return articleSyncDataDAO.getSyncedArticles(articleId);
  }

  public List<ArticleSyncData__c> findSyncData(Id articleVersionId) {
    return articleSyncDataDAO.findSyncData(articleVersionId);
  }

  public ArticleSyncData__c findSyncData(
    String articleVersionId,
    String sectionId
  ) {
    List<ArticleSyncData__c> articleSyncDataList = articleSyncDataDAO.findSyncData(
      articleVersionId,
      sectionId
    );
    return (articleSyncDataList != null &&
      articleSyncDataList.size() > 0)
      ? articleSyncDataList[0]
      : null;
  }

  public void deleteArticleSyncData(
    String articleVersionId,
    List<String> zendeskArticleIds
  ) {
    for (String zendeskArticleId : zendeskArticleIds) {
      logHelperInstance.addLog(
        'SyncDataService',
        'deleteArticleSyncData',
        'deleteArticleSyncData articleVersionId: ' +
        articleVersionId +
        ' articleSyncDataObject.ZendeskArticleId__c: ' +
        zendeskArticleId
      );

      articleSyncDataDAO.deleteArticleSyncData(
        articleVersionId,
        zendeskArticleId
      );
    }
  }

  public void deleteArticleSyncDataByArticleVersionId(String articleVersionId) {
    logHelperInstance.addLog(
      'SyncDataService',
      'deleteArticleSyncDataByArticleVersionId',
      'deleteArticleSyncDataByArticleVersionId : ' + articleVersionId
    );

    articleSyncDataDAO.deleteArticleSyncDataByArticleVersionId(
      articleVersionId
    );
  }
}