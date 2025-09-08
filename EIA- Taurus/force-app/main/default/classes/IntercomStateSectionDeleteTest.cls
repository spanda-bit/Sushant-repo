@isTest(IsParallel=true)
public class IntercomStateSectionDeleteTest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void IntercomStateSectionDeleteTest() {
    IntercomStateSectionDelete intercomStateSectionDelete = new IntercomStateSectionDelete();

    IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
    IntercomSectionMapping__c sectionMapping = new IntercomSectionMapping__c();
    sectionMapping.CategoryName__c = 'Customers_Help_Center';
    sectionMapping.IntercomSectionId__c = 'SECTION_ID';

    intercomStateSectionDelete.intercomSectionMapping = sectionMapping;
    intercomStateSectionDelete.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
      IntercomSectionMappingDAO.class,
      sectionMappingDAOMock
    );

    // LogHelperMock
    intercomStateSectionDelete.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateSectionDelete.operate();
    Test.stopTest();

    System.assertEquals(1, sectionMappingDAOMock.deleteSectionMappingCalls);
  }

  @isTest
  static void IntercomStateSectionDeleteConstructorTest() {
    IntercomSectionMapping__c sectionMapping = new IntercomSectionMapping__c();
    sectionMapping.CategoryName__c = 'Customers_Help_Center';
    sectionMapping.IntercomSectionId__c = 'SECTION_ID';

    IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
    IntercomSectionMappingDAO sectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
      IntercomSectionMappingDAO.class,
      sectionMappingDAOMock
    );

    IntercomStateSectionDelete intercomStateSectionDelete = new IntercomStateSectionDelete(sectionMappingDAO, sectionMapping);
    
    // LogHelperMock
    intercomStateSectionDelete.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateSectionDelete.operate();
    Test.stopTest();

    System.assertEquals(sectionMappingDAO, intercomStateSectionDelete.intercomSectionMappingDAO);
    System.assertEquals(sectionMapping, intercomStateSectionDelete.intercomSectionMapping);
    System.assertEquals(1, sectionMappingDAOMock.deleteSectionMappingCalls);
  }
}