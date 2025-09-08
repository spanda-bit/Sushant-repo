@isTest
public class ZendeskCategoryAPIMock implements StubProvider {
  public List<ZendeskCategory> getCategoriesResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskCategoryAPI) {
      if (stubbedMethodName == 'getCategories') {
        return getCategoriesResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}