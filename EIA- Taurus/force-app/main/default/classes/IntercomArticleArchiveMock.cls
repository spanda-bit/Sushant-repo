@isTest
public class IntercomArticleArchiveMock implements StubProvider {
  public IntercomArticleArchive.ArchiveResponse archiveArticleResponse;
  public Integer archiveArticleCallCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof IntercomArticleArchive) {
      if (stubbedMethodName == 'archiveArticle') {
        archiveArticleCallCount++;
        return archiveArticleResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}