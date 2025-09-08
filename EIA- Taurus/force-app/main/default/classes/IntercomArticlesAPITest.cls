@isTest(IsParallel=true)
public class IntercomArticlesAPITest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void setAccessTokenOk() {
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomArticlesAPI.setAccessToken();
    Test.stopTest();

    System.assertEquals('0', intercomArticlesAPI.accessToken);
  }

  @isTest
  static void getArticleOk() {
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();
    IntercomArticle expectedArticle = new IntercomArticle();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    expectedArticle.author_id = '1';
    expectedArticle.body = 'Article body';
    expectedArticle.title = 'Article title';
    expectedArticle.description = 'Article description';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(expectedArticle),
      new Map<String, String>()
    );
    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    IntercomArticle article = intercomArticlesAPI.getArticle('1234');
    Test.stopTest();

    System.assertEquals(expectedArticle.author_id, article.author_id);
    System.assertEquals(expectedArticle.body, article.body);
    System.assertEquals(expectedArticle.title, article.title);
    System.assertEquals(expectedArticle.description, article.description);
  }

  @isTest
  static void getArticleNotOk() {
    GPSystemException e;
    IntercomArticle article;
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();
    IntercomArticle expectedArticle = new IntercomArticle();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    String body = '{"type":"error.list","request_id":"t200g","errors":[{"code":"not_found","message":"Resource Not Found"}]}';
    HttpMockFactory mock = new HttpMockFactory(
      404,
      'NOT FOUND',
      body,
      new Map<String, String>()
    );
    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    try {
      article = intercomArticlesAPI.getArticle('1234');
    } catch (GPSystemException gpEx) {
      e = gpEx;
    }
    Test.stopTest();

    System.assertEquals(null, article);
    System.assertEquals(
      GPSystemException.INTERCOM_GET_ARTICLE_FAIL + '1234',
      e.getMessage()
    );
  }

  @isTest
  static void createArticleOk() {
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    IntercomArticle article = new IntercomArticle();
    article.id = '1001';
    article.title = 'Test article';
    article.body = '<p>This is the body</>';
    article.author_id = '1';
    article.state = 'published';
    article.parent_id = '1';
    article.parent_type = 'collection';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(article),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    IntercomArticle actualArticle;
    Test.startTest();
    actualArticle = intercomArticlesAPI.createArticle(article);
    Test.stopTest();

    System.assertEquals(
      article.title,
      actualArticle.title,
      'Titles should be equal'
    );
    System.assertEquals(
      article.parent_id,
      actualArticle.parent_id,
      'Article parents should be equal'
    );
  }

  @isTest
  static void createArticleNotOk() {
    String exceptionMessage;
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    IntercomArticle article = new IntercomArticle();
    article.id = '1001';
    article.title = 'Test article';
    article.body = '<p>This is the body</>';
    article.author_id = '1';
    article.state = 'published';
    article.parent_id = '1';
    article.parent_type = 'collection';

    HttpMockFactory mock = new HttpMockFactory(
      500,
      'Internal Server Error',
      JSON.serialize(article),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    IntercomArticle actualArticle;

    Test.startTest();

    try {
      actualArticle = intercomArticlesAPI.createArticle(article);
    } catch (GPSystemException e) {
      exceptionMessage = e.getMessage();
    }

    Test.stopTest();

    System.assertEquals(
      exceptionMessage,
      GPSystemException.INTERCOM_CREATE_ARTICLE_FAIL,
      'Correct error message should be thrown'
    );
  }

  @isTest
  static void updateArticleOk() {
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    IntercomArticle article = new IntercomArticle();
    article.id = '1001';
    article.title = 'Updated article';
    article.body = '<p>This is an update</>';
    article.author_id = '1';
    article.state = 'published';
    article.parent_id = '1';
    article.parent_type = 'collection';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(article),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    IntercomArticle actualArticle;
    Test.startTest();
    actualArticle = intercomArticlesAPI.updateArticle(article, article.id);
    Test.stopTest();

    System.assertEquals(
      article.title,
      actualArticle.title,
      'Article title should be equal'
    );
    System.assertEquals(
      article.parent_id,
      actualArticle.parent_id,
      'Article parent should be equal'
    );
  }

  @isTest
  static void updateArticleNotOk() {
    String exceptionMessage;
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    IntercomArticle article = new IntercomArticle();
    article.id = '1001';
    article.title = 'Updated article';
    article.body = '<p>This is the body</>';
    article.author_id = '1';
    article.state = 'published';
    article.parent_id = '1';
    article.parent_type = 'collection';

    HttpMockFactory mock = new HttpMockFactory(
      500,
      'Internal Server Error',
      JSON.serialize(article),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    IntercomArticle actualArticle;

    Test.startTest();

    try {
      actualArticle = intercomArticlesAPI.updateArticle(article, article.id);
    } catch (GPSystemException e) {
      exceptionMessage = e.getMessage();
    }

    Test.stopTest();

    System.assertEquals(
      exceptionMessage,
      GPSystemException.INTERCOM_UPDATE_ARTICLE_FAIL,
      'Correct error message should be thrown'
    );
  }

  @isTest
  static void archiveArticleOk() {
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    String articleId = '1234';
    String body = '{"id":' + articleId + ',"object":"article","deleted":true}';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      body,
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    DeleteIntercomArticleResponse response = intercomArticlesAPI.archiveArticle(
      articleId
    );
    System.Test.stopTest();

    System.assertEquals(articleId, response.id + '');
    System.assertEquals(true, response.deleted);
  }

  @isTest
  static void archiveArticleNotOk() {
    String exceptionMessage;
    IntercomArticlesAPI intercomArticlesAPI = new IntercomArticlesAPI();

    intercomArticlesAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    String articleId = '1234';
    String body = '{"id":' + articleId + ',"object":"article","deleted":false}';

    HttpMockFactory mock = new HttpMockFactory(
      500,
      'Internal Server Error',
      body,
      new Map<String, String>()
    );

    // LogHelperMock
    intercomArticlesAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Test.startTest();

    try {
      intercomArticlesAPI.archiveArticle(articleId);
    } catch (GPSystemException e) {
      exceptionMessage = e.getMessage();
    }

    Test.stopTest();

    System.assertEquals(
      GPSystemException.INTERCOM_DELETE_ARTICLE_FAIL,
      exceptionMessage,
      'Correct error message should be thrown'
    );
  }
}