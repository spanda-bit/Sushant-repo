@isTest(IsParallel=true)
public class GetUserSegmentResponseTest {
	@isTest
	static void testData() {
		GetUserSegmentsResponse item = new GetUserSegmentsResponse();
		item.count = 1;
		item.next_page = 'next_page';
		item.previous_page = 'previous_page';
		item.user_segments = new List<ZendeskUserSegment>{ new ZendeskUserSegment() };
	}
}