public class GetUserSegmentsResponse {
  public String next_page { get; set; }
  public String previous_page { get; set; }
  public Integer count { get; set; }
  public Integer page { get; set; }
  public List<ZendeskUserSegment> user_segments { get; set; }
}