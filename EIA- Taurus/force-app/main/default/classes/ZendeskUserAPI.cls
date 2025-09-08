public class ZendeskUserAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskUser getUser(String userEmail) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url = ZENDESK_BASEURL + '/api/v2/users/search?query=' + userEmail;

    request.setEndpoint(url);
    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskUserAPI',
      'getUser',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      GetUserResponse responseObject = (GetUserResponse) JSON.deserialize(
        response.getBody(),
        GetUserResponse.class
      );

      List<ZendeskUser> users = responseObject.users;

      if (users.size() > 0) {
        return users[0];
      }
    }

    return null;
  }
}