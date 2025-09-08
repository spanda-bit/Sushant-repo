public class Log {
  public String methodName;
  public String className;
  public String message;
  public String org;
  private String logType;
  private String sfTime;

  public Log(String className, String methodName, String message) {
    this.className = className;
    this.methodName = methodName;
    this.message = message;
    this.logType = 'SF-ZD integration';
    this.sfTime = System.now().format('dd-MM-yyyy hh:mm:ss');
  }
}