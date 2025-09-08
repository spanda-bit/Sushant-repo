@isTest
public class ZendeskLabelAPIMock implements StubProvider {
  public List<ZendeskLabel> getLabelsResponse;
  public Integer createLabelCalls = 0;
  public Integer getLabelsCalls = 0;
  public Integer deleteLabelCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ZendeskLabelAPI) {
      if (stubbedMethodName == 'createLabel') {
        createLabelCalls++;
        return true;
      }
      if (stubbedMethodName == 'getArticleLabels') {
        getLabelsCalls++;
        return getLabelsResponse;
      }
      if (stubbedMethodName == 'deleteArticleLabel') {
        deleteLabelCalls++;
        return true;
      }
      return null;
    } else {
      return null;
    }
  }
}