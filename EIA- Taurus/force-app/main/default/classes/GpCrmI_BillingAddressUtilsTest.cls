@IsTest(IsParallel=true)
public class GpCrmI_BillingAddressUtilsTest {
	private static final String[] CURRENCIES = new List<String>{ 'USD', 'AUD', 'CAD', 'GBP', 'EUR', 'SGD', 'OTHER' };

	@testSetup
	static void setUp() {
		Country__c country = new Country__c(Name = 'Brazil', GPP_Friendly_Name__c = 'Brasil', Local_Currency__c = 'USD');
		insert country;
		Province__c province = new Province__c(Name = 'Paraíba', GPP_Friendly_Name__c = 'PB', Country__c = country.Id);
		insert province;
	}

	@isTest
	static void shouldGetBillingPostalCodeFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getBillingPostalCodeFromIsoCode(curr);
			// then
			System.assert(result != null);
		}
	}

	@isTest
	static void shouldGetBillingStreetFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getBillingStreetFromIsoCode(curr);
			// then
			System.assert(result != null);
		}
	}

	// another

	@isTest
	static void shouldGetBillingCityFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getBillingCityFromIsoCode(curr);
			// then
			System.assert(result != null);
		}
	}
	@isTest
	static void shouldGetContractingregionFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getContractingregionFromIsoCode(curr);
			// then
			System.assert(result != null);
		}
	}
	@isTest
	static void shouldGetBillingCountryFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(curr);
			// then
			System.assert(result != null);
		}
	}
	@isTest
	static void shouldGetBillingStateFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode(curr);
			// then
			if (curr == 'GBP' || curr == 'EUR' || curr == 'SGD') {
				System.assert(result == null, 'failed for ' + curr);
			} else {
				System.assert(result != null, 'failed for ' + curr);
			}
		}
	}

	@isTest
	static void shouldGetBillingCountryCodeFromIsoCode() {
		// given
		for (String curr : CURRENCIES) {
			// when
			String result = GpCrmI_BillingAddressUtils.getBillingCountryCodeFromIsoCode(curr);
			// then
			System.assert(result != null);
		}
	}

	//EIA-5003
	@IsTest
	static void shouldGetCountryNameForGPP() {
		String gppName = GpCrmI_BillingAddressUtils.getCountryNameForGPP('Brazil');
		System.assert(gppName == 'Brasil');
	}

	@IsTest
	static void shouldGetCountryNameForGPPWithNull() {
		String gppName = GpCrmI_BillingAddressUtils.getCountryNameForGPP('United');
		System.assertEquals(null, gppName);
	}

	@IsTest
	static void shouldGetDynProvinceNameForGPP() {
		String gppName = GpCrmI_BillingAddressUtils.getDynProvinceNameForGPP('Paraíba');
		System.assert(gppName == 'PB');
	}

	@IsTest
	static void shouldGetDynProvinceNameForGPPWithNull() {
		String gppName = GpCrmI_BillingAddressUtils.getDynProvinceNameForGPP('Pernambuco');
		System.assertEquals(null, gppName);
	}
}