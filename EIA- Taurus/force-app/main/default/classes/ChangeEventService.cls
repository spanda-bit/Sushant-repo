public class ChangeEventService {
  @testVisible
  private static ChangeEventDAO eventDAO = new ChangeEventDAO();

  public ChangeEventService() {
  }

  public void createChangeEvent(
    Id articleVersionId,
    Enums.ChangeEventType type
  ) {
    eventDAO.createChangeEvent(articleVersionId, type);
  }

  public Integer getArticleEventCount(
    Id articleVersionId,
    Enums.ChangeEventType type
  ) {
    return eventDAO.getArticleEventCount(articleVersionId, type);
  }

  public void clearAllEventsForArticle(Id articleVersionId) {
    eventDAO.clearAllEventsForArticle(articleVersionId);
  }
}