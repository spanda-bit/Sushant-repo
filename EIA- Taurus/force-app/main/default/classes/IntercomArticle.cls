public with sharing class IntercomArticle {
  public IntercomArticle() {
    this.type = 'article';
  }

  public final String type { get; private set; }
  public String id { get; set; }
  public String workspace_id { get; set; }
  public String title { get; set; }
  public String description { get; set; }
  public String body { get; set; }
  public String author_id { get; set; }
  public String state { get; set; }
  public Long created_at { get; set; }
  public Long updated_at { get; set; }
  public String url { get; set; }
  public String parent_id { get; set; }
  public String parent_type { get; set; }
}