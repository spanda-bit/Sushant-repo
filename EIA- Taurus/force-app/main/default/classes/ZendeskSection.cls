public with sharing class ZendeskSection {
  public ZendeskSection() {
  }

  public String name { get; set; }
  public Long category_id { get; set; }
  public Long position { get; set; }
  public Long parent_section_id { get; set; }
  public Long id { get; set; }
}