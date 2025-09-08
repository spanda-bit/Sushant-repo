public class CreateTopicsQueue implements Queueable, Database.AllowsCallouts {
  @testVisible
  private ArticleService articleService;

  @testVisible
  private ArticleSyncData__c syncData;

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  @testVisible
  private List<Log> allLogs = new List<Log>();

  public CreateTopicsQueue(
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
      articleService.createTopics(
        syncData.ArticleVersionId__c,
        syncData.ZendeskArticleId__c
      );
    } catch (Exception e) {
      logHelperInstance.addLog(
        'SyncDataService',
        'insertArticleSyncDataException',
        'Exception: ' + e.getMessage()
      );
    } finally {
      allLogs.addAll(LogHelper.logs);

      logHelperInstance.addLogs(allLogs);
      logHelperInstance.publishLogs();

      EventHelper eventHelper = new EventHelper();
      eventHelper.finishSyncEvent(
        syncData.ArticleVersionId__c,
        null,
        Enums.FinishEventType.TOPICS
      );
    }
  }
}