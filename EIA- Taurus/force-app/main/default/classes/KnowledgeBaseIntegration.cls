public interface KnowledgeBaseIntegration {
  void authenticate();
  void syncArticle(
    Id articleVersionId,
    Knowledge__kav articleVersion,
    List<SalesForceService.Categorization> allCategorizations,
    List<SalesForceService.Categorization> categorizations
  );
  void archiveArticle(
    Id articleVersionId,
    Knowledge__kav articleVersion,
    List<SalesForceService.Categorization> categorizations
  );
}