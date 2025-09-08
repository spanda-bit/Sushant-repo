@isTest(IsParallel=true)
public class IntercomUpdateSectionRequestTest {
  @isTest
  static void IntercomUpdateSectionRequestTest() {
    IntercomUpdateSectionRequest request = new IntercomUpdateSectionRequest();
    request.name = 'name';
    request.parent_id = 'parent_id';
  }
}