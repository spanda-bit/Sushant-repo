public class LogAPI {
  protected String NR_BASE_URL;
  protected String NR_TOKEN;
  protected final String LOG_TYPE = 'SF-ZD integration';

  @testVisible
  protected CustomMetadataDAO metadataDAO = new CustomMetadataDAO();

  public LogAPI() {
    this.NR_BASE_URL = metadataDAO.getNrBaseUrl();
    this.NR_TOKEN = metadataDAO.getNrToken();
  }

  public void bulkLog(List<Log> logs) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url = this.NR_BASE_URL + '/log/v1';

    request.setEndpoint(url);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('X-Insert-Key', this.NR_TOKEN);

    CreateBulkLogRequest logRequest = new CreateBulkLogRequest();
    logRequest.logs = logs;

    request.setBody(
      JSON.serialize(new List<CreateBulkLogRequest>{ logRequest })
    );

    HttpResponse response = http.send(request);

    if (response.getStatusCode() != 202) {
      System.debug(response.getBody());
      System.debug(response.getStatusCode());
    }
  }

  public void log(String className, String methodName, String message) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url = this.NR_BASE_URL + '/log/v1';

    request.setEndpoint(url);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', '*/*');
    request.setHeader('X-Insert-Key', this.NR_TOKEN);

    CreateLogAttrs attrs = new CreateLogAttrs();
    attrs.className = className;
    attrs.methodName = methodName;
    attrs.message = message;

    CreateLogRequest logRequest = new CreateLogRequest();
    logRequest.attributes = attrs;
    logRequest.logType = this.LOG_TYPE;

    request.setBody(JSON.serialize(logRequest));

    HttpResponse response = http.send(request);

    if (response.getStatusCode() != 202) {
      System.debug(response.getBody());
      System.debug(response.getStatusCode());
    }
  }
}