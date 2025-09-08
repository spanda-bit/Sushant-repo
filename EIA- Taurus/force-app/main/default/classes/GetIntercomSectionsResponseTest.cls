@isTest(IsParallel=true)
public class GetIntercomSectionsResponseTest {
  @isTest
  static void testData() {
    GetIntercomSectionsResponse item = new GetIntercomSectionsResponse();
    item.data = new List<IntercomSection>();
    item.pages = new IntercomPages();
    item.totalCount = 5;
    item.type = 'list';
  }
}