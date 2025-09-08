@isTest(IsParallel=true)
public class UpdateTranslationRequestTest {
  @isTest
  static void testData() {
    UpdateTranslationRequest request = new UpdateTranslationRequest();
    request.translation = new ZendeskTranslation();
  }
}