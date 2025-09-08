@isTest
public class SalesForceServiceMock implements StubProvider {
  public Knowledge__kav getArticleVersionResponse;
  public List<SalesForceService.Categorization> getCategorizationsResponse;
  public List<SalesForceService.Categorization> getArticleCategoriesResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof SalesForceService) {
      if (stubbedMethodName == 'getArticleVersion') {
        return getArticleVersionResponse;
      }
      if (stubbedMethodName == 'getCategorizations') {
        return getCategorizationsResponse;
      }
      if (stubbedMethodName == 'getArticleCategories') {
        return getArticleCategoriesResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}