public class ZendeskTranslationAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskTranslationAPI(ZendeskOAuthToken token, ZendeskUser user) {
    super(token, user);
  }

  public ZendeskTranslationAPI() {
  }

  public ZendeskTranslation updateTranslation(
    String articleId,
    String locale,
    ZendeskTranslation translation
  ) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      this.ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/articles/' +
      articleId +
      '/translations/' +
      locale;

    request.setEndpoint(url);
    request.setMethod('PUT');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Bearer ' + this.token.full_token);

    if (this.user != null) {
      request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
    }

    UpdateTranslationRequest requestObject = new UpdateTranslationRequest();
    requestObject.translation = translation;

    request.setBody(JSON.serialize(requestObject));

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskTranslationAPI',
      'updateTranslation',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      UpdateTranslationResponse responseObject = (UpdateTranslationResponse) JSON.deserialize(
        response.getBody(),
        UpdateTranslationResponse.class
      );

      translation = responseObject.translation;

      return translation;
    }

    return null;
  }

  public ZendeskTranslation updateSectionTranslation(
    String sectionId,
    String locale,
    ZendeskTranslation translation
  ) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      this.ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/sections/' +
      sectionId +
      '/translations/' +
      locale;

    request.setEndpoint(url);
    request.setMethod('PUT');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Bearer ' + this.token.full_token);

    if (this.user != null) {
      request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
    }

    UpdateTranslationRequest requestObject = new UpdateTranslationRequest();
    requestObject.translation = translation;

    request.setBody(JSON.serialize(requestObject, true));

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskTranslationAPI',
      'updateSectionTranslation',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      UpdateTranslationResponse responseObject = (UpdateTranslationResponse) JSON.deserialize(
        response.getBody(),
        UpdateTranslationResponse.class
      );

      translation = responseObject.translation;

      return translation;
    }

    return null;
  }
}