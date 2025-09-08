@IsTest(IsParallel=true)
public class GpCrmI_CountryExpansionListenerTest {
	@IsTest
	public static void shouldLogPlatformEvent() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		CPQ_Revamp__e event = new CPQ_Revamp__e(Account_Id__c = acc.Id);

		// when
		Test.startTest();
		Database.SaveResult result = EventBus.publish(event);
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [
			SELECT Id, ObjectName__c, ProcessName__c, Summary__c
			FROM GpCrmI_Log__c
			WHERE ObjectId__c = :acc.Id
		];
		Assert.isTrue(logs.size() == 1, 'No logs generated');
		GpCrmI_Log__c log = logs.get(0);
		Assert.areEqual('CPQ_Revamp__e', log.ObjectName__c);
	}
}