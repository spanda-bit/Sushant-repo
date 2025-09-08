public class ArticleSyncDataDAO {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public Integer getArticleSyncDataCount(String knowledgeArticleId) {
    List<AggregateResult> dataList = [ 
      SELECT count(ArticleVersionId__c) versionCount
      FROM ArticleSyncData__c
      WHERE KnowledgeArticleId__c = :knowledgeArticleId AND Last_sync__c != NULL
      GROUP BY KnowledgeArticleId__c
    ];

    if (dataList.size() > 0) {
      return Integer.valueOf(dataList.get(0).get('versionCount'));
    } else {
      return 0;
    }
  }

  public List<ArticleSyncData__c> getSyncedArticles(String knowledgeArticleId) {
    List<ArticleSyncData__c> dataList = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        ZendeskArticleId__c,
        ArticleVersionId__c,
        Zendesk_Sync_Status__c,
        Last_sync__c,
        Status_message__c,
        ZendeskSectionId__c,
        Is_Synced__c,
        ZendeskPromoted__c,
        ZendeskComments__c,
        User_Segment_Id__c
      FROM ArticleSyncData__c
      WHERE
        KnowledgeArticleId__c = :knowledgeArticleId
        AND Is_Synced__c = TRUE
        AND ZendeskArchived__c = FALSE
    ];
    return dataList;
  }

  public List<ArticleSyncData__c> findSyncData(String articleVersionId) {
    List<ArticleSyncData__c> dataList = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        ZendeskArticleId__c,
        ZendeskSectionId__c,
        Zendesk_Sync_Status__c,
        Last_sync__c,
        Status_message__c,
        Is_Synced__c,
        ZendeskArchived__c,
        ZendeskPromoted__c,
        ZendeskComments__c,
        ArticleVersionId__c,
        User_Segment_Id__c
      FROM ArticleSyncData__c
      WHERE ArticleVersionId__c = :articleVersionId
    ];
    return dataList;
  }

  public List<ArticleSyncData__c> findSyncedSyncData(String articleVersionId) {
    List<ArticleSyncData__c> dataList = [
      SELECT Id, KnowledgeArticleId__c, ZendeskArticleId__c, ZendeskSectionId__c
      FROM ArticleSyncData__c
      WHERE
        ArticleVersionId__c = :articleVersionId
        AND Is_Synced__c = TRUE
        AND ZendeskArchived__c = FALSE
    ];
    return dataList;
  }

  public List<ArticleSyncData__c> findSyncData(
    String articleVersionId,
    String sectionId
  ) {
    List<ArticleSyncData__c> data = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        ZendeskArticleId__c,
        ZendeskSectionId__c,
        Zendesk_Sync_Status__c,
        Last_sync__c,
        Status_message__c,
        Is_Synced__c,
        ZendeskArchived__c,
        ZendeskPromoted__c,
        ArticleVersionId__c,
        ZendeskComments__c,
        User_Segment_Id__c
      FROM ArticleSyncData__c
      WHERE
        ArticleVersionId__c = :articleVersionId
        AND ZendeskSectionId__c = :sectionId
    ];
    return data;
  }

  public List<ArticleSyncData__c> findSyncDataBySection(String sectionId) {
    List<ArticleSyncData__c> data = [
      SELECT
        Id,
        KnowledgeArticleId__c,
        ZendeskArticleId__c,
        ZendeskSectionId__c,
        Zendesk_Sync_Status__c,
        Last_sync__c,
        Status_message__c,
        Is_Synced__c,
        ZendeskArchived__c,
        ZendeskPromoted__c,
        ArticleVersionId__c,
        User_Segment_Id__c
      FROM ArticleSyncData__c
      WHERE
        ZendeskSectionId__c = :sectionId
        AND Is_Synced__c = TRUE
        AND ZendeskArchived__c = FALSE
    ];
    return data;
  }

  public void insertSyncData(ArticleSyncData__c syncData) {
    logHelperInstance.addLog(
      'ArticleSyncDataDAO',
      'insertSyncData',
      'SyncData: ' +
      syncData.KnowledgeArticleId__c +
      '    ' +
      syncData.ArticleVersionId__c +
      '    ' +
      syncData.ZendeskArticleId__c +
      '    ' +
      syncData.ZendeskSectionId__c +
      '    ' +
      syncData.ZendeskPromoted__c
    );

    syncData.Last_sync__c = Datetime.now();
    if (syncData.Zendesk_Sync_Status__c == Enums.SyncStatus.SUCCESS.ordinal()) {
      syncData.Is_Synced__c = true;
    } else {
      syncData.Is_Synced__c = false;
    }
    insert syncData;
  }

  public void updateSyncDataSuccess(ArticleSyncData__c syncData) {
    logHelperInstance.addLog(
      'ArticleSyncDataDAO',
      'updateSyncDataSuccess',
      'syncData: ' + syncData
    );

    syncData.Last_sync__c = Datetime.now();
    if (syncData.Zendesk_Sync_Status__c == Enums.SyncStatus.SUCCESS.ordinal()) {
      syncData.Is_Synced__c = true;
    } else {
      syncData.Is_Synced__c = false;
    }
    update syncData;
  }

  public void updateArticleSyncData(ArticleSyncData__c syncData) {
    update syncData;
  }

  public void updateZendeskArchived(
    Id articleVersionId,
    String zendeskArticleId,
    Boolean zendeskArchived
  ) {
    logHelperInstance.addLog(
      'ArticleSyncDataDAO',
      'updateZendeskArchived',
      'data: ' +
      articleVersionId +
      '    ' +
      zendeskArticleId +
      '    ' +
      zendeskArchived
    );
    ArticleSyncData__c syncData = [
      SELECT Id, ZendeskArchived__c
      FROM ArticleSyncData__c
      WHERE
        ArticleVersionId__c = :articleVersionId
        AND ZendeskArticleId__c = :zendeskArticleId
      LIMIT 1
    ];

    syncData.ZendeskArchived__c = zendeskArchived;

    update syncData;
  }

  public void clearArticleSyncedVersion(String knowledgeArticleId) {
    List<ArticleSyncData__c> syncData = [
      SELECT Is_Synced__c
      FROM ArticleSyncData__c
      WHERE KnowledgeArticleId__c = :knowledgeArticleId
    ];

    for (ArticleSyncData__c data : syncData) {
      data.Is_Synced__c = false;
    }

    update syncData;
  }

  @AuraEnabled
  public static List<ArticleSyncData__c> getSyncDataForArticleVersions(
    List<String> articleVersionIds
  ) {
    ArticleSyncDataDAO dao = new ArticleSyncDataDAO();

    List<ArticleSyncData__c> allData = new List<ArticleSyncData__c>();

    for (String articleVersionId : articleVersionIds) {
      List<ArticleSyncData__c> dataList = dao.findSyncData(articleVersionId);

      if (dataList.size() == 0) {
        ArticleSyncData__c data = new ArticleSyncData__c();
        data.Zendesk_Sync_Status__c = 0;
        data.Is_Synced__c = false;
        data.ArticleVersionId__c = articleVersionId;

        allData.add(data);
      } else {
        allData.add(dataList[0]);
      }
    }

    return allData;
  }

  public void deleteArticleSyncData(
    Id articleVersionId,
    String zendeskArticleId
  ) {
    logHelperInstance.addLog(
      'ArticleSyncDataDAO',
      'deleteArticleSyncData',
      'data: ' +
      articleVersionId +
      '    ' +
      zendeskArticleId
    );
    ArticleSyncData__c[] syncData = [
      SELECT Id
      FROM ArticleSyncData__c
      WHERE
        ArticleVersionId__c = :articleVersionId
        AND ZendeskArticleId__c = :zendeskArticleId
      LIMIT 1
    ];

    if (syncData.size() > 0) {
      delete syncData[0];
    }
  }

  public void deleteArticleSyncDataByArticleVersionId(Id articleVersionId) {
    logHelperInstance.addLog(
      'ArticleSyncDataDAO',
      'deleteArticleSyncDataByArticleVersionId',
      'data: ' + articleVersionId
    );
    List<ArticleSyncData__c> syncDataList = [
      SELECT Id
      FROM ArticleSyncData__c
      WHERE ArticleVersionId__c = :articleVersionId
    ];

    for (ArticleSyncData__c syncData : syncDataList) {
      delete syncData;
    }
  }
}