public class ZendeskSectionAPI extends ZendeskAPI {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskSectionAPI(ZendeskOAuthToken token, ZendeskUser user) {
    super(token, user);
  }

  public ZendeskSectionAPI() {
  }

  public List<ZendeskSection> getSections(String locale) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
    Integer nextPageNumber = 0;
    List<ZendeskSection> sections = new List<ZendeskSection>();
    GetSectionsResponse responseObject = new GetSectionsResponse();

    do {
      nextPageNumber = nextPageNumber + 1;

      String url =
        ZENDESK_BASEURL +
        '/api/v2/help_center/' +
        locale +
        '/sections.json?page=' +
        String.valueOf(nextPageNumber);

      request.setEndpoint(url);
      HttpResponse response = http.send(request);

      logHelperInstance.addLog(
        'ZendeskSectionAPI',
        'getSections',
        'STATUS CODE: ' +
        response.getStatusCode() +
        '. RESPONSE: ' +
        response.getBody()
      );      
      if (response.getStatusCode() == 200) {
        responseObject = (GetSectionsResponse) JSON.deserialize(
          response.getBody(),
          GetSectionsResponse.class
        );

        sections.addAll(responseObject.sections);
      } else {
        return null;
      }
    } while (responseObject.next_page != null);

    if (sections.size() > 0) {
      return sections;
    }

    return null;
  }

  public ZendeskSection createSection(String locale, ZendeskSection section) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      this.ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/' +
      locale +
      '/categories/' +
      section.category_id +
      '/sections';
    request.setEndpoint(url);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Bearer ' + this.token.full_token);

    if (user != null) {
      request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
    }

    CreateSectionRequest requestObject = new CreateSectionRequest();
    requestObject.section = section;

    request.setBody(JSON.serialize(requestObject, true));
    HttpResponse response = http.send(request);
    logHelperInstance.addLog(
      'ZendeskSectionAPI',
      'createSection',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 201) {
      CreateSectionResponse responseObject = (CreateSectionResponse) JSON.deserialize(
        response.getBody(),
        CreateSectionResponse.class
      );

      section = responseObject.section;

      return section;
    }

    return null;
  }

  public Boolean deleteSection(String locale, String sectionId) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      this.ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/' +
      locale +
      '/sections/' +
      sectionId;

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
      'ZendeskSectionAPI',
      'deleteSection',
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

  public ZendeskSection updateSection(String locale, ZendeskSection section) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      this.ZENDESK_BASEURL +
      '/api/v2/help_center/' +
      locale +
      '/sections/' +
      section.id;

    request.setEndpoint(url);
    request.setMethod('PUT');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
    UpdateSectionRequest requestObject = new UpdateSectionRequest();
    requestObject.section = section;

    request.setBody(JSON.serialize(requestObject, true));
    HttpResponse response = http.send(request);
    logHelperInstance.addLog(
      'ZendeskSectionAPI',
      'updateSection',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      UpdateSectionResponse responseObject = (UpdateSectionResponse) JSON.deserialize(
        response.getBody(),
        UpdateSectionResponse.class
      );

      section = responseObject.section;

      return section;
    }

    return null;
  }
}