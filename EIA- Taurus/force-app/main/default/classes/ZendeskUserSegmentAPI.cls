public class ZendeskUserSegmentAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskUserSegmentAPI(ZendeskOAuthToken token, ZendeskUser user) {
    super(token, user);
  }

  public ZendeskUserSegmentAPI() {
  }

  public List<ZendeskUserSegment> getUserSegments() {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
    Integer nextPageNumber = 0;
    List<ZendeskUserSegment> user_segments = new List<ZendeskUserSegment>();
    GetUserSegmentsResponse responseObject = new GetUserSegmentsResponse();

    do {
      nextPageNumber = nextPageNumber + 1;
      String url =
        ZENDESK_BASEURL +
        '/api/v2/help_center/user_segments.json?page=' +
        String.valueOf(nextPageNumber);
      request.setEndpoint(url);
      HttpResponse response = http.send(request);

      logHelperInstance.addLog(
        'ZendeskUserSegmentAPI',
        'getUserSegments',
        'STATUS CODE: ' +
        response.getStatusCode() +
        '. RESPONSE: ' +
        response.getBody()
      );

      if (response.getStatusCode() == 200) {
        responseObject = (GetUserSegmentsResponse) JSON.deserialize(
          response.getBody(),
          GetUserSegmentsResponse.class
        );

        user_segments.addAll(responseObject.user_segments);
      } else {
        return null;
      }
    } while (responseObject.next_page != null);

    if (user_segments.size() > 0) {
      return user_segments;
    }

    return null;
  }
}