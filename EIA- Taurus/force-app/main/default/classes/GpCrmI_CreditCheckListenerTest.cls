@isTest(IsParallel=false)
public class GpCrmI_CreditCheckListenerTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount(
			'Test Account ' + GpCrmI_FakeDataGenerator.getRandomString(8),
			'USD',
			'Meridian Core',
			true
		);
	}

	@isTest
	static void shouldCreateSyncUpDtosListener() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
		List<Id> ids = new List<Id>();
		ids.add(opp.Id);

		// when
		Test.startTest();
		GpCrmI_CreditCheckListener.syncUp(ids);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForCreditCheck();
		System.assert(dtos.size() > 0, 'no sync up dtos generated');
		GpCrmI_TestUtils.assertDtoCreditCheck(dtos);
	}
}