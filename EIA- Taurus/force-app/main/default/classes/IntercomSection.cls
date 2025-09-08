public with sharing class IntercomSection {
  public IntercomSection() {
    this.type = 'section';
  }

  public final String type { get; private set; }
  public String id { get; set; }
  public String workspace_id { get; set; }
  public String name { get; set; }
  public Long created_at { get; set; }
  public Long updated_at { get; set; }
  public String url { get; set; }
  public String icon { get; set; }
  public Integer order { get; set; }
  public String parent_id { get; set; } // Note: does not match docs
}