@isTest(IsParallel=true)
public class ZendeskUserSegmentAPITest {
	private static ZendeskUserSegmentAPI zendeskUserSegmentAPI = new ZendeskUserSegmentAPI(null, null);

	public ZendeskUserSegmentAPITest() {
	}

	@isTest
	static void getUserSegmentsOk() {
		ZendeskUserSegment userSegment = new ZendeskUserSegment();
		userSegment.name = 'Test User Segment';
		userSegment.id = 1111;
		List<ZendeskUserSegment> userSegments = new List<ZendeskUserSegment>{ userSegment };
		GetUserSegmentsResponse response = new GetUserSegmentsResponse();
		response.user_segments = userSegments;

		HttpMockFactory mock = new HttpMockFactory(200, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		List<ZendeskUserSegment> responseUserSegment;
		Test.startTest();
		responseUserSegment = zendeskUserSegmentAPI.getUserSegments();
		Test.stopTest();

		system.assertNotEquals(null, responseUserSegment);
		system.assertEquals('Test User Segment', responseUserSegment[0].name);
		system.assertEquals(1111, responseUserSegment[0].id);
	}

	@isTest
	static void getUserSegmentsFail() {
		ZendeskUserSegment userSegment = new ZendeskUserSegment();
		userSegment.name = 'Test User Segment';
		userSegment.id = 1111;
		List<ZendeskUserSegment> userSegments = new List<ZendeskUserSegment>{ userSegment };
		GetUserSegmentsResponse response = new GetUserSegmentsResponse();
		response.user_segments = userSegments;

		HttpMockFactory mock = new HttpMockFactory(400, 'OK', JSON.serialize(response), new Map<String, String>());

		Test.setMock(HttpCalloutMock.class, mock);

		List<ZendeskUserSegment> responseUserSegment;
		Test.startTest();
		responseUserSegment = zendeskUserSegmentAPI.getUserSegments();
		Test.stopTest();

		system.assertEquals(null, responseUserSegment);
	}
}