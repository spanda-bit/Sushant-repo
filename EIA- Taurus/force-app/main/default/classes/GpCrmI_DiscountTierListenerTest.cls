@IsTest(IsParallel=true)
public class GpCrmI_DiscountTierListenerTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Product2 product = TestDataFactory.createManagementFeeProduct(false);
	}

	@isTest
	static void shouldListenToCreationOfDiscountTier() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		Product2 product = TestDataFactory.createManagementFeeProduct(true);
		SBQQ__DiscountSchedule__c discountSchedule = TestDataFactory.createRandomDiscountSchedule(product);
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPriceWithMeridianPrime(
			acc.Id,
			product,
			discountSchedule
		);
		Integer dtosProducedDuringSetup = 1;

		// when
		Test.startTest();
		SBQQ__DiscountTier__c discountTier = TestDataFactory.createRandomTier(discountSchedule);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assert(dtos.size() > 0, 'Make sure the flow is active');
	}

	@isTest
	static void shouldListenToUpdatesInDiscountTier() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		Product2 product = TestDataFactory.createManagementFeeProduct(true);
		SBQQ__DiscountSchedule__c discountSchedule = TestDataFactory.createRandomDiscountSchedule(product);
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPriceWithMeridianPrime(
			acc.Id,
			product,
			discountSchedule
		);
		SBQQ__DiscountTier__c discountTier = TestDataFactory.createRandomTier(discountSchedule);
		Integer dtosProducedDuringSetup = 2;

		// when
		Test.startTest();
		discountTier.SBQQ__DiscountAmount__c = 20;
		discountTier.SBQQ__UpperBound__c = null;
		update discountTier;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assertEquals(
			dtosProducedDuringSetup + 1,
			dtos.size(),
			'Error on sync up dtos generation as part of the contracted price update. Make sure the Flow is active'
		);
		List<GpCrmI_TestUtils.ContractedPrices> contractedPrices = GpCrmI_TestUtils.parseContractedPrice(
			dtos.get(1).Payload__c
		);
		GpCrmI_TestUtils.DiscountScheduleTier tier = contractedPrices.get(0).tiers.get(0);
		System.assertEquals(discountTier.SBQQ__Number__c, tier.tier);
		System.assertEquals(discountTier.SBQQ__LowerBound__c, tier.lowerProfessionalCount);
		System.assertEquals(discountTier.SBQQ__UpperBound__c, tier.upperProfessionalCount);
		System.assertEquals(discountSchedule.USD_List_Price__c - discountTier.SBQQ__DiscountAmount__c, tier.amount);
		System.assertEquals(null, tier.upperProfessionalCountPricingEngine);
	}

	@isTest
	static void shouldNotReactToCreationOfDiscountTierWhenAccountIsNotSynchronized() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1 FOR UPDATE];
		acc.GPP_Client_Id__c = null;
		update acc;

		Product2 product = TestDataFactory.createManagementFeeProduct(true);
		SBQQ__DiscountSchedule__c discountSchedule = TestDataFactory.createRandomDiscountSchedule(product);
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPriceWithMeridianPrime(
			acc.Id,
			product,
			discountSchedule
		);
		Integer dtosProducedDuringSetup = 0;

		// when
		Test.startTest();
		SBQQ__DiscountTier__c discountTier = TestDataFactory.createRandomTier(discountSchedule);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assertEquals(
			dtosProducedDuringSetup,
			dtos.size(),
			'Error on sync up dtos generation as part of the contracted price update. Make sure the Flow is active'
		);
	}

	@isTest
	static void shouldCreateDiscountTier() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		Product2 product = TestDataFactory.createManagementFeeProduct(true);
		SBQQ__DiscountSchedule__c discountSchedule = TestDataFactory.createRandomDiscountSchedule(product);
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPriceWithMeridianPrime(
			acc.Id,
			product,
			discountSchedule
		);
		Integer dtosProducedDuringSetup = 2;

		// when
		Test.startTest();
		SBQQ__DiscountTier__c discountTier = TestDataFactory.createRandomTier(discountSchedule);
		List<Id> ids = new List<Id>();
		ids.add(discountTier.id);
		// Flows in prod are configured to be deployed as deactivated so to cover the code we have to also make
		// direct code to the apex-related classes
		GpCrmI_DiscountTierListener.syncUp(ids);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assert(
			dtos.size() > 0,
			'Error on sync up dtos generation as part of the contracted price update. Make sure the Flow is active'
		);
	}
}