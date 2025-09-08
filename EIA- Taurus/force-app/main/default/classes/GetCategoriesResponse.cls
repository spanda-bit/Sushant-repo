public class GetCategoriesResponse {
  public String next_page { get; set; }
  public String previous_page { get; set; }
  public Integer count { get; set; }
  public Integer page { get; set; }
  public List<ZendeskCategory> categories { get; set; }
}