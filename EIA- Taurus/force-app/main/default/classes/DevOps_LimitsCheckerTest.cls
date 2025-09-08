@isTest(IsParallel=false)
public class DevOps_LimitsCheckerTest {
	public class MockHttpResponseGenerator implements HttpCalloutMock {
		public HTTPResponse respond(HTTPRequest req) {
			JSONGenerator gen = JSON.createGenerator(false);
			gen.writeStartObject();

			gen.writeFieldName('DailyDeliveredPlatformEvents');
			gen.writeStartObject();
			gen.writeNumberField('Max', 1000);
			gen.writeNumberField('Remaining', 100);
			gen.writeEndObject();

			gen.writeFieldName('DataStorageMB');
			gen.writeStartObject();
			gen.writeNumberField('Max', 2000);
			gen.writeNumberField('Remaining', 400);
			gen.writeEndObject();

			// PermissionSets note has a nested node
			gen.writeFieldName('PermissionSets');
			gen.writeStartObject();
			gen.writeNumberField('Max', 30);
			gen.writeNumberField('Remaining', 3);
			gen.writeFieldName('CreateCustom');
			gen.writeStartObject();
			gen.writeNumberField('Max', 40);
			gen.writeNumberField('Remaining', 4);
			gen.writeEndObject();
			gen.writeEndObject();

			gen.writeEndObject();
			String response = gen.getAsString();

			HttpResponse res = new HttpResponse();
			res.setHeader('Content-Type', 'application/json');
			res.setBody(response);
			res.setStatusCode(200);
			return res;
		}
	}

	@TestSetup
	static void setup() {
		DateTime lastNotification = Datetime.newInstance(2024, 1, 1);
		DevOps_LimitsCheckerSetting__c setting1 = new DevOps_LimitsCheckerSetting__c();
		setting1.Name = 'DailyDeliveredPlatformEvents';
		setting1.Enable_Notification__c = true;
		setting1.Threshold__c = 90;
		setting1.Last_Notification__c = lastNotification;
		insert setting1;

		DevOps_LimitsCheckerSetting__c setting2 = new DevOps_LimitsCheckerSetting__c();
		setting2.Name = 'DataStorageMB';
		setting2.Enable_Notification__c = true;
		setting2.Threshold__c = 95;
		setting2.Last_Notification__c = lastNotification;
		insert setting2;
	}

	@isTest
	static void shouldSchedule() {
		DevOps_LimitsChecker.schedule('limit checker job ' + GpCrmI_FakeDataGenerator.getRandomString(5));
	}

	@isTest
	static void shouldProcess() {
		// given
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

		// when
		Test.startTest();
		DevOps_LimitsChecker.process();
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Summary__c, Level__c FROM GpCrmI_Log__c];
		Assert.areEqual(2, logs.size(), 'wrong number of logs generated');

		DevOps_LimitsCheckerSetting__c setting1 = [
			SELECT Id, Last_Notification__c, Remaining_Percentage__c, Remaining_Percentage_Last_Update__c
			FROM DevOps_LimitsCheckerSetting__c
			WHERE Name = 'DailyDeliveredPlatformEvents'
			LIMIT 1
		];

		Assert.areEqual(
			setting1.Last_Notification__c.year(),
			DateTime.now().year(),
			'[DailyDeliveredPlatformEvents] the last notification date was not updated (year) ' +
			setting1.Last_Notification__c
		);
		Assert.areEqual(
			setting1.Last_Notification__c.month(),
			DateTime.now().month(),
			'[DailyDeliveredPlatformEvents] the last notification date was not updated (month) ' +
			setting1.Last_Notification__c
		);
		Assert.areEqual(
			setting1.Last_Notification__c.day(),
			DateTime.now().day(),
			'[DailyDeliveredPlatformEvents] the last notification date was not updated (day)' +
			setting1.Last_Notification__c
		);

		Assert.isNotNull(setting1.Remaining_Percentage__c);
		Assert.isNotNull(setting1.Remaining_Percentage_Last_Update__c);

		DevOps_LimitsCheckerSetting__c setting2 = [
			SELECT Id, Last_Notification__c, Remaining_Percentage__c, Remaining_Percentage_Last_Update__c
			FROM DevOps_LimitsCheckerSetting__c
			WHERE Name = 'DataStorageMB'
			LIMIT 1
		];

		Assert.areEqual(
			setting2.Last_Notification__c.year(),
			DateTime.now().year(),
			'[DataStorageMB] the last notification date was not updated (year) ' + setting2.Last_Notification__c
		);
		Assert.areEqual(
			setting2.Last_Notification__c.month(),
			DateTime.now().month(),
			'[DataStorageMB] the last notification date was not updated (month) ' + setting2.Last_Notification__c
		);
		Assert.areEqual(
			setting2.Last_Notification__c.day(),
			DateTime.now().day(),
			'[DataStorageMB] the last notification date was not updated (day)' + setting2.Last_Notification__c
		);

		Assert.isNotNull(setting2.Remaining_Percentage__c);
		Assert.isNotNull(setting2.Remaining_Percentage_Last_Update__c);
	}
}