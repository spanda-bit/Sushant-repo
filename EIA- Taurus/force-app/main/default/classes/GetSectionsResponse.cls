public class GetSectionsResponse {
  public String next_page { get; set; }
  public String previous_page { get; set; }
  public Integer count { get; set; }
  public Integer page { get; set; }
  public List<ZendeskSection> sections { get; set; }
}