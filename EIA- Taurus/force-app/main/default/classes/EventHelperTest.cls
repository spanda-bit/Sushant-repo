@isTest(IsParallel=true)
public class EventHelperTest {
  private static ChangeEventServiceMock changeEventServiceMock = new ChangeEventServiceMock();

  private static LogHelperMock logHelperMock = new LogHelperMock();

  private static void setup() {
    // prepare LogHelper mock

    EventHelper.logHelperInstance = (LogHelper) Test.createStub(
      LogHelper.class,
      LogHelperMock
    );

    // prepare ChangeEventService mock

    EventHelper.changeEventService = (ChangeEventService) Test.createStub(
      ChangeEventService.class,
      changeEventServiceMock
    );
  }

  @isTest
  static void startSyncEventOk() {
    setup();

    EventHelper helper = new EventHelper();

    System.Test.startTest();
    helper.startSyncEvent('ka05Y000001nff4QAA', 4);
    System.Test.stopTest();

    System.assertEquals(1, logHelperMock.addLogCount);
  }

  @isTest
  static void startSyncEventWithSourceOk() {
    setup();

    EventHelper helper = new EventHelper();

    System.Test.startTest();
    helper.startSyncEvent('ka05Y000001nff4QAA', 4, 'TestSource');
    System.Test.stopTest();

    System.assertEquals(1, logHelperMock.addLogCount);
  }

  @isTest
  static void finishSyncEventOk() {
    setup();

    EventHelper helper = new EventHelper();

    System.Test.startTest();
    helper.finishSyncEvent(null, null, Enums.FinishEventType.MAIN);
    System.Test.stopTest();

    System.assertEquals(1, logHelperMock.addLogCount);
  }

  @isTest
  static void finishSyncEventWithSourceOk() {
    setup();

    EventHelper helper = new EventHelper();

    System.Test.startTest();
    helper.finishSyncEvent('testId', 'message', Enums.FinishEventType.MAIN, 'testSource');
    System.Test.stopTest();

    System.assertEquals(1, logHelperMock.addLogCount);
  }

  @isTest
  static void topicAssignedEventOk() {
    setup();

    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;

    EventHelper helper = new EventHelper();

    System.Test.startTest();
    helper.topicAssignedEvent(kavID);
    System.Test.stopTest();

    System.assertEquals(1, logHelperMock.addLogCount);
  }

  @isTest
  static void fileLinkedEventOk() {
    setup();

    List<Knowledge__kav> articles = TestDataFactory.createArticleVersions(1);
    Id kavID = articles.get(0).Id;

    EventHelper helper = new EventHelper();

    System.Test.startTest();
    helper.fileLinkedEvent(kavID);
    System.Test.stopTest();

    System.assertEquals(1, logHelperMock.addLogCount);
  }
}