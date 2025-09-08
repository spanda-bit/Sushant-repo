@isTest(IsParallel=true)
public class LogAPITest {
  @isTest
  static void createArticleOk() {
    CustomMetadataDAO mockMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    LogAPI logAPI = new LogAPI();
    logAPI.metadataDAO = mockMetadataDAO;

    HttpMockFactory mock = new HttpMockFactory(
      202,
      'OK',
      '',
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    Test.startTest();
    logAPI.log('Test', 'Test', 'Test');
    Test.stopTest();
  }
}