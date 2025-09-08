@isTest(IsParallel=true)
public class MediaServiceTest {
  @isTest
  static void replaceLinkedArticlesOk() {
    MediaService mediaService = new MediaService();

    // prepare parameters

    mediaService.ZENDESK_BASEURL_NO_AUTH = 'www.gpzendesk.com';
    mediaService.ZENDESK_LOCALE = 'en-us';

    // prepare LogHelper mock

    LogHelperMock logHelperMock = new LogHelperMock();

    mediaService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare ArticleVersionDAO mock

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Id = 'ka05Y000001npVCQAY';

    ArticleVersionDAOMock articleVersionDAOMock = new ArticleVersionDAOMock();
    articleVersionDAOMock.articleVersionToReturn = articleVersion;

    mediaService.articleVersionDAO = (ArticleVersionDAO) Test.createStub(
      ArticleVersionDAO.class,
      articleVersionDAOMock
    );

    // prepare ArticleSyncDataDAO mock

    List<ArticleSyncData__c> dataList = new List<ArticleSyncData__c>();
    ArticleSyncData__c data = new ArticleSyncData__c();
    data.ZendeskArticleId__c = '1234';
    dataList.add(data);

    ArticleSyncDataDAOMock articleSyncDataDAOMock = new ArticleSyncDataDAOMock();
    articleSyncDataDAOMock.dataToReturn = dataList;

    mediaService.articleSyncDataDAO = (ArticleSyncDataDAO) Test.createStub(
      ArticleSyncDataDAO.class,
      articleSyncDataDAOMock
    );

    // test

    String body = '<a target="_blank" href="/articles/Knowledge/referenced-article">Reference to another article here</a>';

    System.Test.startTest();
    body = mediaService.replaceLinkedArticles(body);
    System.Test.stopTest();

    String expectedBody = '<a target="_blank" href="www.gpzendesk.com/hc/en-us/articles/1234">Reference to another article here</a>';

    System.assertEquals(expectedBody, body, '');
  }

  /*
  @isTest
  static void syncEmbededImagesNoArticle() {
    // prepare CustomMetadataDAO mock 

    MediaService mediaService = new MediaService();

    mediaService.metadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // prepare ZendeskAttachmentAPI mock 

    ZendeskAttachmentAPIMock zendeskAttachmentAPIMock = new ZendeskAttachmentAPIMock();

    ZendeskAttachment attch = new ZendeskAttachment();
    attch.id = 244;
    attch.content_url = 'replacedContent';

    zendeskAttachmentAPIMock.createUnassociatedAttachment = attch;

    mediaService.zendeskAttachmentAPI = (ZendeskAttachmentAPI) Test.createStub(
      ZendeskAttachmentAPI.class,
      zendeskAttachmentAPIMock
    );

    String body = 'A test body with an image <img src="imageUrl" alt="testImage">';

    String result = mediaService.syncEmbeddedImages(body, null);

    System.assertEquals(
      result,
      'A test body with an image <img src="replacedContent" alt="testImage">'
    );
  }
  */

  @isTest
  static void syncEmbededImagesForArticle() {
    /*** prepare CustomMetadataDAO mock ***/

    MediaService mediaService = new MediaService();

    mediaService.metadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    /*** prepare ZendeskAttachmentAPI mock ***/

    ZendeskAttachmentAPIMock zendeskAttachmentAPIMock = new ZendeskAttachmentAPIMock();

    ZendeskAttachment attch = new ZendeskAttachment();
    attch.id = 244;
    attch.content_url = 'replacedContent';

    zendeskAttachmentAPIMock.createArticleAttachmentResponse = attch;

    mediaService.zendeskAttachmentAPI = (ZendeskAttachmentAPI) Test.createStub(
      ZendeskAttachmentAPI.class,
      zendeskAttachmentAPIMock
    );

    String body = 'A test body with an image <img src="imageUrl" alt="testImage">';

    String result = mediaService.syncEmbeddedImages(body, 'fakeID');

    System.assertEquals(
      result,
      'A test body with an image <img src="replacedContent" alt="testImage">'
    );
  }

  @isTest
  static void deleteEmbeddedImagesOk() {
    /*** prepare CustomMetadataDAO mock ***/

    MediaService mediaService = new MediaService();

    mediaService.metadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    /*** prepare ZendeskAttachmentAPI mock ***/

    ZendeskAttachmentAPIMock zendeskAttachmentAPIMock = new ZendeskAttachmentAPIMock();

    List<ZendeskAttachment> attachments = new List<ZendeskAttachment>();
    ZendeskAttachment attachment1 = new ZendeskAttachment();
    ZendeskAttachment attachment2 = new ZendeskAttachment();
    attachments.add(attachment1);
    attachments.add(attachment2);
    zendeskAttachmentAPIMock.getArticleInlineAttachmentsResponse = attachments;

    mediaService.zendeskAttachmentAPI = (ZendeskAttachmentAPI) Test.createStub(
      ZendeskAttachmentAPI.class,
      zendeskAttachmentAPIMock
    );

    mediaService.deleteEmbeddedImages('fakeID');

    System.assertEquals(
      2,
      zendeskAttachmentAPIMock.deleteArticleAttachmentCalls
    );
  }

