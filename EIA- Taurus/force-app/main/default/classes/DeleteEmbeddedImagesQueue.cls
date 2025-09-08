public class DeleteEmbeddedImagesQueue implements Queueable, Database.AllowsCallouts {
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
  private LogHelper logHelperInstance = new LogHelper();

  public DeleteEmbeddedImagesQueue(
    Knowledge__kav articleVersion,
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    SyncDataService syncDataService
  ) {
    this.articleVersion = articleVersion;
    this.syncData = syncData;
    this.articleService = articleService;
    this.mediaService = mediaService;
    this.syncDataService = syncDataService;
  }

  public void execute(QueueableContext context) {
    try {
      mediaService.deleteEmbeddedImages(syncData.ZendeskArticleId__c);
    } catch (Exception e) {
      logHelperInstance.addLog(
        'SyncDataService',
        'insertArticleSyncDataException',
        'Exception: ' + e.getMessage()
      );
    } finally {
      articleService.queueFactoryInstance.queueArticleSync(
        articleVersion,
        syncData,
        articleService,
        mediaService,
        syncDataService,
        true,
        LogHelper.logs
      );
    }
  }
}