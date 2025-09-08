@isTest
public class TopicDAOMock implements StubProvider {
  public List<TopicAssignment> dataToReturn = new List<TopicAssignment>();

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    System.Type returnType,
    List<System.Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof TopicDAO) {
      if (stubbedMethodName == 'getArticleTopics') {
        return dataToReturn;
      }

      return null;
    } else {
      return null;
    }
  }
}