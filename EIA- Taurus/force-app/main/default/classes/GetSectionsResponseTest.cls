@isTest(IsParallel=true)
public class GetSectionsResponseTest {
	@isTest
	static void testData() {
		GetSectionsResponse item = new GetSectionsResponse();
		item.sections = new List<ZendeskSection>{ new ZendeskSection() };
		item.count = 1;
		item.next_page = 'next_page';
		item.previous_page = 'previous_page';
	}
}