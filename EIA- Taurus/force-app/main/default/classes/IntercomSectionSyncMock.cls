@isTest
public class IntercomSectionSyncMock implements StubProvider {
  public IntercomSectionSync.UpdateSectionsResponse updateSectionsResponse;
  public Integer updateSectionsCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomSectionSync) {
      if (stubbedMethodName == 'updateSections') {
        updateSectionsCallCount++;
        return updateSectionsResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}