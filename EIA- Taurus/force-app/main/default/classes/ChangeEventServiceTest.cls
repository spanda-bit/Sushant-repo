@isTest(IsParallel=true)
public class ChangeEventServiceTest {
  @isTest
  static void createChangeEventOk() {
    ChangeEventService changeEventServiceInstance = new ChangeEventService();

    ChangeEventDAOMock daoMock = new ChangeEventDAOMock();

    ChangeEventService.eventDAO = (ChangeEventDAO) Test.createStub(
      ChangeEventDAO.class,
      daoMock
    );

    // test

    changeEventServiceInstance.createChangeEvent(
      'ka05Y000001nff4QAA',
      Enums.ChangeEventType.ATTACHMENT
    );

    System.assertEquals(1, daoMock.createChangeEventCalls);
  }

  @isTest
  static void getArticleEventCountOk() {
    ChangeEventService changeEventServiceInstance = new ChangeEventService();

    ChangeEventDAOMock daoMock = new ChangeEventDAOMock();

    ChangeEventService.eventDAO = (ChangeEventDAO) Test.createStub(
      ChangeEventDAO.class,
      daoMock
    );

    // test

    changeEventServiceInstance.getArticleEventCount(
      'ka05Y000001nff4QAA',
      Enums.ChangeEventType.ATTACHMENT
    );

    System.assertEquals(1, daoMock.getArticleEventCountCalls);
  }

  @isTest
  static void clearAllEventsForArticleOk() {
    ChangeEventService changeEventServiceInstance = new ChangeEventService();

    ChangeEventDAOMock daoMock = new ChangeEventDAOMock();

    ChangeEventService.eventDAO = (ChangeEventDAO) Test.createStub(
      ChangeEventDAO.class,
      daoMock
    );

    // test

    changeEventServiceInstance.clearAllEventsForArticle('ka05Y000001nff4QAA');

    System.assertEquals(1, daoMock.clearAllEventsForArticleCalls);
  }
}