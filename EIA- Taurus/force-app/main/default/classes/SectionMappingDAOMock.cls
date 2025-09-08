@isTest
public class SectionMappingDAOMock implements StubProvider {
  public SectionMapping__c sectionToReturn;
  public List<SectionMapping__c> getAllSectionMappingsReturn;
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
    if (stubbedObject instanceof SectionMappingDAO) {
      if (stubbedMethodName == 'findSectionMappingByName') {
        return sectionToReturn;
      }
      if (stubbedMethodName == 'upsertSectionMapping') {
        upsertSectionMappingCalls++;
        return null;
      }
      if (stubbedMethodName == 'deleteSectionMapping') {
        deleteSectionMappingCalls++;
        return null;
      }
      if (stubbedMethodName == 'getAllSectionMappings') {
        return getAllSectionMappingsReturn;
      }
      return null;
    } else {
      return null;
    }
  }
}