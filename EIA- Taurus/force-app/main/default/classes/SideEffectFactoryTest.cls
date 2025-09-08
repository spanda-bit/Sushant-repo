@isTest(IsParallel=true)
public class SideEffectFactoryTest {
  @testVisible
  private static IntercomArticleSyncData__c articleSyncData = new IntercomArticleSyncData__c();

  @testVisible
  private static IntercomSectionMappingDAO sectionMappingDao = new IntercomSectionMappingDAO();

  @testVisible
  private static IntercomSectionMapping__c sectionMapping = new IntercomSectionMapping__c();

  @isTest
  static void getSideEffectArticleNullOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(null, articleSyncData);
    Test.stopTest();

    System.assertEquals(null, sideEffect);
  }

  @isTest
  static void getSideEffectArticleDeleteOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_ARTICLE_DELETE, 
      articleSyncData
    );
    Test.stopTest();

    System.assert(sideEffect instanceof IntercomStateArticleDelete);
  }

  @isTest
  static void getSideEffectArticleInsertOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_ARTICLE_INSERT, 
      articleSyncData
    );
    Test.stopTest();

    System.assert(sideEffect instanceof IntercomStateArticleInsert);
  }

  @isTest
  static void getSideEffectArticleUpdateOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_ARTICLE_UPDATE, 
      articleSyncData
    );
    Test.stopTest();

    System.assert(sideEffect instanceof IntercomStateArticleUpdate);
  }

  @isTest
  static void getSideEffectArticleNotOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_SECTION_DELETE,
      articleSyncData
    );
    Test.stopTest();

    System.assertEquals(null, sideEffect);
  }

  @isTest
  static void getSideEffectSectionNullOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      null,
      sectionMappingDao,
      sectionMapping
    );
    Test.stopTest();

    System.assertEquals(null, sideEffect);
  }

  @isTest
  static void getSideEffectSectionDeleteeOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_SECTION_DELETE,
      sectionMappingDao,
      sectionMapping
    );
    Test.stopTest();

    System.assert(sideEffect instanceof IntercomStateSectionDelete);
  }

  @isTest
  static void getSideEffectSectionUpsertOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_SECTION_UPSERT,
      sectionMappingDao,
      sectionMapping
    );
    Test.stopTest();

    System.assert(sideEffect instanceof IntercomStateSectionUpsert);
  }

  @isTest
  static void getSideEffectSectionNotOk() {
    SideEffectFactory sideEffectFactory = new SideEffectFactory();

    Test.startTest();
    SideEffect sideEffect = sideEffectFactory.getSideEffect(
      Enums.SideEffectType.INTERCOM_STATE_ARTICLE_INSERT, 
      sectionMappingDao,
      sectionMapping
    );
    Test.stopTest();

    System.assertEquals(null, sideEffect);
  }
}