trigger FileLinked on ContentDocumentLink(
  after insert,
  after update,
  after delete
) {
  EventHelper eventHelper = new EventHelper();

  if (Trigger.isInsert) {
    for (ContentDocumentLink contentDocumentLink : Trigger.new) {
      eventHelper.fileLinkedEvent(contentDocumentLink.LinkedEntityId);
    }
  }

  if (Trigger.isDelete) {
    for (ContentDocumentLink contentDocumentLink : Trigger.old) {
      eventHelper.fileLinkedEvent(contentDocumentLink.LinkedEntityId);
    }
  }
}