public class GenericResponse {
  @AuraEnabled
  public Boolean ok;
  @AuraEnabled
  public String errorMsg;
  @AuraEnabled
  public Object successObject;

  public GenericResponse() {
  }

  public GenericResponse(Boolean ok, String errorMsg, Object successObject) {
    this.ok = ok;
    this.errorMsg = errorMsg;
    this.successObject = successObject;
  }
}