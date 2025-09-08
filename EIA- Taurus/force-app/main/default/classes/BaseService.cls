public virtual class BaseService {
  @TestVisible
  protected ZendeskUser user;
  @TestVisible
  protected ZendeskOAuthToken token;

  public BaseService() {
  }

  public virtual void setUser(ZendeskUser user) {
    this.user = user;
  }

  public virtual void setOAuthToken(ZendeskOAuthToken token) {
    this.token = token;
  }
}