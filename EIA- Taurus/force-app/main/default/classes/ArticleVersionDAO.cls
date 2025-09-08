public class ArticleVersionDAO {
  public Knowledge__kav findArticleVersionById(Id articleVersionId) {
    Knowledge__kav articleVersion = [
      SELECT
        Id,
        Title,
        ArticleCreatedDate,
        CreatedById,
        Question__c,
        Answer__c,
        Details__c,
        VersionNumber,
        KnowledgeArticleId,
        PublishStatus,
        ZendeskPromoted__c,
        RecordTypeId,
        User_Segment_Id__c
      FROM Knowledge__kav
      WHERE Id = :articleVersionId
    ];
    return articleVersion;
  }

  public Knowledge__kav findArticleVersionByUrl(String url) {
    List<Knowledge__kav> articleVersions = [
      SELECT Id, KnowledgeArticleId, PublishStatus, UrlName
      FROM Knowledge__kav
      WHERE UrlName = :url AND PublishStatus = 'Online'
    ];
    return (articleVersions != null &&
      articleVersions.size() > 0)
      ? articleVersions[0]
      : null;
  }

  @AuraEnabled
  public static List<Knowledge__kav> getArticles(
    List<String> articleVersionIds
  ) {
    List<Knowledge__kav> articleTitles = [
      SELECT Title, PublishStatus
      FROM Knowledge__kav
      WHERE Id IN :articleVersionIds
    ];
    return articleTitles;
  }

  public Boolean existsDraftVersionOfArticle(Id knowledgeArticleId) {
    return [
        SELECT COUNT()
        FROM Knowledge__kav
        WHERE
          KnowledgeArticleId = :knowledgeArticleId
          AND PublishStatus = 'Draft'
      ] > 0;
  }

  public String getArticleRecordTypeName(Knowledge__kav articleVersion) {
    return Schema.SObjectType.Knowledge__kav.getRecordTypeInfosById()
      .get(articleVersion.RecordTypeId)
      .getDeveloperName();
  }
}