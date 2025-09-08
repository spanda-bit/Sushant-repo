public with sharing virtual class S3API {
  private final String BASE_URL = 'callout:S3_API';

  public S3API() {
  }

  public HttpResponse httpPutUploadBlob(
    String dt,
    String contentType,
    String fileName,
    Blob fileBlob
  ) {
    Http http = new Http();
    HttpRequest request = new HttpRequest();
    request.setMethod('PUT');
    request.setEndpoint(BASE_URL + '/' + fileName);
    request.setHeader('Content-Encoding', 'UTF-8');
    request.setHeader('Content-type', contentType);
    request.setHeader('Connection', 'keep-alive');
    request.setHeader('Date', dt);
    request.setHeader('ACL', 'public-read');
    request.setBodyAsBlob(fileBlob);

    return http.send(request);
  }
}