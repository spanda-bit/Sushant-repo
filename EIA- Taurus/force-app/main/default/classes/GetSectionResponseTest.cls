@isTest(IsParallel=true)
public class GetSectionResponseTest {
	@isTest
	static void testData() {
		GetSectionResponse item = new GetSectionResponse();
		item.section = new ZendeskSection();
	}
}