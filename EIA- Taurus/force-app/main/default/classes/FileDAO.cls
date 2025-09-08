public with sharing class FileDAO {
  public FileDAO() {
  }

  public List<ContentDocumentLink> getArticleFiles(ID articleId) {
    List<ContentDocumentLink> links = [
      SELECT ContentDocumentId, LinkedEntityId
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :articleId
    ];

    return links;
  }

  public ContentVersion getContentVersion(ID ContentDocumentId) {
    ContentVersion contentDocument = [
      SELECT VersionData, FileExtension, Title
      FROM ContentVersion
      WHERE ContentDocumentId = :ContentDocumentId AND IsLatest = TRUE
    ];

    return contentDocument;
  }
}