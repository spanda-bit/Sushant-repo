@isTest
public class ArticleOrderDTOTest {
  @isTest
  static void ArticleOrderDTOTest() {
    ArticleOrderDTO dto = new ArticleOrderDTO();
    dto.articles = new Map<String, Map<String, List<ZendeskArticle>>>();
    dto.show = true;
  }
}