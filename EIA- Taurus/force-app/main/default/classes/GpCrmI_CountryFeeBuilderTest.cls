@isTest(IsParallel=true)
public class GpCrmI_CountryFeeBuilderTest {
	@IsTest
	static void shouldWriteCountryFeesIntoCrmIntegrationDto() {
		// given
		Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('France', 'EUR');
		Country_Specific_Fee__c fee = TestDataFactory.createRandomCountryFee(country);
		List<Country_Specific_Fee__c> countrySpecificFees = new List<Country_Specific_Fee__c>();
		countrySpecificFees.add(fee);
		Country_Price__c countryPrice = TestDataFactory.createRandomCountryPrice(fee);
		System.Assert(countryPrice.Id != null, 'country price was not saved');

		// when
		CrmIntegrationDto__c dto = GpCrmI_CountryFeeBuilder.writeCountryFeesIntoCrmIntegrationDto(
			countrySpecificFees,
			'fr',
			country.Id,
			'test'
		);

		// then
		System.assert(dto != null);
	}
}