public with sharing class GetSectionArticlesResponse {
  public String next_page { get; set; }
  public List<ZendeskArticle> articles { get; set; }
}