@isTest(IsParallel=true)
public class LogHelperTest {
  // API

  @isTest
  static void executeOk() {
    LogAPIMock logAPIMock = new LogAPIMock();

    LogHelper.logAPI = (LogAPI) Test.createStub(LogAPI.class, LogAPIMock);

    List<Log> logs = new List<Log>{ new Log('Test', 'Test', 'Test') };

    System.Test.startTest();
    System.enqueueJob(new LogHelper(logs));
    System.Test.stopTest();

    System.assertEquals(1, logAPIMock.logCalls);
  }

  @isTest
  static void executeNoLogs() {
    LogAPIMock logAPIMock = new LogAPIMock();

    LogHelper.logAPI = (LogAPI) Test.createStub(LogAPI.class, LogAPIMock);

    System.Test.startTest();
    System.enqueueJob(new LogHelper());
    System.Test.stopTest();

    System.assertEquals(0, logAPIMock.logCalls);
  }

  @isTest
  static void addLogOk() {
    LogHelper helper = new LogHelper();
    System.assertEquals(LogHelper.logs.size(), 0);

    helper.addLog('Test', 'Test', 'Test');

    System.assertEquals(LogHelper.logs.size(), 1);
  }
}