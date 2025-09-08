public class GetIntercomCollectionsResponse {
  public String type { get; set; }
  public List<IntercomCollection> data { get; set; }
  public Integer totalCount { get; set; }
  public IntercomPages pages { get; set; }
}