@isTest(IsParallel=true)
public class IntercomArticleServiceTest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void authenticateOk() {
    IntercomArticleService articleService = new IntercomArticleService();

    IntercomArticlesAPIMock articlesAPIMock = new IntercomArticlesAPIMock();
    articleService.articlesAPI = (IntercomArticlesAPI) Test.createStub(
      IntercomArticlesAPI.class,
      articlesAPIMock
    );

    articleService.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // LogHelperMock
    articleService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    System.Test.startTest();
    articleService.authenticate();
    System.Test.stopTest();

    System.assertEquals(1, articlesAPIMock.setAccessTokenCallCount);
  }

  @isTest
  static void getArticleOk() {
    IntercomArticleService articleService = new IntercomArticleService();

    IntercomArticle actualArticle = new IntercomArticle();
    IntercomArticle expectedArticle = new IntercomArticle();

    expectedArticle.author_id = '1';
    expectedArticle.body = 'Article body';
    expectedArticle.title = 'Article title';
    expectedArticle.description = 'Article description';

    IntercomArticlesAPIMock articlesAPIMock = new IntercomArticlesAPIMock();
    articlesAPIMock.getArticleResponse = expectedArticle;

    articleService.articlesAPI = (IntercomArticlesAPI) Test.createStub(
      IntercomArticlesAPI.class,
      articlesAPIMock
    );

    articleService.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // LogHelperMock
    articleService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    System.Test.startTest();
    actualArticle = articleService.getArticle('1234');
    System.Test.stopTest();

    System.assertEquals(expectedArticle.author_id, actualArticle.author_id);
    System.assertEquals(expectedArticle.body, actualArticle.body);
    System.assertEquals(expectedArticle.title, actualArticle.title);
    System.assertEquals(expectedArticle.description, actualArticle.description);
  }

  @isTest
  static void createArticleOk() {
    IntercomArticleService articleService = new IntercomArticleService();
    IntercomArticlesAPIMock articlesAPIMock = new IntercomArticlesAPIMock();

    articleService.articlesAPI = (IntercomArticlesAPI) Test.createStub(
      IntercomArticlesAPI.class,
      articlesAPIMock
    );

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();
    articleService.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    IntercomMediaServiceMock mediaServiceMock = new IntercomMediaServiceMock();
    articleService.intercomMediaService = (IntercomMediaService) Test.createStub(
      IntercomMediaService.class,
      mediaServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'This is the article\'s title';
    articleVersion.Question__c = 'A very useful question for the company members';
    articleVersion.Answer__c = 'The very well explained answer.';
    articleVersion.UrlName = 'unit-test-article';

    IntercomArticle expectedArticle = new IntercomArticle();
    expectedArticle.author_id = '1';
    expectedArticle.body = 'Body';
    expectedArticle.title = 'Title';

    articlesAPIMock.createArticleResponse = expectedArticle;
    mediaServiceMock.replaceLinkedArticlesResponse = expectedArticle;
    mediaServiceMock.replaceArticleImagesWithS3OnesResponse = expectedArticle;

    articleService.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // LogHelperMock
    articleService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    System.Test.startTest();
    IntercomArticle actualArticle = articleService.createArticle(
      articleVersion,
      'sectionId'
    );
    System.Test.stopTest();

    System.assertEquals(expectedArticle.author_id, actualArticle.author_id);
    System.assertEquals(expectedArticle.body, actualArticle.body);
    System.assertEquals(expectedArticle.title, actualArticle.title);
  }

  @isTest
  static void updateArticleOk() {
    IntercomArticleService articleService = new IntercomArticleService();
    IntercomArticlesAPIMock articlesAPIMock = new IntercomArticlesAPIMock();

    articleService.articlesAPI = (IntercomArticlesAPI) Test.createStub(
      IntercomArticlesAPI.class,
      articlesAPIMock
    );

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();
    articleService.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    IntercomMediaServiceMock mediaServiceMock = new IntercomMediaServiceMock();
    articleService.intercomMediaService = (IntercomMediaService) Test.createStub(
      IntercomMediaService.class,
      mediaServiceMock
    );

    Knowledge__kav articleVersion = new Knowledge__kav();
    articleVersion.Title = 'This is the article\'s title';
    articleVersion.Question__c = 'A very useful question for the company members';
    articleVersion.Answer__c = 'The very well explained answer.';
    articleVersion.UrlName = 'unit-test-article';

    IntercomArticle expectedArticle = new IntercomArticle();
    expectedArticle.author_id = '1';
    expectedArticle.body = 'Body';
    expectedArticle.title = 'Title';

    articlesAPIMock.updateArticleResponse = expectedArticle;
    mediaServiceMock.replaceLinkedArticlesResponse = expectedArticle;
    mediaServiceMock.replaceArticleImagesWithS3OnesResponse = expectedArticle;

    articleService.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // LogHelperMock
    articleService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    System.Test.startTest();
    IntercomArticle actualArticle = articleService.updateArticle(
      articleVersion,
      articleVersion.id
    );
    System.Test.stopTest();

    System.assertEquals(
      expectedArticle.author_id,
      actualArticle.author_id,
      'Should be the same author_id'
    );
    System.assertEquals(
      expectedArticle.body,
      actualArticle.body,
      'Should have the same body'
    );
    System.assertEquals(
      expectedArticle.title,
      actualArticle.title,
      'Should have the same title'
    );
  }

  @isTest
  static void archiveArticleOk() {
    IntercomArticleService articleService = new IntercomArticleService();
    IntercomArticlesAPIMock articlesAPIMock = new IntercomArticlesAPIMock();

    articleService.articlesAPI = (IntercomArticlesAPI) Test.createStub(
      IntercomArticlesAPI.class,
      articlesAPIMock
    );

    ArticleServiceMock articleServiceMock = new ArticleServiceMock();

    articleService.articleService = (ArticleService) Test.createStub(
      ArticleService.class,
      articleServiceMock
    );

    String articleId = '1234';
    articlesAPIMock.archiveArticleResponse = (DeleteIntercomArticleResponse) JSON.deserialize(
      '{"id":' +
      articleId +
      ',"object":"article","deleted":true}',
      DeleteIntercomArticleResponse.class
    );

    articleService.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // LogHelperMock
    articleService.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    System.Test.startTest();
    DeleteIntercomArticleResponse response = articleService.archiveArticle(
      articleId
    );
    System.Test.stopTest();

    System.assertEquals(articleId, response.id + '');
    System.assertEquals(true, response.deleted);
  }
}