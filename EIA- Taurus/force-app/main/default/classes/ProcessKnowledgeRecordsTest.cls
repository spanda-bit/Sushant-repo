@isTest(IsParallel=true)
public class ProcessKnowledgeRecordsTest {
  @isTest
  static void callTestData() {
    List<Knowledge__kav> articleList = [SELECT Id FROM Knowledge__kav LIMIT 2];
    ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(
      articleList
    );
    ProcessKnowledgeRecords controller = new ProcessKnowledgeRecords(ssc);

    System.Test.startTest();
    controller.redirectToLC();
    System.Test.stopTest();
  }
}