public class ZendeskAttachmentAPI extends ZendeskAPI {
  private static final String MULTIPART_BOUNDARY = 'unique-boundary';

  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ZendeskAttachmentAPI(ZendeskOAuthToken token, ZendeskUser user) {
    super(token, user);
  }

  public ZendeskAttachmentAPI() {
  }

  public List<ZendeskAttachment> getArticleAttachments(
    String articleId,
    String locale
  ) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      ZENDESK_BASEURL +
      '/api/v2/help_center/' +
      locale +
      '/articles/' +
      articleId +
      '/attachments';

    request.setEndpoint(url);
    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');
    
    request.setHeader('Accept', '*/*');
    request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskAttachmentAPI',
      'getArticleAttachments',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 200) {
      GetArticleInlineAttachmentsResponse responseObject = (GetArticleInlineAttachmentsResponse) JSON.deserialize(
        response.getBody(),
        GetArticleInlineAttachmentsResponse.class
      );

      List<ZendeskAttachment> attachments = responseObject.article_attachments;

      return attachments;
    }

    return null;
  }

  public List<ZendeskAttachment> getArticleInlineAttachments(
    String articleId,
    String locale
  ) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      ZENDESK_BASEURL +
      '/api/v2/help_center/' +
      locale +
      '/articles/' +
      articleId +
      '/attachments/inline';

    request.setEndpoint(url);
    request.setMethod('GET');
    request.setHeader('Content-Type', 'application/json');

    request.setHeader('Accept', '*/*');
	request.setHeader('Authorization', 'Basic ' + this.ZENDESK_ACCESS_TOKEN);
    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskAttachmentAPI',
      'getArticleInlineAttachments',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );
    if (response.getStatusCode() == 200) {
      GetArticleInlineAttachmentsResponse responseObject = (GetArticleInlineAttachmentsResponse) JSON.deserialize(
        response.getBody(),
        GetArticleInlineAttachmentsResponse.class
      );

      List<ZendeskAttachment> attachments = responseObject.article_attachments;

      return attachments;
    }

    return null;
  }

  public Boolean deleteArticleAttachment(Long articleAttachmentId) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/articles/attachments/' +
      articleAttachmentId;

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
      'ZendeskAttachmentAPI',
      'deleteArticleAttachment',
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

  public ZendeskAttachment createArticleAttachment(
    String locale,
    String articleId,
    String fileName,
    Blob fileContent,
    Boolean inline
  ) {
    Http http = new Http();

    HttpRequest request = new HttpRequest();

    String url =
      ZENDESK_BASEURL_NO_AUTH +
      '/api/v2/help_center/' +
      locale +
      '/articles/' +
      articleId +
      '/attachments';

    request.setEndpoint(url);
    request.setMethod('POST');
    request.setHeader(
      'Content-Type',
      'multipart/form-data; boundary=' + MULTIPART_BOUNDARY
    );
    request.setHeader('Accept', '*/*');
    request.setHeader('Connection', 'keep-alive');
    request.setTimeout(120000);
    request.setHeader('Authorization', 'Bearer ' + this.token.full_token);

    if (user != null) {
      request.setHeader('X-On-Behalf-Of', String.valueOf(user.id));
    }

    String firstPart = '';

    if (inline) {
      firstPart += '--' + MULTIPART_BOUNDARY + '\r\n';
      firstPart += 'Content-Disposition: form-data; name="inline"\r\n';
      firstPart += '\r\n';
      firstPart += 'true\r\n';
    }

    firstPart += '--' + MULTIPART_BOUNDARY + '\r\n';
    firstPart +=
      'Content-Disposition: form-data; name="file"; filename="' +
      fileName +
      '"\r\n';
    firstPart += 'Content-Type: application/octet-stream\r\n';
    firstPart += '\r\n';

    Blob firstPartBlob = Blob.valueOf(firstPart);

    String lastPart = '--' + MULTIPART_BOUNDARY + '--\r\n';
    Blob lastPartBlob = Blob.valueOf(lastPart);

    String bodyBase64 =
      EncodingUtil.convertToHex(firstPartBlob) +
      EncodingUtil.convertToHex(fileContent) +
      EncodingUtil.convertToHex(lastPartBlob);
    Blob bodyBlob = EncodingUtil.convertFromHex(bodyBase64);

    request.setBodyAsBlob(bodyBlob);

    String contentLength = string.valueOf(bodyBlob.size());
    request.setHeader('Content-Length', contentLength);

    HttpResponse response = http.send(request);

    logHelperInstance.addLog(
      'ZendeskAttachmentAPI',
      'createArticleAttachment',
      'STATUS CODE: ' +
      response.getStatusCode() +
      '. RESPONSE: ' +
      response.getBody()
    );

    if (response.getStatusCode() == 201) {
      CreateArticleAttachmentResponse responseObject = (CreateArticleAttachmentResponse) JSON.deserialize(
        response.getBody(),
        CreateArticleAttachmentResponse.class
      );

      ZendeskAttachment attachment = responseObject.article_attachment;

      return attachment;
    }

    return null;
  }
}