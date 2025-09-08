@isTest(IsParallel=true)
public class EnumsTest {
  @isTest
  static void callTestData() {
    System.Test.startTest();
    Enums.ArticleRecordTypes recordType1 = Enums.ArticleRecordTypes.Additional_Resources_Articles;
    Enums.ArticleRecordTypes recordType2 = Enums.ArticleRecordTypes.FAQ;
    Enums.ArticleRecordTypes recordType3 = Enums.ArticleRecordTypes.Policy_Procedures;
    Enums.ArticleRecordTypes recordType4 = Enums.ArticleRecordTypes.Solution_How_to;
    Enums.ChangeEventType eventType1 = Enums.ChangeEventType.ATTACHMENT;
    Enums.ChangeEventType eventType2 = Enums.ChangeEventType.TOPIC;
    Enums.PublishStatus publishStatus1 = Enums.PublishStatus.Archived;
    Enums.PublishStatus publishStatus2 = Enums.PublishStatus.Draft;
    Enums.PublishStatus publishStatus3 = Enums.PublishStatus.Online;
    Enums.SyncStatus syncStatus1 = Enums.SyncStatus.ERROR;
    Enums.SyncStatus syncStatus2 = Enums.SyncStatus.NOT_SYNCED;
    Enums.SyncStatus syncStatus3 = Enums.SyncStatus.SUCCESS;
    System.Test.stopTest();
  }

  @isTest
  static void enumsTest() {
    Enums e = new Enums();
  }
}