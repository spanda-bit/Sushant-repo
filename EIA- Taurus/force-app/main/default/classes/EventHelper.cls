public class EventHelper {
  @testVisible
  private static ChangeEventService changeEventService = new ChangeEventService();

  @testVisible
  private static LogHelper logHelperInstance = new LogHelper();

  public EventHelper() {
  }

  public void startSyncEvent(String articleVersionId, Integer categoryCount, String source) {
    SyncStartedEvent__e startEvent = new SyncStartedEvent__e();
    startEvent.categoryCount__c = categoryCount;
    startEvent.articleVersionId__c = articleVersionId;
    startEvent.Source__c = source;

    publishStartSyncEvent(startEvent);
  }

  public void startSyncEvent(String articleVersionId, Integer categoryCount) {
    SyncStartedEvent__e startEvent = new SyncStartedEvent__e();
    startEvent.categoryCount__c = categoryCount;
    startEvent.articleVersionId__c = articleVersionId;

    publishStartSyncEvent(startEvent);
  }

  public void publishStartSyncEvent(SyncStartedEvent__e startEvent) {
    Database.SaveResult startResult = EventBus.publish(startEvent);

    if (startResult.isSuccess()) {
      logHelperInstance.addLog(
        'EventHelper',
        'startSyncEvent',
        'Successfully published start sync event.'
      );
    } else {
      for (Database.Error e : startResult.getErrors()) {
        String m = 'Event Error: ' + e.getStatusCode() + ' - ' + e.getMessage();
        logHelperInstance.addLog('EventHelper', 'startSyncEvent', m);
      }
    }
  }

  public void finishSyncEvent(
    String articleVersionId,
    String message,
    Enums.FinishEventType finishType
  ) {
    SyncFinishedEvent__e syncEvent = new SyncFinishedEvent__e();
    syncEvent.ArticleVersionId__c = articleVersionId;
    if (articleVersionId != null && message != null) {
      syncEvent.Message__c = message;
    }
    syncEvent.type__c = finishType.name();
   
    publishFinishSyncEvent(syncEvent);
  }

  public void finishSyncEvent(
    String articleVersionId,
    String message,
    Enums.FinishEventType finishType,
    String source
  ) {
    SyncFinishedEvent__e syncEvent = new SyncFinishedEvent__e();
    syncEvent.ArticleVersionId__c = articleVersionId;
    syncEvent.Source__c = source;
    if (articleVersionId != null && message != null) {
      syncEvent.Message__c = message;
    }
    syncEvent.type__c = finishType.name();

    publishFinishSyncEvent(syncEvent);
  }

  public void publishFinishSyncEvent(SyncFinishedEvent__e syncEvent) {
    Database.SaveResult result = EventBus.publish(syncEvent);

    if (result.isSuccess()) {
      logHelperInstance.addLog(
        'EventHelper',
        'finishSyncEvent',
        'Successfully published finish sync event.'
      );
    } else {
      for (Database.Error e : result.getErrors()) {
        String m = 'Event Error: ' + e.getStatusCode() + ' - ' + e.getMessage();
        logHelperInstance.addLog('EventHelper', 'finishSyncEvent', m);
      }
    }
  }

  public void topicAssignedEvent(Id articleVersionId) {
    changeEventService.createChangeEvent(
      articleVersionId,
      Enums.ChangeEventType.TOPIC
    );

    TopicAssigned__e event = new TopicAssigned__e();
    Database.SaveResult result = EventBus.publish(event);

    if (result.isSuccess()) {
      logHelperInstance.addLog(
        'EventHelper',
        'topicAssignedEvent',
        'Successfully published topic assigned event.'
      );
    } else {
      for (Database.Error e : result.getErrors()) {
        String m = 'Event Error: ' + e.getStatusCode() + ' - ' + e.getMessage();
        logHelperInstance.addLog('EventHelper', 'topicAssignedEvent', m);
      }
    }
  }

  public void fileLinkedEvent(Id articleVersionId) {
    changeEventService.createChangeEvent(
      articleVersionId,
      Enums.ChangeEventType.ATTACHMENT
    );

    TopicAssigned__e event = new TopicAssigned__e();
    Database.SaveResult result = EventBus.publish(event);

    if (result.isSuccess()) {
      logHelperInstance.addLog(
        'EventHelper',
        'fileLinkedEvent',
        'Successfully published file linked event.'
      );
    } else {
      for (Database.Error e : result.getErrors()) {
        String m = 'Event Error: ' + e.getStatusCode() + ' - ' + e.getMessage();
        logHelperInstance.addLog('EventHelper', 'fileLinkedEvent', m);
      }
    }
  }
}