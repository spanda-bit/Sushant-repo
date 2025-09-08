@isTest
public class IntercomSectionMappingDAOMock implements StubProvider {
  public IntercomSectionMapping__c sectionToReturn;
  public List<IntercomSectionMapping__c> getAllSectionMappingsResponse;
  public Integer upsertSectionMappingCalls = 0;
  public Integer deleteSectionMappingCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomSectionMappingDAO) {
      if (stubbedMethodName == 'findSectionMappingByName') {
        return sectionToReturn;
      }
      if (stubbedMethodName == 'upsertSectionMapping') {
        upsertSectionMappingCalls++;
        return null;
      }
      if (stubbedMethodName == 'getAllSectionMappings') {
        return getAllSectionMappingsResponse;
      }
      if (stubbedMethodName == 'deleteSectionMapping') {
        deleteSectionMappingCalls++;
        return null;
      }
      return null;
    } else {
      return null;
    }
  }
}