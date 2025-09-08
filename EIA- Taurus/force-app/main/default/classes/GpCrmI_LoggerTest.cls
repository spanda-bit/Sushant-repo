/**
 * Created by Andres Canavesi on 2024/03/18
 */
@IsTest(IsParallel=true)
public with sharing class GpCrmI_LoggerTest {
	@TestSetup
	static void setUp() {
	}

	@IsTest
	public static void shouldLogWarning() {
		// given
		String message = 'test warning message';

		// when
		GpCrmI_Logger.warning(message, 'Account', 'test');

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		System.assertEquals(logs.get(0).Log__c, message);
		System.assertEquals(logs.get(0).Level__c, 'WARNING');
	}

	@IsTest
	public static void shouldLoginfo() {
		// given
		String message = 'test info message';

		// when
		GpCrmI_Logger.info(message, 'Account', 'test');

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		System.assertEquals(logs.get(0).Log__c, message);
		System.assertEquals(logs.get(0).Level__c, 'INFO');
	}

	@IsTest
	public static void shouldLoginfoWithDoInsert() {
		// given
		String message = 'test info message';

		// when
		GpCrmI_Logger.info(message, 'Account', 'test', true);

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		System.assertEquals(logs.get(0).Log__c, message);
		System.assertEquals(logs.get(0).Level__c, 'INFO');
	}

	@IsTest
	public static void shouldLogError() {
		// given
		String message = 'test error message';

		// when
		GpCrmI_Logger.error(message, 'Account', 'test');

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		System.assertEquals(logs.get(0).Log__c, message);
		System.assertEquals(logs.get(0).Level__c, 'ERROR');
	}

	@IsTest
	public static void shouldLogErrorWithObjectIdAccount() {
		// given
		String message = 'test error message';
		String objectName = 'Account';
		String processName = 'my process name';
		Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Core', true);

		// when
		GpCrmI_Logger.error(message, objectName, processName, acc.Id, true);

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c, Account__c, ObjectId__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		GpCrmI_Log__c log = logs.get(0);
		System.assertEquals(log.Log__c, message);
		System.assertEquals(log.Level__c, 'ERROR');
		System.assertEquals(acc.Id, log.ObjectId__c, 'ObjectId__c was not assigned to the log');
		System.assertEquals(acc.Id, log.Account__c, 'Account was not assigned to the log');
	}

	@IsTest
	public static void shouldLogErrorWithInsertFalse() {
		// given
		String message = 'test error message';

		// when
		GpCrmI_Logger.error(message, 'Account', 'test', false);

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assertEquals(0, logs.size(), 'a log was generated and it should not');
	}

	@IsTest
	public static void shouldLogDatabaseResults() {
		// given
		String message = 'test error message';
		Database.SaveResult record = (Database.SaveResult) JSON.deserialize(
			'{"success":false,"errors":[{"message":"' + message + '","statusCode":"DUPLICATES_DETECTED"}]}',
			Database.SaveResult.class
		);
		List<Database.SaveResult> records = new List<Database.SaveResult>{ record };

		// when
		GpCrmI_Logger.saveLogs(records, 'Account', 'test');

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		System.assert(logs.get(0).Log__c.contains(message));
		System.assertEquals(logs.get(0).Level__c, 'ERROR');
	}

	@IsTest
	public static void shouldLogDatabaseResultsWithDeletion() {
		// given
		String message = 'test error message on deletion';
		Database.DeleteResult record = (Database.DeleteResult) JSON.deserialize(
			'{"success":false,"errors":[{"message":"' + message + '","statusCode":"DELETION_ERROR"}]}',
			Database.DeleteResult.class
		);
		List<Database.DeleteResult> records = new List<Database.DeleteResult>{ record };

		// when
		GpCrmI_Logger.saveLogs(records, 'Account', 'test');

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Log__c, Level__c FROM GpCrmI_Log__c];
		System.assert(logs.size() > 0);
		System.assert(logs.get(0).Log__c.contains(message));
		System.assertEquals(logs.get(0).Level__c, 'ERROR');
	}

	@IsTest
	static void testInfoEvent() {
		// given
		String message = 'info_' + GpCrmI_FakeDataGenerator.getRandomString(12);

		// when
		Test.startTest();
		GpCrmI_Logger.infoEvent(message, 'Account', null, 'process_test_info');
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id FROM GpCrmI_Log__c WHERE Level__c = 'INFO' AND Summary__c = :message];
		Assert.areEqual(1, logs.size());
	}

	@IsTest
	static void testErrorEvent() {
		// given
		String message = 'error_' + GpCrmI_FakeDataGenerator.getRandomString(12);

		// when
		Test.startTest();
		GpCrmI_Logger.errorEvent(message, 'Account', null, 'process_test_error');
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id FROM GpCrmI_Log__c WHERE Level__c = 'ERROR' AND Summary__c = :message];
		Assert.areEqual(1, logs.size());
	}

	@IsTest
	static void testWarninigEvent() {
		// given
		String message = 'warning_' + GpCrmI_FakeDataGenerator.getRandomString(12);

		// when
		Test.startTest();
		GpCrmI_Logger.warningEvent(message, 'Account', null, 'process_test_warning');
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id FROM GpCrmI_Log__c WHERE Level__c = 'WARNING' AND Summary__c = :message];
		Assert.areEqual(1, logs.size());
	}
}