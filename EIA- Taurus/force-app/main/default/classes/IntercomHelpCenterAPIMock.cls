@isTest
public class IntercomHelpCenterAPIMock implements StubProvider {
  public Integer listAllCollectionsCount = 0;
  public Integer listAllSectionsCallCount = 0;
  public Integer createSectionCallCount = 0;
  public Integer updateSectionCallCount = 0;
  public Integer setAccessTokenCallCount = 0;
  public List<IntercomCollection> listAllCollectionseResponse;
  public List<IntercomSection> listAllSectionsResponse;
  public IntercomSection createSectionResponse;
  public IntercomSection updateSectionResponse;
  public DeleteIntercomSectionResponse deleteSectionResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomHelpCenterAPI) {
      if (stubbedMethodName == 'setAccessToken') {
        setAccessTokenCallCount++;
        return null;
      }
      if (stubbedMethodName == 'listAllCollections') {
        listAllCollectionsCount++;
        return listAllCollectionseResponse;
      }
      if (stubbedMethodName == 'listAllSections') {
        listAllSectionsCallCount++;
        return listAllSectionsResponse;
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
        return deleteSectionResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}