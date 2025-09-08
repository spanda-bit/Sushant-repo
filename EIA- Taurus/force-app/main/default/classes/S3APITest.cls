@isTest(IsParallel=true)
public class S3APITest {
  @isTest
  static void httpPutUploadBlob() {
    S3API s3Api = new S3API();

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      '',
      new Map<String, String>()
    );
    Test.setMock(HttpCalloutMock.class, mock);

    Test.startTest();
    HttpResponse response = s3Api.httpPutUploadBlob(
      'date',
      'contentType',
      'fileName',
      Blob.valueof('test')
    );
    Test.stopTest();

    System.assertEquals(response.getStatusCode(), 200);
  }
}