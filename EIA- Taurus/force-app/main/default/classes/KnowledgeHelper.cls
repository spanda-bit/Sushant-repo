public class KnowledgeHelper {
  public KnowledgeHelper() {
  }

  public void publishArticle(String articleId) {
    KbManagement.PublishingService.publishArticle(articleId, true);
  }

  public void archiveArticle(String articleId) {
    KbManagement.PublishingService.archiveOnlineArticle(articleId, null);
  }

  public Blob getContent(String imgUrl) {
    PageReference page = new PageReference(imgUrl);

    Blob fileContent = Test.isRunningTest()
      ? Blob.valueOf('UNIT.TEST')
      : page.getContent();
    return fileContent;
  }

  public String getArticlePublishStatus(Knowledge__kav article) {
    //Wrapper method just for Unit Tests

    return article.PublishStatus;
  }
}