@isTest(IsParallel=true)
public class IntercomStateSectionUpsertTest {
  private static LogHelperMock logHelperMock = new LogHelperMock();
  @isTest
  static void IntercomStateSectionUpsertTest() {
    IntercomStateSectionUpsert intercomStateSectionUpsert = new IntercomStateSectionUpsert();

    IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
    IntercomSectionMapping__c sectionMapping = new IntercomSectionMapping__c();
    sectionMapping.CategoryName__c = 'Customers_Help_Center';
    sectionMapping.IntercomSectionId__c = 'SECTION_ID';
    sectionMappingDAOMock.sectionToReturn = sectionMapping;

    intercomStateSectionUpsert.intercomSectionMapping = sectionMapping;
    intercomStateSectionUpsert.intercomSectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
      IntercomSectionMappingDAO.class,
      sectionMappingDAOMock
    );

    // LogHelperMock
    intercomStateSectionUpsert.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateSectionUpsert.operate();
    Test.stopTest();

    System.assertEquals(1, sectionMappingDAOMock.upsertSectionMappingCalls);
  }

  @isTest
  static void IntercomStateSectionUpsertConstructorTest() {
    IntercomSectionMapping__c sectionMapping = new IntercomSectionMapping__c();
    sectionMapping.CategoryName__c = 'Customers_Help_Center';
    sectionMapping.IntercomSectionId__c = 'SECTION_ID';

    IntercomSectionMappingDAOMock sectionMappingDAOMock = new IntercomSectionMappingDAOMock();
    IntercomSectionMappingDAO sectionMappingDAO = (IntercomSectionMappingDAO) Test.createStub(
      IntercomSectionMappingDAO.class,
      sectionMappingDAOMock
    );

    IntercomStateSectionUpsert intercomStateSectionUpsert = new IntercomStateSectionUpsert(sectionMappingDAO, sectionMapping);
    
    // LogHelperMock
    intercomStateSectionUpsert.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      logHelperMock
    );

    Test.startTest();
    intercomStateSectionUpsert.operate();
    Test.stopTest();

    System.assertEquals(sectionMappingDAO, intercomStateSectionUpsert.intercomSectionMappingDAO);
    System.assertEquals(sectionMapping, intercomStateSectionUpsert.intercomSectionMapping);
    System.assertEquals(1, sectionMappingDAOMock.upsertSectionMappingCalls);
  }
}