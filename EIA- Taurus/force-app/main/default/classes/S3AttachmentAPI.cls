public with sharing class S3AttachmentAPI extends S3API {
  static final Map<String, String> contentTypesTable = new Map<String, String>();
  static final Set<String> validExtensions = new Set<String>{ 'gif', 'jpeg', 'jpg', 'png', 'svg' };

  @testVisible
  protected NamedCredentialsDAO namedCredentialsDAO = new NamedCredentialsDAO();

  public S3AttachmentAPI() {
    contentTypesTable.put('gif', 'image/gif');
    contentTypesTable.put('jpeg', 'image/jpeg');
    contentTypesTable.put('jpg', 'image/jpeg');
    contentTypesTable.put('png', 'image/png');
    contentTypesTable.put('svg', 'image/svg+xml');
  }

  public string uploadFileAndReturnContentUrl(
    String fileName,
    Blob fileContent
  ) {
    String dt = Datetime.now().formatGMT('EEE, dd MMM yyyy HH:mm:ss z');
    String contentType = getContentTypeFromFileExtension(
      S3AttachmentAPI.getFileExtension(fileName)
    );

    String uniqueFilename = S3AttachmentAPI.generateUniqueFilename(fileName);
    HTTPResponse response = httpPutUploadBlob(
      dt,
      contentType,
      uniqueFilename,
      fileContent
    );

    if (response.getStatusCode() != 200) {
      throw new GPSystemException(GPSystemException.S3_UPLOAD_FILE_FAIL);
    }

    return namedCredentialsDAO.getS3APIEndpoint() + uniqueFilename;
  }

  public string getContentTypeFromFileExtension(String fileExtension) {
    String contentType = contentTypesTable.get(fileExtension);
    if (contentType == null) {
      contentType = 'image/jpeg';
    }

    return contentType;
  }

   public static string getFileExtension(String fileName) {
    if(String.isNotBlank(fileName)){
        
        List<String> fileNameSplitted = fileName.split('\\.');
        String proposedExtension = fileNameSplitted[fileNameSplitted.size() - 1];
        
        if (validExtensions.contains(proposedExtension)) {
            return proposedExtension;
        }
    }         
    return 'png';
  }

  public static String generateUUID() {
    Blob b = Crypto.GenerateAESKey(128);
    String h = EncodingUtil.ConvertTohex(b);
    return h.SubString(0, 8) +
      '-' +
      h.SubString(8, 12) +
      '-' +
      h.SubString(12, 16) +
      '-' +
      h.SubString(16, 20) +
      '-' +
      h.substring(20);
  }

  public static string generateUniqueFilename(String fileName) {
    return S3AttachmentAPI.generateUUID() + '.' + getFileExtension(fileName);
  }
}