  @isTest
  static void deleteAttachmentsOk() {
    MediaService mediaService = new MediaService();

    // prepare ZendeskAttachmentAPI mock

    ZendeskAttachmentAPIMock zendeskAttachmentAPIMock = new ZendeskAttachmentAPIMock();

    List<ZendeskAttachment> attachments = new List<ZendeskAttachment>();

    ZendeskAttachment attachment1 = new ZendeskAttachment();
    attachment1.id = 12;
    attachment1.inline = true;
    attachments.add(attachment1);

    ZendeskAttachment attachment2 = new ZendeskAttachment();
    attachment2.id = 34;
    attachment2.inline = false;
    attachments.add(attachment2);

    zendeskAttachmentAPIMock.getArticleInlineAttachmentsResponse = attachments;

    mediaService.zendeskAttachmentAPI = (ZendeskAttachmentAPI) Test.createStub(
      ZendeskAttachmentAPI.class,
      zendeskAttachmentAPIMock
    );

    System.Test.startTest();
    mediaService.deleteAttachments('123');
    System.Test.stopTest();

    System.assertEquals(
      zendeskAttachmentAPIMock.getArticleAttachmentsCalls,
      1,
      ''
    );
    System.assertEquals(
      zendeskAttachmentAPIMock.deleteArticleAttachmentCalls,
      1,
      ''
    );
  }

  @isTest
  static void createAttachmentsOk() {
    MediaService mediaService = new MediaService();

    // prepare FileDAO mock

    ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
    contentDocumentLink.ContentDocumentId = 'ka04x000001Qx6AAAS';

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    contentDocumentLinks.add(contentDocumentLink);

    ContentVersion contentVersion = new ContentVersion();
    contentVersion.title = 'Test';
    contentVersion.VersionData = Blob.valueOf('Test');

    FileDAOMock fileDAOMock = new FileDAOMock();
    fileDAOMock.dataToReturn = contentDocumentLinks;
    fileDAOMock.versionToReturn = contentVersion;

    mediaService.fileDAO = (FileDAO) Test.createStub(
      FileDAO.class,
      FileDAOMock
    );

    // prepare ZendeskAttachmentAPI mock

    ZendeskAttachmentAPIMock zendeskAttachmentAPIMock = new ZendeskAttachmentAPIMock();

    mediaService.zendeskAttachmentAPI = (ZendeskAttachmentAPI) Test.createStub(
      ZendeskAttachmentAPI.class,
      zendeskAttachmentAPIMock
    );

    System.Test.startTest();
    mediaService.createAttachments('ka05Y000001nff4QAA', '123');
    System.Test.stopTest();

    System.assertEquals(
      zendeskAttachmentAPIMock.createArticleAttachmentCalls,
      1,
      ''
    );
  }

  @isTest
  static void getArticleFilesOk() {
    MediaService mediaService = new MediaService();
    /*** prepare FileDAO mock ***/

    ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
    contentDocumentLink.ContentDocumentId = 'ka04x000001Qx6AAAS';

    List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
    contentDocumentLinks.add(contentDocumentLink);

    FileDAOMock fileDAOMock = new FileDAOMock();
    fileDAOMock.dataToReturn = contentDocumentLinks;

    mediaService.fileDAO = (FileDAO) Test.createStub(
      FileDAO.class,
      fileDAOMock
    );

    List<ContentDocumentLink> response = null;
    System.Test.startTest();
    response = mediaService.getArticleFiles('kA05Y000001iaH0SAI');
    System.Test.stopTest();

    System.assertEquals(response.size(), contentDocumentLinks.size());
  }

  @isTest
  static void getContentVersionOk() {
    MediaService mediaService = new MediaService();
    /*** prepare FileDAO mock ***/
    ContentVersion contentVersion = new ContentVersion();
    contentVersion.title = 'Test';
    contentVersion.VersionData = Blob.valueOf('Test');

    FileDAOMock fileDAOMock = new FileDAOMock();
    fileDAOMock.versionToReturn = contentVersion;

    mediaService.fileDAO = (FileDAO) Test.createStub(
      FileDAO.class,
      fileDAOMock
    );

    ContentVersion response = null;
    System.Test.startTest();
    response = mediaService.getContentVersion('kA05Y000001iaH0SAI');
    System.Test.stopTest();

    System.assertEquals(response.title, contentVersion.title);
  }
}