public class ZendeskSyncStatus {
  @AuraEnabled
  public Datetime lastSync { get; set; }
  @AuraEnabled
  public String statusMessage { get; set; }
  @AuraEnabled
  public Id syncDataId { get; set; }
  @AuraEnabled
  public Boolean isSyncedVersion { get; set; }
  @AuraEnabled
  public Decimal status { get; set; }
  @AuraEnabled
  public Integer syncedVersion { get; set; }
  @AuraEnabled
  public Boolean show { get; set; }
}