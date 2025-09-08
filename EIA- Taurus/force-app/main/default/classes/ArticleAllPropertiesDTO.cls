public class ArticleAllPropertiesDTO {
  public Map<String, List<ArticlePropertiesDTO>> articlePropertiesByCategory;
  public Boolean show;

  public class ArticlePropertiesDTO {
    @AuraEnabled
    public String sectionLabel { get; set; }
    @AuraEnabled
    public Long sectionId { get; set; }
    @AuraEnabled
    public Boolean promoted { get; set; }
    @AuraEnabled
    public Boolean comments { get; set; }
  }
}