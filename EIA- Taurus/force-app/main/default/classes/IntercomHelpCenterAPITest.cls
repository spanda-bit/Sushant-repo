@isTest(IsParallel=true)
public class IntercomHelpCenterAPITest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void listAllCollectionsOk() {
    IntercomHelpCenterAPI intercomHelpCenterAPI = new IntercomHelpCenterAPI();

    intercomHelpCenterAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    GetIntercomCollectionsResponse response = new GetIntercomCollectionsResponse();
    response.data = new List<IntercomCollection>();
    response.pages = new IntercomPages();

    IntercomCollection collection1 = new IntercomCollection();
    collection1.id = '123';
    collection1.name = 'Collection 1';
    response.data.add(collection1);

    IntercomCollection collection2 = new IntercomCollection();
    collection2.id = '456';
    collection2.name = 'Collection 2';
    response.data.add(collection2);

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomHelpCenterAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    List<IntercomCollection> actualCollections;
    Test.startTest();
    actualCollections = intercomHelpCenterAPI.listAllCollections();
    new IntercomHelpCenterAPI('');  
    Test.stopTest();

    System.assertEquals(collection1.id, actualCollections[0].id);
    System.assertEquals(collection1.name, actualCollections[0].name);
    System.assertEquals(collection2.id, actualCollections[1].id);
    System.assertEquals(collection2.name, actualCollections[1].name);
  }

  /*@isTest
  static void listAllSectionsOk() {
    IntercomHelpCenterAPI intercomHelpCenterAPI = new IntercomHelpCenterAPI();

    intercomHelpCenterAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    GetIntercomSectionsResponse response = new GetIntercomSectionsResponse();
    response.data = new List<IntercomSection>();
    response.pages = new IntercomPages();

    IntercomSection section1 = new IntercomSection();
    section1.id = '123';
    section1.name = 'Section 1';
    response.data.add(section1);

    IntercomSection section2 = new IntercomSection();
    section2.id = '456';
    section2.name = 'Section 2';
    response.data.add(section2);

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomHelpCenterAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    List<IntercomSection> actualSections;
    Test.startTest();
    actualSections = intercomHelpCenterAPI.listAllSections();
    Test.stopTest();

    System.assertEquals(section1.id, actualSections[0].id);
    System.assertEquals(section1.name, actualSections[0].name);
    System.assertEquals(section2.id, actualSections[1].id);
    System.assertEquals(section2.name, actualSections[1].name);
  }*/

  @isTest
  static void createSectionOk() {
    IntercomHelpCenterAPI intercomHelpCenterAPI = new IntercomHelpCenterAPI();

    intercomHelpCenterAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    IntercomSection section = new IntercomSection();
    section.id = '123';
    section.name = 'testSection';
    section.parent_id = '456';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(section),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomHelpCenterAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    IntercomSection actualSection;
    Test.startTest();
    actualSection = intercomHelpCenterAPI.createSection(
      section.name,
      section.parent_id
    );
    Test.stopTest();

    System.assertEquals(section.name, actualSection.name);
    System.assertEquals(section.parent_id, actualSection.parent_id);
  }

  @isTest
  static void updateSectionOk() {
    IntercomHelpCenterAPI intercomHelpCenterAPI = new IntercomHelpCenterAPI();

    intercomHelpCenterAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    IntercomSection section = new IntercomSection();
    section.id = '123';
    section.name = 'testSectionUpdated';
    section.parent_id = '456';

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(section),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomHelpCenterAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    IntercomSection actualSection;
    Test.startTest();
    actualSection = intercomHelpCenterAPI.updateSection(
      '123',
      section.name,
      section.parent_id
    );
    Test.stopTest();

    System.assertEquals(section.name, actualSection.name);
    System.assertEquals(section.parent_id, actualSection.parent_id);
  }

  @isTest
  static void deleteSectionOk() {
    IntercomHelpCenterAPI intercomHelpCenterAPI = new IntercomHelpCenterAPI();

    intercomHelpCenterAPI.customMetadataDAO = (CustomMetadataDAO) Test.createStub(
      CustomMetadataDAO.class,
      new CustomMetadataDAOMock()
    );

    DeleteIntercomSectionResponse response = new DeleteIntercomSectionResponse();
    response.id = '123';
    response.deleted = true;

    HttpMockFactory mock = new HttpMockFactory(
      200,
      'OK',
      JSON.serialize(response),
      new Map<String, String>()
    );

    Test.setMock(HttpCalloutMock.class, mock);

    // LogHelperMock
    intercomHelpCenterAPI.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );
    
    DeleteIntercomSectionResponse actualResponse;
    Test.startTest();
    actualResponse = intercomHelpCenterAPI.deleteSection('123');
    Test.stopTest();

    System.assertEquals(response.id, actualResponse.id);
    System.assertEquals(response.deleted, actualResponse.deleted);
  }
}