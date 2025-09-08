@isTest(IsParallel=true)
public class ZendeskUserTest {
	@isTest
	static void zendeskUserTest() {
		ZendeskUser user = new ZendeskUser();
		user.email = 'email';
		user.id = 1;
	}
}