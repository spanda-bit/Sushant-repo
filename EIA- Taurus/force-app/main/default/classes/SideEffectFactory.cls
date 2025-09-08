public with sharing class SideEffectFactory {
  public SideEffectFactory() {

  }

  public SideEffect getSideEffect(
    Enums.SideEffectType sideEffectType,
    IntercomArticleSyncData__c syncData) {
    if (sideEffectType == null) {
      return null;
    }
    if (sideEffectType == Enums.SideEffectType.INTERCOM_STATE_ARTICLE_DELETE) {
      return new IntercomStateArticleDelete(syncData);
    }
    if (sideEffectType == Enums.SideEffectType.INTERCOM_STATE_ARTICLE_INSERT) {
      return new IntercomStateArticleInsert(syncData);
    }
    if (sideEffectType == Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE) {
      return new IntercomStateArticleUpdate(syncData);
    }
    return null;
  }

  public SideEffect getSideEffect(
    Enums.SideEffectType sideEffectType,
    IntercomSectionMappingDAO sectionMappingDAO,
    IntercomSectionMapping__c sectionMapping) {
    if (sideEffectType == null) {
      return null;
    }
    if (sideEffectType == Enums.SideEffectType.INTERCOM_STATE_SECTION_DELETE) {
      return new IntercomStateSectionDelete(sectionMappingDAO, sectionMapping);
    }
    if (sideEffectType == Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT) {
      return new IntercomStateSectionUpsert(sectionMappingDAO, sectionMapping);
    }
    return null;
  }
}