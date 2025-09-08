@isTest(IsParallel=true)
public class GpCrmI_CountrySpecificFeesStatusCtrlTest {
	private static final String isoCode = 'FR';

	@testSetup
	static void setUp() {
		Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('France', 'EUR');
		Country_Specific_Fee__c fee = TestDataFactory.createRandomCountryFee(country);
	}

	private static Country__c getCountry() {
		return [SELECT Id FROM Country__c WHERE ISO_2_Code__c = :isoCode];
	}

	@IsTest
	static void shouldGetStatuses() {
		// given
		Country__c country = getCountry();

		// when
		List<Country_Specific_Fee__c> records = GpCrmI_CountrySpecificFeesStatusCtrl.getCountrySpecificFees(
			country.Id + ''
		);

		// then
		System.assert(records.size() > 0);
	}

	@IsTest
	static void shouldResyncByIsoCode() {
		// given the data cratedin the setUp method

		// when
		Test.startTest();
		GpCrmI_CountrySpecificFeesStatusCtrl.doReSync(isoCode);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForCountryFeeChanged();
		System.assert(dtos.size() > 0, 'no dtos generated as part of resync country fee changed');
		GpCrmI_TestUtils.assertDtoCountryFee(dtos.get(0));
		GpCrmI_TestUtils.PayloadCountryFee payload = GpCrmI_TestUtils.parsePayloadCountryFee(dtos.get(0).Payload__c);
		System.assertEquals(isoCode, payload.countryIsoCode);
	}

	@IsTest
	static void shouldResyncByFeeId() {
		// given the data created in the setUp method
		Country_Specific_Fee__c fee = [SELECT Id FROM Country_Specific_Fee__c LIMIT 1]; // this is the one created in the setUp method

		// when
		Test.startTest();
		GpCrmI_CountrySpecificFeesStatusCtrl.doReSyncFee(fee.Id);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForCountryFeeChanged();
		System.assert(dtos.size() > 0, 'no dtos generated as part of resync country fee changed');
		GpCrmI_TestUtils.assertDtoCountryFee(dtos.get(0));
		GpCrmI_TestUtils.PayloadCountryFee payload = GpCrmI_TestUtils.parsePayloadCountryFee(dtos.get(0).Payload__c);
		System.assertEquals(isoCode, payload.countryIsoCode);
	}

	@IsTest
	static void shouldResyncAllCountries() {
		// given the data created in the setUp method

		// when
		Test.startTest();
		GpCrmI_CountrySpecificFeesStatusCtrl.doReSyncAllCountries();
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForCountryFeeChanged();
		System.assert(dtos.size() > 0, 'no DTOs created as part of resync all the countries');
	}
}