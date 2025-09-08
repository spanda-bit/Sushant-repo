public class ZendeskOauthAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  // PARAMETERS
  private final String ZENDESK_OAUTH_CLIENTID = metadataDAO.getZendeskOAuthClientID();

  public ZendeskOAuthToken createOAuthToken(CreateTokenRequest requestBody) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    requestBody.token.client_id = Long.valueOf(ZENDESK_OAUTH_CLIENTID);

    String url = ZENDESK_BASEURL + '/api/v2/oauth/tokens';

    request.setEndpoint(url);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN); 

    request.setBody(JSON.serialize(requestBody));

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskOauthAPI',
      'createOAuthToken',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      CreateOAuthTokenResponse responseObject = (CreateOAuthTokenResponse) JSON.deserialize(
        response.getBody(),
        CreateOAuthTokenResponse.class
      );

      ZendeskOAuthToken token = responseObject.token;

      return token;
    }

    return null;
  }
}