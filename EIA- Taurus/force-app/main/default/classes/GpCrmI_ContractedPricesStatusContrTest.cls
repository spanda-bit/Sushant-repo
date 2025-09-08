@isTest(IsParallel=true)
public class GpCrmI_ContractedPricesStatusContrTest {
	@isTest
	static void shouldCreateSyncUpDtos() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPrice(acc.Id);

		// when
		List<SBQQ__ContractedPrice__c> records = GpCrmI_ContractedPricesStatusController.getContractedPrices(acc.Id);

		// then
		System.assert(records.size() > 0);
	}
}