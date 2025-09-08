@isTest
public class MediaServiceMock implements StubProvider {
  public Integer deleteEmbededImagesCount = 0;
  public Integer createAttachmentsCount = 0;
  public Integer deleteAttachmentsCount = 0;
  public List<ContentDocumentLink> getArticleFilesResponse;
  public ContentVersion getContentVersionResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof MediaService) {
      if (stubbedMethodName == 'syncEmbeddedImages') {
        return 'replacedBody';
      }
      if (stubbedMethodName == 'replaceLinkedArticles') {
        return 'replacedBody';
      }
      if (stubbedMethodName == 'deleteAttachments') {
        deleteAttachmentsCount++;
        return null;
      }
      if (stubbedMethodName == 'createAttachments') {
        createAttachmentsCount++;
        return null;
      }
      if (stubbedMethodName == 'deleteEmbeddedImages') {
        deleteEmbededImagesCount++;
        return null;
      }
      if (stubbedMethodName == 'getArticleFiles') {
        return getArticleFilesResponse;
      }
      if (stubbedMethodName == 'getContentVersion') {
        return getContentVersionResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}