public with sharing class GPSystemException extends Exception {
  public static final String ARTICLE_VERSION_NOT_FOUND = 'Article version not found. Id ';

  public static final String ARTICLE_CREATE_FAIL = 'Zendesk API Error: Failed to create article.';

  public static final String ARTICLE_UPDATE_FAIL = 'Zendesk API Error: Failed to update article.';

  public static final String PROPERTIES_UPDATE_FAIL = 'Failed to update article properties';

  public static final String CATEGORY_STRUCTURE_FAIL = 'Error occured while getting categories structure.';

  public static final String GET_CATEGORIZATIONS_FAIL = 'Error occured while getting all categories names.';

  public static final String REORDER_CATEGORIES_FAIL = 'Error occured while reordering categories.';

  public static final String INTERCOM_GET_ARTICLE_FAIL = 'Intercom API Error: Failed to get article.';

  public static final String INTERCOM_CREATE_ARTICLE_FAIL = 'Intercom API Error: Failed to create article.';

  public static final String INTERCOM_UPDATE_ARTICLE_FAIL = 'Intercom API Error: Failed to update article.';

  public static final String INTERCOM_DELETE_ARTICLE_FAIL = 'Intercom API Error: Failed to delete article.';

  public static final String INTERCOM_GET_COLLECTIONS_FAIL = 'Intercom API Error: Failed to get collections.';

  public static final String INTERCOM_GET_SECTIONS_FAIL = 'Intercom API Error: Failed to get sections.';

  public static final String INTERCOM_UPDATE_SECTIONS_FAIL = 'Intercom API Error: Failed to update sections.';

  public static final String INTERCOM_INSERT_SECTIONS_FAIL = 'Intercom API Error: Failed to insert sections.';

  public static final String INTERCOM_DELETE_SECTIONS_FAIL = 'Intercom API Error: Failed to delete sections.';

  public static final String INTERCOM_RESOLVE_SECTION_FAIL = 'Failed to correlate SF article section with Intercom section.';

  public static final String S3_UPLOAD_FILE_FAIL = 'S3 API Error: Failed to upload file.';

  public GPSystemException(Long num) {
  }
}