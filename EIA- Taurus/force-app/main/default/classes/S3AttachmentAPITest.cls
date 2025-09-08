@isTest(IsParallel=true)
public class S3AttachmentAPITest {
  @isTest
  static void uploadFileAndReturnContentUrlOk() {
    S3AttachmentAPI s3AttApi = new S3AttachmentAPI();

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );
    Test.setMock(HttpCalloutMock.class, mock);

    Test.startTest();
    String contentUrl = s3AttApi.uploadFileAndReturnContentUrl(
      'fileName.jpeg',
      Blob.valueof('test')
    );
    Test.stopTest();

    System.assertEquals(S3AttachmentAPI.getFileExtension(contentUrl), 'jpeg');
  }

  @isTest
  static void getFileExtensionOk() {
    Test.startTest();
    String extension = S3AttachmentAPI.getFileExtension('fileName.png');
    Test.stopTest();

    System.assertEquals(extension, 'png');
  }

  @isTest
  static void getContentTypeFromFileExtensionOk() {
    S3AttachmentAPI s3AttApi = new S3AttachmentAPI();

    Test.startTest();
    String contentType = s3AttApi.getContentTypeFromFileExtension('png');
    Test.stopTest();

    System.assertEquals(contentType, 'image/png');
  }

  @isTest
  static void getContentTypeFromFileExtensionNotOk() {
    S3AttachmentAPI s3AttApi = new S3AttachmentAPI();

    Test.startTest();
    String contentType = s3AttApi.getContentTypeFromFileExtension(
      'fileName'
    );
    Test.stopTest();

    System.assertEquals(contentType, 'image/jpeg');
  }

  @isTest
  static void generateUUIDOk() {
    Test.startTest();
    String uuid = S3AttachmentAPI.generateUUID();
    Test.stopTest();

    System.assertEquals(uuid.length(), 36);
  }

  @isTest
  static void generateUniqueFilenameOk() {
    Test.startTest();
    String uniqueFilename = S3AttachmentAPI.generateUniqueFilename(
      'fileName.png'
    );
    Test.stopTest();

    System.assertEquals(uniqueFilename.length(), 40);
    System.assertEquals(S3AttachmentAPI.getFileExtension(uniqueFilename), 'png');
  }
}