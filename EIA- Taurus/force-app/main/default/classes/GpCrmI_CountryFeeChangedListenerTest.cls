@isTest(IsParallel=true)
public class GpCrmI_CountryFeeChangedListenerTest {
	@isTest
	static void shouldCreateSyncUpDtos() {
		// given && when (creating a fee already triggers this method)
		Test.startTest();
		Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('Mexico', 'USD');
		Country_Specific_Fee__c fee = TestDataFactory.createRandomCountryFee(country);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosByPayloadType('countryFeeChanged');
		System.assert(dtos.size() == 1, 'no sync up dtos generated');
	}

	@isTest
	static void shouldCreateOneDtoInCaseOfSameCountryFees() {
		// given && when (creating a fee already triggers this method)
		Test.startTest();
		Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('France', 'EUR');
		Id franceId = country.Id;

		List<Country_Specific_Fee__c> twoFees = new List<Country_Specific_Fee__c>{
			TestDataFactory.createRandomCountryFeeWithoutInserting(franceId),
			TestDataFactory.createRandomCountryFeeWithoutInserting(franceId)
		};

		//when (already triggers the listener)
		insert twoFees;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosByPayloadType('countryFeeChanged');
		System.assertEquals(1, dtos.size(), 'wrong number of generated dtos');
	}

	@isTest
	static void shouldCreateTwoDtosInCaseOfFeesFromTwoDifferentCountries() {
		// given
		Test.startTest();
		Country__c france = TestDataFactory.createCountryByCurrencyIsoCode('France', 'EUR');
		Id franceId = france.Id;

		Country__c mexico = TestDataFactory.createCountryByCurrencyIsoCode('Mexico', 'USD');
		Id mexicoId = mexico.Id;

		List<Country_Specific_Fee__c> threeFees = new List<Country_Specific_Fee__c>{
			TestDataFactory.createRandomCountryFeeWithoutInserting(franceId),
			TestDataFactory.createRandomCountryFeeWithoutInserting(mexicoId),
			TestDataFactory.createRandomCountryFeeWithoutInserting(franceId)
		};

		//when (already triggers the listener)
		insert threeFees;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosByPayloadType('countryFeeChanged');
		System.assertEquals(2, dtos.size(), 'wrong number of generated dtos');
	}

	@isTest
	static void shouldNotSendAnyDtoIfNoChange() {
		// given
		Test.startTest();
		GpCrmI_CountryFeeChangedListener.send(new List<Id>());
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosByPayloadType('countryFeeChanged');
		System.assertEquals(0, dtos.size(), 'dtos should not be generated');
	}
}