public with sharing class IntercomCollection {
    public IntercomCollection() {
        this.type = 'collection';
    }
    
    public final String type { get; private set; }
    public String id { get; set; }
    public String workspace_id { get; set; }
    public String name { get; set; }
    public String description { get; set; }
    public Long created_at { get; set; }
    public Long updated_at { get; set; }
    public String url { get; set; }
    public String icon { get; set; }
    public Integer order { get; set; }
    public String parent_id { get; set; }
}