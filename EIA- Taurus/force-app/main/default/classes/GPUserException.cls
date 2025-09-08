public with sharing class GPUserException extends Exception {
  public static final String SYNC_DRAFT_VERSION = 'Draft versions cannot be synced. Please publish this version and try again.';

  public static final String SYNC_NO_EXTERNAL_CATEGORY = 'Only articles with valid External subcategories assigned are synced to Help Centers.';

  public static final String ARCHIVE_UNSYNCED_VERSION = 'Archive on Help Centers can only be performed on the synced version of the article';

  public static final String SYNC_LARGE_ATTACHMENT = 'Some attached files are too long to be synced. Please remove or change this file: ';

  public GPUserException(Long num) {
  }
}