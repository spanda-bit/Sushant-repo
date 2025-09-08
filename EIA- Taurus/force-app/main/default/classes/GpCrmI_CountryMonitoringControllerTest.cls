@isTest(IsParallel=true)
public class GpCrmI_CountryMonitoringControllerTest {
	@testSetup
	static void setUp() {
		createOneCountryCrmIntegrationDto();
	}

	@isTest
	static void shouldGetDtos() {
		List<CrmIntegrationDto__c> dtos = GpCrmI_CountryMonitoringController.getDtos('abc');

		System.assert(dtos.size() == 1, 'no sync up dtos generated');
	}

	@isTest
	static void shouldNotGetDtosById() {
		List<CrmIntegrationDto__c> dtos = GpCrmI_CountryMonitoringController.getDtos('bcd');

		System.assert(dtos.size() == 0, 'found dto by wrong country id name! Expected result: no dtos found');
	}

	public static void createOneCountryCrmIntegrationDto() {
		CrmIntegrationDto__c dto = new CrmIntegrationDto__c(
			CountryId__c = 'abc',
			PayloadType__c = 'countryFeeChanged',
			Payload__c = 'indifferent'
		);
		insert dto;
	}
}