public class LogHelper implements Queueable, Database.AllowsCallouts {
  @testVisible
  private static LogAPI logAPI = new LogAPI();

  @testVisible
  public static List<Log> logs = new List<Log>();

  @testVisible
  public List<Log> logsToCommit = new List<Log>();

  public static Boolean clearBuffer = true;

  public LogHelper() {
  }

  public LogHelper(List<Log> logs) {
    this.logsToCommit = logs;
  }

  public static List<Log> getLogs() {
    return logs;
  }

  public void execute(QueueableContext context) {
    publishLogs();
  }

  public void publishLogs() {
    if (logsToCommit.size() > 0) {
      String org = this.getLogOrg();

      for (Log log : logsToCommit) {
        log.org = org;
      }

      logAPI.bulkLog(logsToCommit);

      if (clearBuffer) {
        logs.clear();
        logsToCommit.clear();
      }
    }
  }

  public static void logLocal(String className, String methodName, String msg) {
    System.debug(className + '.' + methodName + ' ::: ' + msg);
  }

  public void addLog(String className, String methodName, String message) {
    Log log = new Log(className, methodName, message);
    logs.add(log);
  }

  public void addLog(
    String className,
    String methodName,
    String message,
    Boolean addToCommitList
  ) {
    Log log = new Log(className, methodName, message);
    logsToCommit.add(log);
  }

  public void addLogs(List<Log> logs) {
    logsToCommit.addAll(logs);
  }

  private String getLogOrg() {
    return [SELECT name FROM Organization LIMIT 1].name;
  }
}