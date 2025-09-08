@isTest
public class IntercomSectionServiceMock implements StubProvider {
  public List<IntercomSection> getSectionsResponse;
  public IntercomSection createSectionResponse;
  public IntercomSection updateSectionResponse;
  public DeleteIntercomSectionResponse deleteSectionResponse;
  public Boolean sectionExistsInIntercomResponse;
  public String getIntercomSectionIdResponse;
  public Integer authenticateCallCount = 0;
  public Integer createSectionCallCount = 0;
  public Integer updateSectionCallCount = 0;
  public Integer deleteSectionCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomSectionService) {
      if (stubbedMethodName == 'authenticate') {
        authenticateCallCount++;
        return null;
      }
      if (stubbedMethodName == 'getSections') {
        return getSectionsResponse;
      }
      if (stubbedMethodName == 'createSection') {
        createSectionCallCount++;
        return createSectionResponse;
      }
      if (stubbedMethodName == 'updateSection') {
        updateSectionCallCount++;
        return updateSectionResponse;
      }
      if (stubbedMethodName == 'deleteSection') {
        deleteSectionCallCount++;
        return deleteSectionResponse;
      }
      if (stubbedMethodName == 'getIntercomSectionId') {
        return getIntercomSectionIdResponse;
      }
      if (stubbedMethodName == 'sectionExistsInIntercom') {
        return sectionExistsInIntercomResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}