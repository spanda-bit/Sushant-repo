public class DeleteTopicsQueue implements Queueable, Database.AllowsCallouts {
  @testVisible
  private ArticleService articleService;

  @testVisible
  private ArticleSyncData__c syncData;

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  @testVisible
  private List<Log> allLogs = new List<Log>();

  public DeleteTopicsQueue(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    List<Log> logs
  ) {
    this.syncData = syncData;
    this.articleService = articleService;
    this.allLogs.addAll(logs);
  }

  public void execute(QueueableContext context) {
    try {
      articleService.deleteTopics(syncData.ZendeskArticleId__c);

      allLogs.addAll(LogHelper.logs);

      articleService.queueFactoryInstance.queueCreateTopics(
        syncData,
        articleService,
        allLogs
      );
    } catch (Exception e) {
      logHelperInstance.addLog(
        'DeleteTopicsQueue',
        'execute',
        'Exception: ' + e.getMessage()
      );

      EventHelper eventHelper = new EventHelper();
      eventHelper.finishSyncEvent(
        syncData.ArticleVersionId__c,
        null,
        Enums.FinishEventType.TOPICS
      );

      allLogs.addAll(LogHelper.logs);
      logHelperInstance.addLogs(allLogs);
      logHelperInstance.publishLogs();
    }
  }
}