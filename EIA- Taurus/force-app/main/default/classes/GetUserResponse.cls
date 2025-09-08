public class GetUserResponse {
  public Integer next_page { get; set; }
  public Integer previous_page { get; set; }
  public Integer count { get; set; }
  public List<ZendeskUser> users { get; set; }
}