@isTest(IsParallel=true)
public class IntercomInsertSectionRequestTest {
  @isTest
  static void IntercomInsertSectionRequestTest() {
    IntercomInsertSectionRequest request = new IntercomInsertSectionRequest();
    request.name = 'name';
    request.parent_id = 'parent_id';
  }
}