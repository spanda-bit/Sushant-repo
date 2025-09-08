public class ChangeEventDAOMock implements StubProvider {
  public Integer createChangeEventCalls = 0;
  public Integer getArticleEventCountCalls = 0;
  public Integer clearAllEventsForArticleCalls = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof ChangeEventDAO) {
      if (stubbedMethodName == 'createChangeEvent') {
        createChangeEventCalls++;
        return null;
      }

      if (stubbedMethodName == 'getArticleEventCount') {
        getArticleEventCountCalls++;
        return 0;
      }

      if (stubbedMethodName == 'clearAllEventsForArticle') {
        clearAllEventsForArticleCalls++;
        return null;
      }

      return null;
    } else {
      return null;
    }
  }
}