@isTest(IsParallel=false)
public class DevOps_ApexExceptionsCheckerTest {
	@TestSetup
	static void setup() {
	}

	@isTest
	static void shouldSchedule() {
		DevOps_ApexExceptionsChecker.schedule('limit checker job ' + GpCrmI_FakeDataGenerator.getRandomString(5));
	}

	@isTest
	static void shouldProcess() {
		// given

		// when
		Test.startTest();
		DevOps_ApexExceptionsChecker.process();
		Test.stopTest();

		// then
	}

	@isTest
	static void shouldProcessLogContent() {
		// given
		String content = GpCrmI_FakeDataGenerator.getRandomString(20);

		// when
		Test.startTest();
		DevOps_ApexExceptionsChecker.processLogFile(Blob.valueOf(content));
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Summary__c, Level__c FROM GpCrmI_Log__c];
		Assert.isTrue(logs.size() > 0, 'no logs generated');
	}
}