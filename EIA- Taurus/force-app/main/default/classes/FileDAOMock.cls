public class FileDAOMock implements StubProvider {
  public List<ContentDocumentLink> dataToReturn = new List<ContentDocumentLink>();
  public ContentVersion versionToReturn;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof FileDAO) {
      if (stubbedMethodName == 'getArticleFiles') {
        return dataToReturn;
      }

      if (stubbedMethodName == 'getContentVersion') {
        return versionToReturn;
      }

      return null;
    } else {
      return null;
    }
  }
}