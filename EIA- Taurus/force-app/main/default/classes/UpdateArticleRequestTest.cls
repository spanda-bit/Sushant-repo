@isTest(IsParallel=true)
public class UpdateArticleRequestTest {
  @isTest
  static void updateArticleRequestTest() {
    UpdateArticleRequest request = new UpdateArticleRequest();
    request.article = new ZendeskArticle();
  }
}