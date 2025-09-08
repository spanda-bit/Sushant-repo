public class ZendeskCategoryAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskCategoryAPI(ZendeskOAuthToken token, ZendeskUser user) {
    super(token, user);
  }

  public ZendeskCategoryAPI() {
  }

  public List<ZendeskCategory> getCategories(String locale) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);  
    Integer nextPageNumber = 0;
    List<ZendeskCategory> categories = new List<ZendeskCategory>();
    GetCategoriesResponse responseObject = new GetCategoriesResponse();

    do {
      nextPageNumber = nextPageNumber + 1;

      String url =
        ZENDESK_BASEURL +
        '/api/v2/help_center/' +
        locale +
        '/categories.json?page=' +
        String.valueOf(nextPageNumber);

      request.setEndpoint(url);
      HttpResponse response = http.send(request);
      logHelperInstance.addLog(
        'ZendeskCategoryAPI',
        'getCategories',
        'STATUS CODE: ' +
        response.getStatusCode() +
        '. RESPONSE: ' +
        response.getBody()
      );

      if (response.getStatusCode() == 200) {
        responseObject = (GetCategoriesResponse) JSON.deserialize(
          response.getBody(),
          GetCategoriesResponse.class
        );

        categories.addAll(responseObject.categories);
      } else {
        return null;
      }
    } while (responseObject.next_page != null);

    if (categories.size() > 0) {
      return categories;
    }

    return null;
  }
}