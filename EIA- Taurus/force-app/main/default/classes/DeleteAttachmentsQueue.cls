public class DeleteAttachmentsQueue implements Queueable, Database.AllowsCallouts {
  @testVisible
  private ArticleService articleService;

  @testVisible
  private MediaService mediaService;

  @testVisible
  private ArticleSyncData__c syncData;

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  @testVisible
  private List<Log> allLogs = new List<Log>();

  public DeleteAttachmentsQueue(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    List<Log> logs
  ) {
    this.syncData = syncData;
    this.articleService = articleService;
    this.mediaService = mediaService;
    this.allLogs.addAll(logs);
  }

  public void execute(QueueableContext context) {
    try {
      mediaService.deleteAttachments(syncData.ZendeskArticleId__c);

      allLogs.addAll(LogHelper.logs);

      articleService.queueFactoryInstance.queueCreateAttachments(
        syncData,
        articleService,
        mediaService,
        true,
        allLogs
      );
    } catch (Exception e) {
      logHelperInstance.addLog(
        'DeleteAttachmentsQueue',
        'execute',
        'Exception: ' + e.getMessage()
      );

      EventHelper eventHelper = new EventHelper();
      eventHelper.finishSyncEvent(
        syncData.ArticleVersionId__c,
        null,
        Enums.FinishEventType.ATTACHMENTS
      );

      allLogs.addAll(LogHelper.logs);

      articleService.queueFactoryInstance.queueDeleteTopics(
        syncData,
        articleService,
        allLogs
      );
    }
  }
}