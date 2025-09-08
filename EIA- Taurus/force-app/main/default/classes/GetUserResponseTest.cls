@isTest(IsParallel=true)
public class GetUserResponseTest {
	@isTest
	static void testData() {
		GetUserResponse item = new GetUserResponse();
		item.count = 1;
		item.next_page = 1;
		item.previous_page = 1;
		item.users = new List<ZendeskUser>{ new ZendeskUser() };
	}
}