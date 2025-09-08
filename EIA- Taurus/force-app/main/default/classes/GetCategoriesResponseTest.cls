@isTest(IsParallel=true)
public class GetCategoriesResponseTest {
	@isTest
	static void testData() {
		GetCategoriesResponse item = new GetCategoriesResponse();
		item.count = 1;
		item.next_page = 'next_page';
		item.previous_page = 'previous_page';
		item.categories = new List<ZendeskCategory>();
	}
}