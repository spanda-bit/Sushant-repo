@isTest
public class ZendeskAttachmentAPIMock implements StubProvider {
  public ZendeskAttachment createUnassociatedAttachment;
  public List<ZendeskAttachment> getArticleInlineAttachmentsResponse;
  public Boolean deleteArticleAttachmentResponse;
  public ZendeskAttachment createArticleAttachmentResponse;
  public Integer createArticleAttachmentCalls = 0;
  public Integer getArticleAttachmentsCalls = 0;
  public Integer deleteArticleAttachmentCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskAttachmentAPI) {
      if (stubbedMethodName == 'createUnassociatedAttachment') {
        return createUnassociatedAttachment;
      }
      if (stubbedMethodName == 'getArticleInlineAttachments') {
        return getArticleInlineAttachmentsResponse;
      }
      if (stubbedMethodName == 'getArticleAttachments') {
        getArticleAttachmentsCalls++;
        return getArticleInlineAttachmentsResponse;
      }
      if (stubbedMethodName == 'deleteArticleAttachment') {
        deleteArticleAttachmentCalls++;
        return deleteArticleAttachmentResponse;
      }
      if (stubbedMethodName == 'createArticleAttachment') {
        createArticleAttachmentCalls++;
        return createArticleAttachmentResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}