public class SyncArticleQueue implements Queueable, Database.AllowsCallouts {
  @testVisible
  private ArticleService articleService;

  @testVisible
  private MediaService mediaService;

  @testVisible
  private SyncDataService syncDataService;

  @testVisible
  private Knowledge__kav articleVersion;

  @testVisible
  private ArticleSyncData__c syncData;

  @testVisible
  private Boolean isUpdate;

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  @testVisible
  private List<Log> allLogs = new List<Log>();

  // QUEUES

  @testVisible
  private QueueFactory queueFactoryInstance = new QueueFactory();

  public SyncArticleQueue(
    Knowledge__kav articleVersion,
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    SyncDataService syncDataService,
    Boolean isUpdate
  ) {
    this.articleVersion = articleVersion;
    this.syncData = syncData;
    this.articleService = articleService;
    this.mediaService = mediaService;
    this.syncDataService = syncDataService;
    this.isUpdate = isUpdate;
  }

  public SyncArticleQueue(
    Knowledge__kav articleVersion,
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    SyncDataService syncDataService,
    Boolean isUpdate,
    List<Log> logs
  ) {
    this.articleVersion = articleVersion;
    this.syncData = syncData;
    this.articleService = articleService;
    this.mediaService = mediaService;
    this.syncDataService = syncDataService;
    this.isUpdate = isUpdate;
    allLogs.addAll(logs);
  }

  public void execute(QueueableContext context) {
    try {
      String body = articleService.getArticleBody(articleVersion);

      body = mediaService.replaceLinkedArticles(body);

      body = mediaService.syncEmbeddedImages(
        body,
        syncData.ZendeskArticleId__c
      );

      articleService.updateArticle(articleVersion.Title, body, syncData);

      syncDataService.upsertArticleSyncData(syncData);

      allLogs.addAll(LogHelper.logs);
      if (isUpdate) {
        articleService.queueFactoryInstance.queueDeleteAttachments(
          syncData,
          articleService,
          mediaService,
          allLogs
        );
      } else {
        articleService.queueFactoryInstance.queueCreateAttachments(
          syncData,
          articleService,
          mediaService,
          false,
          allLogs
        );
      }

      EventHelper eventHelper = new EventHelper();
      eventHelper.finishSyncEvent(
        syncData.ArticleVersionId__c,
        null,
        Enums.FinishEventType.ARTICLE
      );
    } catch (Exception e) {
      String message = '';
      String exceptionMessage = null;
      if (e instanceof GPUserException) {
        message = e.getMessage();
      } else {
        message = CustomMessages.GENERIC_SYNC_FAIL;
        exceptionMessage = e.getMessage();
      }

      syncDataService.insertArticleSyncDataException(
        articleVersion,
        message,
        exceptionMessage
      );

      allLogs.addAll(LogHelper.logs);
      articleService.queueFactoryInstance.queueLogHelper(allLogs);

      EventHelper eventHelper = new EventHelper();
      eventHelper.finishSyncEvent(
        syncData.ArticleVersionId__c,
        null,
        Enums.FinishEventType.ABORT
      );
    }
  }
}