trigger TopicAssigned on TopicAssignment(
  after insert,
  after update,
  after delete
) {
  EventHelper eventHelper = new EventHelper();

  if (Trigger.isInsert) {
    for (TopicAssignment topicAssignment : Trigger.new) {
      eventHelper.topicAssignedEvent(topicAssignment.EntityId);
    }
  }

  if (Trigger.isDelete) {
    for (TopicAssignment topicAssignment : Trigger.old) {
      eventHelper.topicAssignedEvent(topicAssignment.EntityId);
    }
  }
}