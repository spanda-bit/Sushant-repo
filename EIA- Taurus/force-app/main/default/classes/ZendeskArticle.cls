public with sharing class ZendeskArticle {
  public ZendeskArticle() {
  }

  public String body { get; set; }
  public String locale { get; set; }
  public String permission_group_id { get; set; }
  public String title { get; set; }
  public Long user_segment_id { get; set; }
  public Long author_id { get; set; }
  public Boolean comments_disabled { get; set; }
  public Long id { get; set; }
  public Long position { get; set; }
  public Boolean promoted { get; set; }
}