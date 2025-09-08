@isTest(IsParallel=true)
public class GetIntercomCollectionsResponseTest {
  @isTest
  static void testData() {
    GetIntercomCollectionsResponse item = new GetIntercomCollectionsResponse();
    item.data = new List<IntercomCollection>();
    item.pages = new IntercomPages();
    item.totalCount = 5;
    item.type = 'list';
  }
}