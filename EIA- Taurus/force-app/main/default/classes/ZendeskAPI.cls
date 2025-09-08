public virtual class ZendeskAPI {
  protected final String ZENDESK_BASEURL = 'callout:Zendesk_API';
  protected String ZENDESK_ACCESS_TOKEN;
  protected String ZENDESK_BASEURL_NO_AUTH;
  
  @TestVisible
  protected ZendeskUser user;
  @TestVisible
  protected ZendeskOAuthToken token;

  @testVisible
  protected CustomMetadataDAO metadataDAO = new CustomMetadataDAO();

  public ZendeskAPI() {
    this.ZENDESK_BASEURL_NO_AUTH = this.metadataDAO.getZendeskBaseURL();
    this.ZENDESK_ACCESS_TOKEN = metadataDAO.getZendeskAccessToken();
  }

  public ZendeskAPI(ZendeskOAuthToken token, ZendeskUser user) {
    this.ZENDESK_BASEURL_NO_AUTH = this.metadataDAO.getZendeskBaseURL();

    this.token = token;
    this.user = user;
  }

  public void setUser(ZendeskUser user) {
    this.user = user;
  }

  public void setOAuthToken(ZendeskOAuthToken token) {
    this.token = token;
  }
}