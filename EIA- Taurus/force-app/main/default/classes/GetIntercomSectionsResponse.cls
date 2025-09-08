public class GetIntercomSectionsResponse {
  public String type { get; set; }
  public List<IntercomSection> data { get; set; }
  public Integer totalCount { get; set; }
  public IntercomPages pages { get; set; }
}