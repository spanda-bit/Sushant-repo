public class ChangeEventDAO {
  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public ChangeEventDAO() {
  }

  public void createChangeEvent(
    Id articleVersionId,
    Enums.ChangeEventType type
  ) {
    ChangeEvent__c changeEvent = new ChangeEvent__c();
    changeEvent.Type__c = type.name();
    changeEvent.ArticleVersionId__c = articleVersionId;

    insert changeEvent;
  }

  public Integer getArticleEventCount(
    Id articleVersionId,
    Enums.ChangeEventType type
  ) {
    List<AggregateResult> dataList = [
      SELECT count(Id) eventCount
      FROM ChangeEvent__c
      WHERE Type__c = :type.name() AND ArticleVersionId__c = :articleVersionId
      GROUP BY ArticleVersionId__c
    ];

    if (dataList.size() > 0) {
      return Integer.valueOf(dataList.get(0).get('eventCount'));
    } else {
      return 0;
    }
  }

  public void clearAllEventsForArticle(Id articleVersionId) {
    logHelperInstance.addLog(
      'ChangeEventDAO',
      'clearAllEventsForArticle',
      'Clearing all change events for article: ' + articleVersionId
    );

    ChangeEvent__c[] events = [
      SELECT Id
      FROM ChangeEvent__c
      WHERE ArticleVersionId__c = :articleVersionId
    ];

    delete events;
  }
}