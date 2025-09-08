public with sharing class IntercomCollectionService {
  @testVisible
  private IntercomHelpCenterAPI helpCenterAPI = new IntercomHelpCenterAPI();

  public IntercomCollectionService() {
  }

  public void authenticate() {
    helpCenterAPI.setAccessToken();
  }

  public List<IntercomCollection> getCollections() {
    return helpCenterAPI.listAllCollections();
  }
}