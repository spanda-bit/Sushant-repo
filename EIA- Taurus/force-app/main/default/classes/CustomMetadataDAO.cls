public with sharing class CustomMetadataDAO {
  public CustomMetadataDAO() {
  }

  public String getZendeskOAuthClientID() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'ZENDESK_OAUTH_CLIENTID'
    ];

    return setting.value__c;
  }

  public String getZendeskBaseURL() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'ZENDESK_BASEURL_NO_AUTH'
    ];

    return setting.value__c;
  }

  public String getZendeskLocale() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'ZENDESK_LOCALE'
    ];

    return setting.value__c;
  }

  public String getZendeskPermissionGroupId() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'ZENDESK_PERMISSIONGROUPID'
    ];

    return setting.value__c;
  }

  public String getZendeskExternalCategoryName() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'EXTERNAL_CATEGORY_NAME'
    ];

    return setting.value__c;
  }

  public String getZendeskProfessionalCategoryName() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'PROFESSIONAL_CATEGORY_NAME'
    ];

    return setting.value__c;
  }

  public String getZendeskCustomerCategoryName() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'CUSTOMER_CATEGORY_NAME'
    ];

    return setting.value__c;
  }

  public String getAdminsUserSegmentId() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'ADMINS_USER_SEGMENT_ID'
    ];

    return setting.value__c;
  }

  public String getNrBaseUrl() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'NR_BASE_URL'
    ];

    return setting.value__c;
  }

  public String getNrToken() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'NR_TOKEN'
    ];

    return setting.value__c;
  }

  public String getHtmlImgPattern() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'HTML_IMG_PATTERN'
    ];

    return setting.value__c;
  }

  public String getHtmlLinkedArticlePattern() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'HTML_LINKED_ARTICLE_PATTERN'
    ];

    return setting.value__c;
  }
  
  public String getZendeskAccessToken() {
    Zendesk_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Zendesk_Integration_Settings__mdt
      WHERE label = 'ZNEDESK_ACCESS_TOKEN'
    ];

    return setting.value__c;
  }

  public String getIntercomAccessToken() {
    Intercom_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Intercom_Integration_Settings__mdt
      WHERE label = 'INTERCOM_ACCESS_TOKEN'
    ];

    return setting.value__c;
  }

  public String getIntercomArticleAuthor() {
    Intercom_Integration_Settings__mdt setting = [
      SELECT value__c
      FROM Intercom_Integration_Settings__mdt
      WHERE label = 'INTERCOM_ARTICLE_AUTHOR'
    ];

    return setting.value__c;
  }
}