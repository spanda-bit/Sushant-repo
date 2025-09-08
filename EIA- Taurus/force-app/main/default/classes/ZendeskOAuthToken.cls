public with sharing class ZendeskOAuthToken {
  public Long id { get; set; }
  public Long client_id { get; set; }
  public List<String> scopes { get; set; }
  public String full_token { get; set; }
}