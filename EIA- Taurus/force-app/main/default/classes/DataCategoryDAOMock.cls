@isTest
public class DataCategoryDAOMock implements StubProvider {
  public List<Knowledge__DataCategorySelection> dataCategoriesToReturn = new List<Knowledge__DataCategorySelection>();
  public CategoryService.Categorization getCategorizationResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof DataCategoryDAO) {
      if (stubbedMethodName == 'findDataCategoriesByArticleId') {
        return dataCategoriesToReturn;
      }
      if (stubbedMethodName == 'getCategorization') {
        return getCategorizationResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}