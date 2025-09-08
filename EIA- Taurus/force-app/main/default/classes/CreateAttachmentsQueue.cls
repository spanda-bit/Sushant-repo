public class CreateAttachmentsQueue implements Queueable, Database.AllowsCallouts {
  @testVisible
  private ArticleService articleService;

  @testVisible
  private MediaService mediaService;

  @testVisible
  private ArticleSyncData__c syncData;

  @testVisible
  private Boolean isUpdate;

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  @testVisible
  private List<Log> allLogs = new List<Log>();

  public CreateAttachmentsQueue(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    Boolean isUpdate,
    List<Log> logs
  ) {
    this.syncData = syncData;
    this.articleService = articleService;
    this.mediaService = mediaService;
    this.isUpdate = isUpdate;
    this.allLogs.addAll(logs);
  }

  public void execute(QueueableContext context) {
    try {
      mediaService.createAttachments(
        syncData.ArticleVersionId__c,
        syncData.ZendeskArticleId__c
      );
    } catch (Exception e) {
      logHelperInstance.addLog(
        'CreateAttachmentsQueue',
        'execute',
        'Exception: ' + e.getMessage()
      );
    } finally {
      allLogs.addAll(LogHelper.logs);

      EventHelper eventHelper = new EventHelper();
      eventHelper.finishSyncEvent(
        syncData.ArticleVersionId__c,
        null,
        Enums.FinishEventType.ATTACHMENTS
      );

      if (isUpdate) {
        articleService.queueFactoryInstance.queueDeleteTopics(
          syncData,
          articleService,
          allLogs
        );
      } else {
        articleService.queueFactoryInstance.queueCreateTopics(
          syncData,
          articleService,
          allLogs
        );
      }
    }
  }
}