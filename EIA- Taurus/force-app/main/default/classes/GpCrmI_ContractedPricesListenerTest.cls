@IsTest(IsParallel=true)
public class GpCrmI_ContractedPricesListenerTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
	}

	@IsTest
	static void shouldCallTheSyncUpManually() {
		// given
		Account acc = [SELECT Id, GPP_Client_Id__c FROM Account LIMIT 1];
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPrice(acc.Id, Date.today(), true);
		List<Id> records = new List<Id>();
		records.add(contractedPrice.Id);

		// when
		Test.startTest();
		GpCrmI_ContractedPricesListener.syncUp(records);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assert(dtos.size() > 0, 'Error calling the sync up');
	}

	@isTest
	static void shouldSyncUpMeridianCoreOnCreation() {
		// given
		Account acc = [SELECT Id, GPP_Client_Id__c FROM Account LIMIT 1];

		// when
		// a contracted price is created, there's a listener that triggers the sycn up (dto generation)
		Test.startTest();
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPrice(acc.Id, Date.today(), true);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assertEquals(
			1,
			dtos.size(),
			'Error on sync up dtos generation as part of the contracted price update. Make sure the Flow is active'
		);
		System.assertEquals(acc.Id, dtos.get(0).AccountId__c);
	}

	@isTest
	static void shouldSyncUpMeridianPrimeoncreation() {
		// given
		Account acc = [SELECT Id, GPP_Client_Id__c FROM Account LIMIT 1];

		// when
		Test.startTest();
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPriceWithTiers(acc.Id);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assertEquals(
			dtos.size(),
			1,
			'Error on sync up dtos generation as part of the contracted price update. Make sure the Flow is active'
		);
		System.assertEquals(dtos.get(0).AccountId__c, acc.Id);
	}

	@isTest
	static void shouldCreateTwoDtosWhenSingleContractedPriceIsUpdated() {
		// given
		Account acc = [SELECT Id, GPP_Client_Id__c FROM Account LIMIT 1];

		// when
		Test.startTest();
		SBQQ__ContractedPrice__c initialContractedPrice = TestDataFactory.createRandomContractedPrice(
			acc.Id,
			Date.parse('08/25/2023'),
			true
		);

		// to update a contracted price a new one is created.
		SBQQ__ContractedPrice__c newContractedPrice = TestDataFactory.createRandomContractedPrice(
			acc.Id,
			Date.parse('12/01/2023'),
			true
		);
		Test.stopTest();

		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assert(dtos.size() > 0, 'Make sure the Flow is active');
		System.assert(dtos.size() > 1, 'Error on sync up dtos generation as part of the contracted price update.');
	}
}