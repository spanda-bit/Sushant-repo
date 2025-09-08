public with sharing class ZendeskAttachment {
  public ZendeskAttachment() {
  }

  public Long article_id { get; set; }
  public String content_type { get; set; }
  public String content_url { get; set; }
  public String file_name { get; set; }
  public Long id { get; set; }
  public boolean inline { get; set; }
  public Integer size { get; set; }
}