public class QueueFactoryMock implements StubProvider {
  public Integer queueArticleSyncCalls = 0;
  public Integer queueDeleteEmbeddedImageCalls = 0;
  public Integer queueDeleteAttachmentsCalls = 0;
  public Integer queueCreateAttachmentsCalls = 0;
  public Integer queueLogHelperCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof QueueFactory) {
      if (stubbedMethodName == 'queueArticleSync') {
        queueArticleSyncCalls++;
        return null;
      }

      if (stubbedMethodName == 'queueDeleteEmbeddedImage') {
        queueDeleteEmbeddedImageCalls++;
        return null;
      }

      if (stubbedMethodName == 'queueDeleteAttachments') {
        queueDeleteAttachmentsCalls++;
        return null;
      }

      if (stubbedMethodName == 'queueCreateAttachments') {
        queueCreateAttachmentsCalls++;
        return null;
      }

      if (stubbedMethodName == 'queueLogHelper') {
        queueLogHelperCalls++;
        return null;
      }

      return null;
    } else {
      return null;
    }
  }
}