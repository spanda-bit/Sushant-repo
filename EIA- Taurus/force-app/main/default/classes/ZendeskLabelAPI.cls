public class ZendeskLabelAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskLabelAPI(ZendeskOAuthToken token, ZendeskUser user) {
    super(token, user);
  }

  public ZendeskLabelAPI() {
  }

  public Boolean createLabel(
    String locale,
    String articleId,
    ZendeskLabel label
  ) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      this.ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/' +
      locale +
      '/articles/' +
      articleId +
      '/labels';

    request.setEndpoint(url);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Bearer ' + this.token.full_token);

    if (user != null) {
      request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
    }

    CreateLabelRequest requestObject = new CreateLabelRequest();
    requestObject.label = label;

    request.setBody(JSON.serialize(requestObject));

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskLabelAPI',
      'createLabel',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 201) {
      return true;
    }

    return false;
  }

  public List<ZendeskLabel> getArticleLabels(String articleId, String locale) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      ZENDESK_BASEURL +
      '/api/v2/help_center/' +
      locale +
      '/articles/' +
      articleId +
      '/labels';

    request.setEndpoint(url);
    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');

    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskLabelAPI',
      'getArticleLabels',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      GetArticleLabelsResponse responseObject = (GetArticleLabelsResponse) JSON.deserialize(
        response.getBody(),
        GetArticleLabelsResponse.class
      );

      List<ZendeskLabel> labels = responseObject.labels;

      return labels;
    }

    return null;
  }

  public Boolean deleteArticleLabel(Long articleLabelId) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/articles/labels/' +
      articleLabelId;

    request.setEndpoint(url);
    request.setMethod('DELETE');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Bearer ' + this.token.full_token);

    if (user != null) {
      request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
    }

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskLabelAPI',
      'deleteArticleLabel',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 204) {
      return true;
    }
    return false;
  }
}