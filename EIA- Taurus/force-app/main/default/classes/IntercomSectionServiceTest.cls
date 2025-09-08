@isTest(IsParallel=true)
public class IntercomSectionServiceTest {
    private static LogHelperMock logHelperMock = new LogHelperMock();
    @isTest
    static void authenticateOk() {
        IntercomSectionService sectionService = new IntercomSectionService();
        IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();
        
        sectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
            IntercomHelpCenterAPI.class,
            helpCenterAPIMock
        );
        
        // LogHelperMock
        sectionService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        sectionService.authenticate();
        System.Test.stopTest();
        
        System.assertEquals(1, helpCenterAPIMock.setAccessTokenCallCount);
    }
    
   /* @isTest
    static void getSectionsOk() {
        IntercomSectionService sectionService = new IntercomSectionService();
        IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();
        
        sectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
            IntercomHelpCenterAPI.class,
            helpCenterAPIMock
        );
        
        List<IntercomSection> expectedSections = new List<IntercomSection>();
        
        IntercomSection section1 = new IntercomSection();
        section1.id = '123';
        section1.name = 'Section 1';
        expectedSections.add(section1);
        
        IntercomSection section2 = new IntercomSection();
        section2.id = '456';
        section2.name = 'Section 2';
        expectedSections.add(section2);
        
        helpCenterAPIMock.listAllSectionsResponse = expectedSections;
        
        // LogHelperMock
        sectionService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        List<IntercomSection> actualSections = sectionService.getSections();
        System.Test.stopTest();
        
        System.assertEquals(section1.id, actualSections[0].id);
        System.assertEquals(section1.name, actualSections[0].name);
        System.assertEquals(section2.id, actualSections[1].id);
        System.assertEquals(section2.name, actualSections[1].name);
    }*/
    
    @isTest
    static void createSectionOk() {
        IntercomSectionService sectionService = new IntercomSectionService();
        IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();
        
        sectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
            IntercomHelpCenterAPI.class,
            helpCenterAPIMock
        );
        
        IntercomSection expectedSection = new IntercomSection();
        expectedSection.id = '123';
        expectedSection.name = 'Section 1';
        expectedSection.parent_id = 'ParentId';
        
        helpCenterAPIMock.createSectionResponse = expectedSection;
        
        // LogHelperMock
        sectionService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        IntercomSection actualSection = sectionService.createSection(
            expectedSection.name,
            expectedSection.parent_id
        );
        System.Test.stopTest();
        
        System.assertEquals(expectedSection.id, actualSection.id);
        System.assertEquals(expectedSection.name, actualSection.name);
        System.assertEquals(expectedSection.parent_id, actualSection.parent_id);
    }
    
    @isTest
    static void updateSectionOk() {
        IntercomSectionService sectionService = new IntercomSectionService();
        IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();
        
        sectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
            IntercomHelpCenterAPI.class,
            helpCenterAPIMock
        );
        
        IntercomSection expectedSection = new IntercomSection();
        expectedSection.id = '123';
        expectedSection.name = 'Section 1 Edited';
        expectedSection.parent_id = 'ParentId';
        
        helpCenterAPIMock.updateSectionResponse = expectedSection;
        
        // LogHelperMock
        sectionService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        IntercomSection actualSection = sectionService.updateSection(
            expectedSection.id,
            expectedSection.name,
            expectedSection.parent_id
        );
        System.Test.stopTest();
        
        System.assertEquals(expectedSection.id, actualSection.id);
        System.assertEquals(expectedSection.name, actualSection.name);
        System.assertEquals(expectedSection.parent_id, actualSection.parent_id);
    }
    
    @isTest
    static void deleteSectionOk() {
        IntercomSectionService sectionService = new IntercomSectionService();
        IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();
        
        sectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
            IntercomHelpCenterAPI.class,
            helpCenterAPIMock
        );
        
        DeleteIntercomSectionResponse expectedResponse = new DeleteIntercomSectionResponse();
        expectedResponse.id = '123';
        expectedResponse.deleted = true;
        
        helpCenterAPIMock.deleteSectionResponse = expectedResponse;
        
        // LogHelperMock
        sectionService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        DeleteIntercomSectionResponse actualResponse = sectionService.deleteSection(
            expectedResponse.id
        );
        System.Test.stopTest();
        
        System.assertEquals(expectedResponse.id, String.valueOf(actualResponse.id));
        System.assertEquals(expectedResponse.deleted, actualResponse.deleted);
    }
    
     @isTest
    static void sectionExistsInIntercomTest() {
        String testCategoryLabel = 'Test Category Label';
        String testSectionName = 'Test Section Name';
        String testSectionLabel = 'Test Section Label';
        String collectionId = '123';
        IntercomSectionService sectionService = new IntercomSectionService();
        IntercomHelpCenterAPIMock helpCenterAPIMock = new IntercomHelpCenterAPIMock();
        
        sectionService.helpCenterAPI = (IntercomHelpCenterAPI) Test.createStub(
            IntercomHelpCenterAPI.class,
            helpCenterAPIMock
        );
        
        List<IntercomCollection> collections = new List<IntercomCollection>();
        IntercomCollection collection1 = new IntercomCollection();
        collection1.id = collectionId;
        collection1.name = testSectionLabel+1;
        collections.add(collection1);
        
        IntercomSection expectedSection = new IntercomSection();
        expectedSection.id = '123';
        expectedSection.name = 'Section 1';
        expectedSection.parent_id = 'ParentId';
        
        helpCenterAPIMock.createSectionResponse = expectedSection;
        
        // LogHelperMock
        sectionService.logHelperInstance = (LogHelper) Test.createStub(
            LogHelper.class,
            logHelperMock
        );
        
        System.Test.startTest();
        Boolean issectionExistsInIntercom = sectionService.sectionExistsInIntercom(collections,collectionId);
        System.Test.stopTest();
        
        System.assertEquals(true, issectionExistsInIntercom);
    }
}