@isTest(IsParallel=true)
public class ZendeskTranslationTest {
	@isTest
	static void testZendeskTranslation() {
		ZendeskTranslation translation = new ZendeskTranslation();
		translation.body = 'body';
		translation.title = 'title';
		translation.created_at = 'created';
		translation.created_by_id = 1;
		translation.id = 1;
		translation.locale = 'locale';
		translation.updated_at = 'updated';
		translation.updated_by_id = 1;
	}
}