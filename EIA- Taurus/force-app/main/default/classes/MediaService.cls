public class MediaService extends BaseService {
  // DAO

  @testVisible
  private CustomMetadataDAO metadataDAO = new CustomMetadataDAO();

  @testVisible
  private ArticleVersionDAO articleVersionDAO = new ArticleVersionDAO();

  @testVisible
  private ArticleSyncDataDAO articleSyncDataDAO = new ArticleSyncDataDAO();

  @testVisible
  private FileDAO fileDAO = new FileDAO();

  // API

  @testVisible
  private ZendeskAttachmentAPI zendeskAttachmentAPI = new ZendeskAttachmentAPI();

  // UTIL

  @testVisible
  private KnowledgeHelper knowledgeHelper = new KnowledgeHelper();

  @testVisible
  private LogHelper logHelperInstance = new LogHelper();

  // PARAMETERS

  @testVisible
  private String HTML_IMG_PATTERN = metadataDAO.getHtmlImgPattern();

  @testVisible
  private String HTML_LINKED_ARTICLE_PATTERN = metadataDAO.getHtmlLinkedArticlePattern();

  @testVisible
  private String ZENDESK_BASEURL_NO_AUTH = metadataDAO.getZendeskBaseURL();

  @testVisible
  private String ZENDESK_LOCALE = metadataDAO.getZendeskLocale();

  public MediaService() {
  }

  public MediaService(ZendeskOAuthToken token, ZendeskUser user) {
    zendeskAttachmentAPI = new ZendeskAttachmentAPI(token, user);
  }

  public override void setOAuthToken(ZendeskOAuthToken token) {
    super.setOAuthToken(token);

    this.zendeskAttachmentAPI.setOAuthToken(token);
  }

  public override void setUser(ZendeskUser user) {
    super.setUser(user);

    this.zendeskAttachmentAPI.setUser(user);
  }

  @testVisible
  public String syncEmbeddedImages(String body, String articleId) {
    List<Long> attachmentIds = new List<Long>();

    body = body.unescapeHtml4();

    Pattern myPattern = Pattern.compile(HTML_IMG_PATTERN);
    Matcher myMatcher = myPattern.matcher(body);

    while (myMatcher.find()) {
      String imgTag = myMatcher.group();
      String imgUrl = imgTag.substringBetween(' src="', '"');
      String fileName = imgTag.substringBetween(' alt="', '"');
      Blob fileContent = knowledgeHelper.getContent(imgUrl);

      ZendeskAttachment attachment = zendeskAttachmentAPI.createArticleAttachment(
        ZENDESK_LOCALE,
        articleId,
        fileName,
        fileContent,
        true
      );

      body = body.replace(imgUrl, attachment.content_url);
    }

    return body;
  }

  public void deleteEmbeddedImages(String articleId) {
    // get inline attachments
    List<ZendeskAttachment> attachments = zendeskAttachmentAPI.getArticleInlineAttachments(
      articleId,
      ZENDESK_LOCALE
    );

    if (attachments != null) {
      // delete all inline attachments
      for (ZendeskAttachment attachment : attachments) {
        zendeskAttachmentAPI.deleteArticleAttachment(attachment.id);
      }
    }
  }

  // replaces links to other articles in SF to the correspondent links in ZD
  public String replaceLinkedArticles(String body) {
    Pattern myPattern = Pattern.compile(HTML_LINKED_ARTICLE_PATTERN);
    Matcher myMatcher = myPattern.matcher(body);

    while (myMatcher.find()) {
      String articleUrl = myMatcher.group();

      logHelperInstance.addLog(
        'MediaService',
        'replaceLinkedArticles',
        'articleUrl: ' + articleUrl
      );

      String articleRelativeUrl = articleUrl.substringBetween(
        '"/articles/Knowledge/',
        '"'
      );

      logHelperInstance.addLog(
        'MediaService',
        'replaceLinkedArticles',
        'articleRelativeUrl: ' + articleRelativeUrl
      );

      Knowledge__kav articleVersion = articleVersionDAO.findArticleVersionByUrl(
        articleRelativeUrl
      );

      String zendeskArticleUrl = '"javascript:void(0)" onclick="return false;" title="Invalid link"';

      if (articleVersion != null) {
        List<ArticleSyncData__c> articleSyncDataList = articleSyncDataDAO.findSyncedSyncData(
          articleVersion.Id
        );

        if (articleSyncDataList != null && articleSyncDataList.size() > 0) {
          ArticleSyncData__c articleSyncData = articleSyncDataList[0];

          if (articleSyncData.ZendeskArticleId__c != null) {
            zendeskArticleUrl =
              '"' +
              ZENDESK_BASEURL_NO_AUTH +
              '/hc/' +
              ZENDESK_LOCALE +
              '/articles/' +
              articleSyncData.ZendeskArticleId__c +
              '"';
          }
        }
      }

      body = body.replace(articleUrl, zendeskArticleUrl);
    }

    return body;
  }

  public void deleteAttachments(String ZendeskArticleId) {
    List<ZendeskAttachment> attachments = zendeskAttachmentAPI.getArticleAttachments(
      ZendeskArticleId,
      ZENDESK_LOCALE
    );

    if (attachments != null) {
      // delete all non inline attachments
      for (ZendeskAttachment attachment : attachments) {
        if (!attachment.inline) {
          zendeskAttachmentAPI.deleteArticleAttachment(attachment.id);
        }
      }
    }
  }

  public void createAttachments(Id articleId, String ZendeskArticleId) {
    List<ContentDocumentLink> documentLinks = fileDAO.getArticleFiles(
      articleId
    );

    for (ContentDocumentLink documentLink : documentLinks) {
      ContentVersion content = fileDAO.getContentVersion(
        documentLink.ContentDocumentId
      );

      zendeskAttachmentAPI.createArticleAttachment(
        ZENDESK_LOCALE,
        ZendeskArticleId,
        content.Title +
        '.' +
        content.FileExtension,
        content.VersionData,
        false
      );
    }
  }

  public List<ContentDocumentLink> getArticleFiles(ID articleId) {
    return fileDAO.getArticleFiles(articleId);
  }

  public ContentVersion getContentVersion(ID ContentDocumentId) {
    return fileDAO.getContentVersion(ContentDocumentId);
  }
}