@isTest
public class S3AttachmentAPIMock implements StubProvider {
  public Integer setAccessTokenCallCount = 0;
  public String uploadFileResponse;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof S3AttachmentAPI) {
      if (stubbedMethodName == 'uploadFileAndReturnContentUrl') {
        return uploadFileResponse;
      }
      return null;
    } else {
      return null;
    }
  }
}