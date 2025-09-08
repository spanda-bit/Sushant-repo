public with sharing class ZendeskTranslation {
  public ZendeskTranslation() {
  }

  public Long id { get; set; }
  public String locale { get; set; }
  public String title { get; set; }
  public String body { get; set; }
  public String created_at { get; set; }
  public String updated_at { get; set; }
  public Long created_by_id { get; set; }
  public Long updated_by_id { get; set; }
}