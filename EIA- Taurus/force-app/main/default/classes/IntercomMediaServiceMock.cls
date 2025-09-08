@isTest
public class IntercomMediaServiceMock implements StubProvider {
  public IntercomArticle replaceLinkedArticlesResponse;
  public IntercomArticle replaceArticleImagesWithS3OnesResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomMediaService) {
      if (stubbedMethodName == 'replaceLinkedArticles') {
        return replaceLinkedArticlesResponse;
      }
      if (stubbedMethodName == 'replaceArticleImagesWithS3Ones') {
        return replaceArticleImagesWithS3OnesResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}