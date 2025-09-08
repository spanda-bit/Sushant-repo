public class ArticleService extends BaseService {
  // DAO

  @testVisible
  private CustomMetadataDAO metadataDAO = new CustomMetadataDAO();

  @testVisible
  private ArticleVersionDAO articleVersionDAO = new ArticleVersionDAO();

  @testVisible
  private ArticleSyncDataDAO articleSyncDataDAO = new ArticleSyncDataDAO();

  @testVisible
  private TopicDAO topicDAO = new TopicDAO();

  // API

  @testVisible
  private ZendeskArticleAPI zendeskArticleAPI = new ZendeskArticleAPI();

  @testVisible
  private ZendeskTranslationAPI zendeskTranslationAPI = new ZendeskTranslationAPI();

  @testVisible
  private ZendeskLabelAPI zendeskLabelAPI = new ZendeskLabelAPI();

  // SERVICE

  @testVisible
  private MediaService mediaService = new MediaService();

  @testVisible
  private CategoryService categoryService;

  @testVisible
  private SyncDataService syncDataService = new SyncDataService();

  @testVisible
  private SetupService setupService = new SetupService();

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  // QUEUES

  @testVisible
  public QueueFactory queueFactoryInstance = new QueueFactory();

  // PARAMETERS

  private final String ZENDESK_LOCALE = metadataDAO.getZendeskLocale();
  private final String ZENDESK_PERMISSIONGROUPID = metadataDAO.getZendeskPermissionGroupId();

  private ZendeskUser user;

  public ArticleService() {
  }

  public ArticleService(ZendeskOAuthToken token, ZendeskUser user) {
    zendeskArticleAPI = new ZendeskArticleAPI(token, user);
    zendeskTranslationAPI = new ZendeskTranslationAPI(token, user);
    zendeskLabelAPI = new ZendeskLabelAPI(token, user);

    mediaService = new MediaService(token, user);

    this.user = user;
  }

  public override void setOAuthToken(ZendeskOAuthToken token) {
    this.token = token;
    this.mediaService.setOAuthToken(token);
    this.zendeskArticleAPI.setOAuthToken(token);
    this.zendeskTranslationAPI.setOAuthToken(token);
    this.zendeskLabelAPI.setOAuthToken(token);
  }

  public override void setUser(ZendeskUser user) {
    this.user = user;
    this.mediaService.setUser(user);
    this.zendeskArticleAPI.setUser(user);
    this.zendeskTranslationAPI.setUser(user);
    this.zendeskLabelAPI.setUser(user);
  }

  public Knowledge__kav findArticleVersionById(Id articleVersionId) {
    Knowledge__kav articleVersion = articleVersionDAO.findArticleVersionById(
      articleVersionId
    );

    logHelperInstance.addLog(
      'ArticleService',
      'findArticleVersionById',
      'Article version: ' + articleVersion
    );

    if (articleVersion == null) {
      throw new GPSystemException(
        GPSystemException.ARTICLE_VERSION_NOT_FOUND + articleVersionId
      );
    }

    return articleVersion;
  }

  public Boolean existsDraftVersionOfArticle(Id knowledgeArticleId) {
    return articleVersionDAO.existsDraftVersionOfArticle(knowledgeArticleId);
  }

  public void finishSyncingArticles(
    Knowledge__kav articleVersion,
    List<ArticleSyncData__c> insertSyncDataList,
    List<ArticleSyncData__c> updateSyncDataList
  ) {
    // Method to finish setting up the article's properties,
    // Because this operation has a lot of callouts, need to spwan a queuable chain, to avoid reaching callout governor limit.
    // Needs to be called after all callouts are done or will fail.

    logHelperInstance.addLog(
      'ArticleService',
      'finishSyncingArticles',
      'insertSyncDataList: ' + insertSyncDataList
    );

    for (ArticleSyncData__c syncData : insertSyncDataList) {
      queueFactoryInstance.queueArticleSync(
        articleVersion,
        syncData,
        this,
        mediaService,
        syncDataService,
        false
      );
    }

    logHelperInstance.addLog(
      'ArticleService',
      'finishSyncingArticles',
      'updateSyncDataList: ' + updateSyncDataList
    );

    for (ArticleSyncData__c syncData : updateSyncDataList) {
      queueFactoryInstance.queueDeleteEmbeddedImage(
        articleVersion,
        syncData,
        this,
        mediaService,
        syncDataService
      );
    }
  }

  public List<ArticleSyncData__c> createEmptyArticles(
    Knowledge__kav articleVersion,
    Map<Long, Long> sectionIdUserSegmentId
  ) {
    logHelperInstance.addLog(
      'ArticleService',
      'createArticles',
      'articleVersionId: ' +
      articleVersion.Id +
      ', sectionIdUserSegmentId: ' +
      sectionIdUserSegmentId
    );

    List<ArticleSyncData__c> syncDataList = new List<ArticleSyncData__c>();
    for (Long sectionId : sectionIdUserSegmentId.keySet()) {
      ArticleSyncData__c syncData = createEmptyArticle(
        articleVersion,
        sectionId,
        sectionIdUserSegmentId.get(sectionId) // userSegmentId
      );
      syncDataList.add(syncData);
    }
    return syncDataList;
  }

  public ArticleSyncData__c createEmptyArticle(
    Knowledge__kav articleVersion,
    Long sectionId,
    Long userSegmentId
  ) {
    logHelperInstance.addLog(
      'ArticleService',
      'createArticle',
      'articleVersionId: ' +
      articleVersion.Id +
      ', sectionId: ' +
      sectionId +
      ', userSegmentId: ' +
      userSegmentId
    );

    ZendeskArticle article = prepareArticle(
      articleVersion,
      '',
      this.user,
      userSegmentId
    );
    article = zendeskArticleAPI.createArticle(
      ZENDESK_LOCALE,
      String.valueOf(sectionId),
      article
    );
    logHelperInstance.addLog(
      'ArticleService',
      'createArticle',
      'article created: ' + article
    );

    if (article == null) {
      logHelperInstance.addLog(
        'ArticleService',
        'createArticle',
        'Failed to sync (create) KnowledgeArticleId__c: ' +
        articleVersion.KnowledgeArticleId +
        ' ArticleVersionId__c: ' +
        articleVersion.Id +
        ' ZendeskSectionId__c: ' +
        sectionId
      );

      throw new GPSystemException(GPSystemException.ARTICLE_CREATE_FAIL);
    }

    ArticleSyncData__c articleSyncData = syncDataService.createArticleSyncDataSuccess(
      articleVersion,
      sectionId,
      article.id,
      false,
      false
    );

    return articleSyncData;
  }

  public List<ArticleSyncData__c> cloneSyncStatuses(
    Knowledge__kav articleVersion,
    List<ArticleSyncData__c> currentArticleSyncDataList
  ) {
    List<ArticleSyncData__c> newArticleSyncDataList = new List<ArticleSyncData__c>();
    for (
      ArticleSyncData__c currentArticleSyncData : currentArticleSyncDataList
    ) {
      ArticleSyncData__c newArticleSyncData = cloneSyncStatus(
        articleVersion,
        currentArticleSyncData
      );
      newArticleSyncDataList.add(newArticleSyncData);
    }

    return newArticleSyncDataList;
  }

  public ArticleSyncData__c cloneSyncStatus(
    Knowledge__kav articleVersion,
    ArticleSyncData__c currentArticleSyncData // the synced articleSyncData for this zd section and zd article id. It may correspond with this version or with the previous one
  ) {
    String zendeskArticleId = currentArticleSyncData.ZendeskArticleId__c;
    String zendeskSectionId = currentArticleSyncData.ZendeskSectionId__c;

    // update
    logHelperInstance.addLog(
      'ArticleService',
      'cloneSyncStatus',
      'Cloning sync status with ZendeskArticleId: ' + zendeskArticleId
    );

    ArticleSyncData__c newArticleSyncData;
    if (currentArticleSyncData.ArticleVersionId__c != articleVersion.Id) {
      // if the synced articleSyncData corresponds to a different version, create a new articleSyncData for this version
      newArticleSyncData = syncDataService.createArticleSyncDataSuccess(
        articleVersion,
        Long.valueOf(zendeskSectionId),
        Long.valueOf(zendeskArticleId),
        currentArticleSyncData.ZendeskPromoted__c,
        currentArticleSyncData.ZendeskComments__c
      );
      CustomMetadataDAO metadataDAO = new CustomMetadataDAO();      
      ZendeskArticle article = new ZendeskArticle();
      article.id = Long.valueOf(zendeskArticleId);
      article.user_segment_id = articleVersion.User_Segment_Id__c != null ? Long.valueOf(articleVersion.User_Segment_Id__c)  : Long.valueOf(metadataDAO.getAdminsUserSegmentId());
      if(!test.isRunningTest()) zendeskArticleAPI.updateArticle(ZENDESK_LOCALE, article);  
    } else {
      newArticleSyncData = currentArticleSyncData;
    }

    return newArticleSyncData;
  }

  public String getArticleBody(Knowledge__kav articleVersion) {
    String recordType = articleVersionDAO.getArticleRecordTypeName(
      articleVersion
    );

    String body;
    if (recordType == Enums.ArticleRecordTypes.FAQ.name()) {
      body =
        ((articleVersion.Question__c != null)
          ? articleVersion.Question__c
          : '') +
        '<br><br>' +
        ((articleVersion.Answer__c != null) ? articleVersion.Answer__c : '');
    } else {
      body = (articleVersion.Details__c != null)
        ? articleVersion.Details__c
        : '';
    }

    return body;
  }

  public List<String> archiveArticles(
    Knowledge__kav articleVersion,
    List<ArticleSyncData__c> currentArticleSyncDataList,
    List<SectionMapping__c> sectionMappingsDeleted
  ) {
    List<String> sectionMappingsIds = new List<String>();
    for (SectionMapping__c sectionMappingDeleted : sectionMappingsDeleted) {
      sectionMappingsIds.add(sectionMappingDeleted.ZendeskSectionId__c);
    }

    List<String> archivedZendeskArticleIds = new List<String>();
    for (
      ArticleSyncData__c currentArticleSyncData : currentArticleSyncDataList
    ) {
      if (
        archiveArticle(
          articleVersion,
          currentArticleSyncData,
          sectionMappingsIds
        )
      ) {
        archivedZendeskArticleIds.add(
          currentArticleSyncData.ZendeskArticleId__c
        );
      }
    }
    return archivedZendeskArticleIds;
  }

  private Boolean archiveArticle(
    Knowledge__kav articleVersion,
    ArticleSyncData__c currentArticleSyncData,
    List<String> sectionMappingsDeletedIds
  ) {
    String zendekSectionId = currentArticleSyncData.ZendeskSectionId__c;
    String zendeskArticleId = currentArticleSyncData.ZendeskArticleId__c;

    //archive

    logHelperInstance.addLog(
      'ArticleService',
      'archiveArticle',
      'Archiving article in section: ' +
      zendekSectionId +
      ' with ZendeskArticleId: ' +
      zendeskArticleId
    );
    Boolean archivedArticleResponse = true;

    if (!sectionMappingsDeletedIds.contains(zendekSectionId)) {
      archivedArticleResponse = zendeskArticleAPI.archiveArticle(
        ZENDESK_LOCALE,
        zendeskArticleId
      );
    }

    if (!archivedArticleResponse) {
      logHelperInstance.addLog(
        'ArticleService',
        'archiveArticle',
        'Failed to sync (delete) KnowledgeArticleId__c: ' +
        articleVersion.KnowledgeArticleId +
        ' ArticleVersionId__c: ' +
        articleVersion.Id +
        ' ZendeskArticleId__c: ' +
        zendeskArticleId +
        ' ZendeskSectionId__c: ' +
        zendekSectionId
      );
    } else {
      logHelperInstance.addLog( 
        'ArticleService',
        'archiveArticle',
        'Synced correctly (delete)'
      );
    }

    return archivedArticleResponse;
  }

  @testVisible
  private ZendeskArticle prepareArticle(
    Knowledge__kav articleVersion,
    String body,
    ZendeskUser user,
    Long userSegmentId
  ) {
    ZendeskArticle article = new ZendeskArticle();

    article.title = articleVersion.Title;
    article.body = body;
    article.locale = ZENDESK_LOCALE;
    //article.user_segment_id = userSegmentId;
    article.user_segment_id = articleVersion.User_Segment_Id__c != null ? Long.valueOf(articleVersion.User_Segment_Id__c) : userSegmentId;
    article.permission_group_id = ZENDESK_PERMISSIONGROUPID;
    article.position = 0;
    article.promoted = false;
    article.comments_disabled = true;

    if (user != null) {
      article.author_id = user.id;
    }

    return article;
  }

  public Knowledge__kav getSyncedVersionForArticle(String knowledgeArticleId) {
    List<ArticleSyncData__c> dataList = articleSyncDataDAO.getSyncedArticles(
      knowledgeArticleId
    );

    if (dataList.size() != 0) {
      Knowledge__kav version = articleVersionDAO.findArticleVersionById(
        dataList[0].ArticleVersionId__c
      );

      return version;
    }

    return null;
  }

  @testVisible
  public void deleteTopics(String zendeskArticleId) {
    // get labels
    List<ZendeskLabel> labels = zendeskLabelAPI.getArticleLabels(
      zendeskArticleId,
      ZENDESK_LOCALE
    );

    if (labels != null) {
      // delete all labels
      for (ZendeskLabel label : labels) {
        zendeskLabelAPI.deleteArticleLabel(label.id);
      }
    }
  }

  @testVisible
  public void createTopics(Id articleVersionID, String zendeskArticleId) {
    List<TopicAssignment> topics = TopicDAO.getArticleTopics(articleVersionID);
    for (TopicAssignment topic : topics) {
      ZendeskLabel label = new ZendeskLabel();
      label.name = topic.topic.name;
      zendeskLabelAPI.createLabel(ZENDESK_LOCALE, zendeskArticleId, label);
    }
  }

  public ArticleSyncData__c updateArticleProperties(
    String articleVersionId,
    String sectionId,
    Boolean promoted,
    Boolean comments
  ) {
    logHelperInstance.addLog(
      'ArticleService',
      'promoteArticle',
      'articleVersionId: ' +
      articleVersionId +
      ', sectionId: ' +
      sectionId
    );

    ArticleSyncData__c articleSyncData = syncDataService.findSyncData(
      articleVersionId,
      sectionId
    );

    ZendeskArticle article = new ZendeskArticle();
    article.id = Long.valueOf(articleSyncData.ZendeskArticleId__c);
    article.user_segment_id = articleSyncData.User_Segment_Id__c != null ? Long.valueOf(articleSyncData.User_Segment_Id__c)  : Long.valueOf(metadataDAO.getAdminsUserSegmentId());
    if (promoted != null) {
      article.promoted = promoted;
    }

    if (comments != null) {
      article.comments_disabled = !comments;
    }

    article = zendeskArticleAPI.updateArticle(ZENDESK_LOCALE, article);

    if (article == null) {
      throw new GPSystemException(GPSystemException.PROPERTIES_UPDATE_FAIL);
    }

    if (promoted != null) {
      articleSyncData.ZendeskPromoted__c = promoted;
    }

    if (comments != null) {
      articleSyncData.ZendeskComments__c = comments;
    }

    return articleSyncData;
  }

  public void updateArticle(
    String title,
    String body,
    ArticleSyncData__c syncData
  ) {
    ZendeskTranslation translation = new ZendeskTranslation();
    translation.title = title;
    translation.body = body;

    ZendeskTranslation updatedTranslation = zendeskTranslationAPI.updateTranslation(
      syncData.ZendeskArticleId__c,
      ZENDESK_LOCALE,
      translation
    );

    if (updatedTranslation == null) {
      logHelperInstance.addLog(
        'ArticleService',
        'updateArticleBody',
        'Failed to sync (update article body) KnowledgeArticleId__c: ' +
        syncData.KnowledgeArticleId__c +
        ' ArticleVersionId__c: ' +
        syncData.ArticleVersionId__c +
        ' ZendeskArticleId__c: ' +
        syncData.ZendeskArticleId__c +
        ' ZendeskSectionId__c: ' +
        syncData.ZendeskSectionId__c
      );

      throw new GPSystemException(GPSystemException.ARTICLE_UPDATE_FAIL);
    }
  }
}