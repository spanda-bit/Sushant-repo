public class IntercomMediaService extends BaseService {
  // DAO
  @testVisible
  private IntercomArticleSyncDataDAO articleSyncDataDAO = new IntercomArticleSyncDataDAO();

  @testVisible
  private ArticleVersionDAO articleVersionDAO = new ArticleVersionDAO();

  @testVisible
  private CustomMetadataDAO metadataDAO = new CustomMetadataDAO();

  @testVisible
  protected NamedCredentialsDAO namedCredentialsDAO = new NamedCredentialsDAO();

  // API

  @testVisible
  private S3AttachmentAPI s3AttachmentAPI = new S3AttachmentAPI();

  // UTIL

  @testVisible
  private KnowledgeHelper knowledgeHelper = new KnowledgeHelper();

  // PARAMETERS

  @testVisible
  private String HTML_IMG_PATTERN = metadataDAO.getHtmlImgPattern();

  @testVisible
  private String HTML_LINKED_ARTICLE_PATTERN = metadataDAO.getHtmlLinkedArticlePattern();

  public IntercomMediaService() {
  }
  // replaces links to other articles in SF to the correspondent links in Intercom
  public IntercomArticle replaceLinkedArticles(IntercomArticle article) {
    String body = article.body.unescapeHtml4();
    Pattern myPattern = Pattern.compile(HTML_LINKED_ARTICLE_PATTERN);
    Matcher myMatcher = myPattern.matcher(body);

    while (myMatcher.find()) {
      String articleUrl = myMatcher.group();
      String articleRelativeUrl = articleUrl.substringBetween(
        '"/articles/Knowledge/',
        '"'
      );

      Knowledge__kav articleVersion = articleVersionDAO.findArticleVersionByUrl(
        articleRelativeUrl
      );

      String intercomArticleUrl = '"javascript:void(0)" onclick="return false;" title="Invalid link"';

      if (articleVersion != null) {
        List<IntercomArticleSyncData__c> articleSyncDataList = articleSyncDataDAO.findSyncedSyncData(
          articleVersion.Id
        );

        if (articleSyncDataList != null && articleSyncDataList.size() > 0) {
          IntercomArticleSyncData__c articleSyncData = articleSyncDataList[0];

          if (articleSyncData.IntercomArticleId__c != null) {
            intercomArticleUrl =
              '"' + 
              namedCredentialsDAO.getIntercomHelpCenterEndpoint() +
              '/en/articles/' +
              articleSyncData.IntercomArticleId__c +
              '"';
          }
        }
      }

      body = body.replace(articleUrl, intercomArticleUrl);
    }

    article.body = body;
    return article;
  }

  @testVisible
  public IntercomArticle replaceArticleImagesWithS3Ones(
    IntercomArticle article
  ) {
    String body = article.body.unescapeHtml4();

    Pattern myPattern = Pattern.compile(HTML_IMG_PATTERN);
    Matcher myMatcher = myPattern.matcher(body);

    while (myMatcher.find()) {
      String imgTag = myMatcher.group();
      String imgUrl = imgTag.substringBetween(' src="', '"');
      String fileName = imgTag.substringBetween(' alt="', '"');
      Blob fileContent = knowledgeHelper.getContent(imgUrl);

      String content_url = s3AttachmentAPI.uploadFileAndReturnContentUrl(
        fileName,
        fileContent
      );

      body = body.replace(imgUrl, content_url);
    }

    article.body = body;
    return article;
  }
}