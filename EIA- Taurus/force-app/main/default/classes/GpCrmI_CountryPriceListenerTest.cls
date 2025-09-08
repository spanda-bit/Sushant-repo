@isTest(IsParallel=true)
public class GpCrmI_CountryPriceListenerTest {
	@testSetup
	static void setUp() {
		//
	}

	@isTest
	static void shouldCallListener() {
		// given
		List<Id> records = new List<Id>();
		records.add('a1EDy000003FPYeMAO');
		// when
		GpCrmI_CountryPriceListener.send(records);
		// then
		// nothing
	}

	@isTest
	static void shouldListenToCreation() {
		// given
		Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('Ireland', 'EUR');
		Country_Specific_Fee__c fee = TestDataFactory.createRandomCountryFee(country);

		// when
		Test.startTest();
		Country_Price__c price = TestDataFactory.createRandomCountryPrice(fee);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForCountryFeeChanged();
		System.assert(dtos.size() > 0, 'no sync up dtos generated');
		GpCrmI_TestUtils.assertDtoCountryFee(dtos);
	}
}