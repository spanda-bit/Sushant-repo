@isTest
public class ArticleVersionDAOMock implements StubProvider {
  public Knowledge__kav articleVersionToReturn = new Knowledge__kav();
  public Boolean existsDraftVersionOfArticleResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ArticleVersionDAO) {
      if (stubbedMethodName == 'findArticleVersionById') {
        return articleVersionToReturn;
      }
      if (stubbedMethodName == 'findArticleVersionByUrl') {
        return articleVersionToReturn;
      }
      if (stubbedMethodName == 'existsDraftVersionOfArticle') {
        return existsDraftVersionOfArticleResponse;
      }
      if (stubbedMethodName == 'getArticleRecordTypeName') {
        return Enums.ArticleRecordTypes.FAQ.name();
      }
      return null;
    } else {
      return null;
    }
  }
}