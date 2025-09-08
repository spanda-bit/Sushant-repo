public class QueueFactory {
  public void queueArticleSync(
    Knowledge__kav articleVersion,
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    SyncDataService syncDataService,
    Boolean isUpdate
  ) {
    System.enqueueJob(
      new SyncArticleQueue(
        articleVersion,
        syncData,
        articleService,
        mediaService,
        syncDataService,
        isUpdate
      )
    );
  }

  public void queueArticleSync(
    Knowledge__kav articleVersion,
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    SyncDataService syncDataService,
    Boolean isUpdate,
    List<Log> logs
  ) {
    System.enqueueJob(
      new SyncArticleQueue(
        articleVersion,
        syncData,
        articleService,
        mediaService,
        syncDataService,
        isUpdate,
        logs
      )
    );
  }

  public void queueDeleteEmbeddedImage(
    Knowledge__kav articleVersion,
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    SyncDataService syncDataService
  ) {
    System.enqueueJob(
      new DeleteEmbeddedImagesQueue(
        articleVersion,
        syncData,
        articleService,
        mediaService,
        syncDataService
      )
    );
  }

  public void queueDeleteAttachments(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    List<Log> logs
  ) {
    System.enqueueJob(
      new DeleteAttachmentsQueue(syncData, articleService, mediaService, logs)
    );
  }

  public void queueCreateAttachments(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    MediaService mediaService,
    Boolean isUpdate,
    List<Log> logs
  ) {
    System.enqueueJob(
      new CreateAttachmentsQueue(
        syncData,
        articleService,
        mediaService,
        isUpdate,
        logs
      )
    );
  }

  public void queueDeleteTopics(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    List<Log> logs
  ) {
    System.enqueueJob(new DeleteTopicsQueue(syncData, articleService, logs));
  }

  public void queueCreateTopics(
    ArticleSyncData__c syncData,
    ArticleService articleService,
    List<Log> logs
  ) {
    System.enqueueJob(new CreateTopicsQueue(syncData, articleService, logs));
  }

  public void queueLogHelper(List<Log> logs) {
    System.enqueueJob(new LogHelper(logs));
  }
}