@isTest(IsParallel=true)
public class ZendeskArticleTest {
	@isTest
	static void ZendeskArticleTest() {
		ZendeskArticle article = new ZendeskArticle();
		article.author_id = 1;
		article.body = 'body';
		article.comments_disabled = true;
		article.id = 1;
		article.locale = 'en';
		article.permission_group_id = 'group';
		article.position = 1;
		article.promoted = true;
		article.title = 'title';
		article.user_segment_id = 1;
	}
}