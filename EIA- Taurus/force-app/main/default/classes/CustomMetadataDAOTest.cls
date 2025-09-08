@isTest(IsParallel=true)
public class CustomMetadataDAOTest {
  @isTest
  static void getZendeskOAuthClientIDOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String clientId = dao.getZendeskOAuthClientID();

    // System.assertEquals('12345', clientId);
  }

  @isTest
  static void getZendeskBaseURLOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String url = dao.getZendeskBaseURL();

    // System.assertEquals(
    //   'https://globalizationpartners1601484985.zendesk.com',
    //   url
    // );
  }

  @isTest
  static void getZendeskLocaleOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String locale = dao.getZendeskLocale();

    // System.assertEquals('en-us', locale);
  }

  @isTest
  static void getZendeskPermissionGroupIdOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String groupId = dao.getZendeskPermissionGroupId();

    // System.assertEquals('3745773', groupId);
  }

  @isTest
  static void getZendeskExternalCategoryNameOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String name = dao.getZendeskExternalCategoryName();

    // System.assertEquals('External', name);
  }

  @isTest
  static void getZendeskProfessionalCategoryNameOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String name = dao.getZendeskProfessionalCategoryName();

    // System.assertEquals('Professional_Help_Center', name);
  }

  @isTest
  static void getZendeskCustomerCategoryNameOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String name = dao.getZendeskCustomerCategoryName();

    // System.assertEquals('Customer_Help_Center', name);
  }

  @isTest
  static void getAdminsUserSegmentIdOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String segmentId = dao.getAdminsUserSegmentId();

    // System.assertEquals('360001982954', segmentId);
  }

  @isTest
  static void getNrBaseUrlOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String url = dao.getNrBaseUrl();

    // System.assertEquals('https://log-api.newrelic.com', url);
  }

  @isTest
  static void getNrTokenOk() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String token = dao.getNrToken();

    // System.assertEquals('Your NR token', token);
  }

  @isTest
  static void getHtmlImgPattern() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String token = dao.getHtmlImgPattern();

    // System.assertEquals('<img[^>]+src="([^">]+)"', token);
  }

  @isTest
  static void getHtmlLinkedArticlePattern() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String token = dao.getHtmlLinkedArticlePattern();

    // System.assertEquals('"/articles/Knowledge/([^">]+)"', token);
  }
  
  @isTest
  static void getZendeskAccessToken() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String name = dao.getZendeskAccessToken();
  } 
  
  @isTest
  static void getIntercomAccessToken() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String name = dao.getIntercomAccessToken();
  } 
    
  @isTest
  static void getIntercomArticleAuthor() {
    CustomMetadataDAO dao = new CustomMetadataDAO();
    String name = dao.getIntercomArticleAuthor();
  } 
}