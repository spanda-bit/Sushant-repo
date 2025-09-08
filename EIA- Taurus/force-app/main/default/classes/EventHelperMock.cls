@isTest
public class EventHelperMock implements System.StubProvider {
  public static Integer startSyncEventCount = 0;
  public static Integer finishSyncEventCount = 0;
  public static Integer topicAssignedEventCount = 0;
  public static Integer fileLinkedEventCount = 0;

  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    Type returnType,
    List<Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    if (stubbedObject instanceof KnowledgeHelper) {
      if (stubbedMethodName == 'startSyncEvent') {
        startSyncEventCount++;
      }
      if (stubbedMethodName == 'finishSyncEvent') {
        finishSyncEventCount++;
      }
      if (stubbedMethodName == 'topicAssignedEvent') {
        topicAssignedEventCount++;
      }
      if (stubbedMethodName == 'fileLinkedEvent') {
        fileLinkedEventCount++;
      }
      return null;
    } else
      return null;
  }
}