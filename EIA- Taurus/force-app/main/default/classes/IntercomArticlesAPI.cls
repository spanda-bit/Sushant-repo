public with sharing class IntercomArticlesAPI extends IntercomAPI {
  static final String ARTICLES_URL = '/articles';
  static final String CLASS_NAME = IntercomArticlesAPI.class.getName();

  public IntercomArticlesAPI(String accessToken) {
    super(accessToken);
  }

  public IntercomArticlesAPI() {
  }

  public IntercomArticle getArticle(String id) {
    HttpResponse response = httpGet(ARTICLES_URL + '/' + id);
    logApiResponse(response, 'IntercomArticlesAPI', 'getArticle');

    if (response.getStatusCode() != 200) {
      throw new GPSystemException(
        GPSystemException.INTERCOM_GET_ARTICLE_FAIL + id
      );
    }

    return (IntercomArticle) JSON.deserialize(
      response.getBody(),
      IntercomArticle.class
    );
  }

  public IntercomArticle createArticle(IntercomArticle article) {
    String requestBody = JSON.serialize(article, true);
    HttpResponse response = httpPost(ARTICLES_URL, requestBody);
    system.debug('Intercom createArticle response '+response.getStatusCode());
	system.debug('Intercom createArticle response '+response.getBody());
    if (response.getStatusCode() != 200) {
      logApiResponse(response, 'IntercomArticlesAPI', 'createArticle');
      throw new GPSystemException(
        GPSystemException.INTERCOM_CREATE_ARTICLE_FAIL
      );
    }

    return (IntercomArticle) JSON.deserialize(
      response.getBody(),
      IntercomArticle.class
    );
  }

  public IntercomArticle updateArticle(
    IntercomArticle article,
    String articleId
  ) {
    String requestBody = JSON.serialize(article, true);
    HttpResponse response = httpPut(
      ARTICLES_URL +
      '/' +
      articleId,
      requestBody
    );

    if (response.getStatusCode() != 200) {
      logApiResponse(response, 'IntercomArticlesAPI', 'updateArticle');
      throw new GPSystemException(
        GPSystemException.INTERCOM_UPDATE_ARTICLE_FAIL
      );
    }

    return (IntercomArticle) JSON.deserialize(
      response.getBody(),
      IntercomArticle.class
    );
  }

  public DeleteIntercomArticleResponse archiveArticle(String id) {
    HttpResponse response = httpDelete(ARTICLES_URL + '/' + id);

    if (response.getStatusCode() != 200) {
      logApiResponse(response, 'IntercomArticlesAPI', 'archiveArticle');
      throw new GPSystemException(
        GPSystemException.INTERCOM_DELETE_ARTICLE_FAIL
      );
    }

    return (DeleteIntercomArticleResponse) JSON.deserialize(
      response.getBody(),
      DeleteIntercomArticleResponse.class
    );
  }

  private void logApiResponse(HttpResponse response, String methodName) {
    logApiResponse(response, CLASS_NAME, methodName);
  }
}