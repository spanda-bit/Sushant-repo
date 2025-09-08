@IsTest(IsParallel=true)
public class GpCrmI_ContractedPriceHelperTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		SBQQ__ContractedPrice__c price = TestDataFactory.createRandomContractedPriceWithTiers(acc.Id);
	}

	private static SBQQ__ContractedPrice__c getContractedPrice() {
		return [
			SELECT
				Id,
				SBQQ__Account__c,
				SBQQ__EffectiveDate__c,
				CreatedDate,
				SBQQ__Account__r.GPP_Client_Id__c,
				Pricing_Engine_Expiry_Date__c,
				Discontinued__c,
				GP_Country__c,
				Percentage_Price_operational__c,
				SBQQ__Price__c,
				SBQQ__DiscountSchedule__c,
				Product_custom__c,
				Product_Code__c,
				CurrencyIsoCode,
				GPP_Last_Pricing_Sync_Up_Date__c,
				GPP_Last_Pricing_Sync_Up_Error_Message__c,
				Markup__c
			FROM SBQQ__ContractedPrice__c
			LIMIT 1
		];
	}

	@IsTest
	static void shouldGenerateCrmDtos() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];

		SBQQ__ContractedPrice__c price = getContractedPrice();

		List<SBQQ__ContractedPrice__c> records = new List<SBQQ__ContractedPrice__c>();
		records.add(price);

		// when
		List<CrmIntegrationDto__c> dtos = GpCrmI_ContractedPriceHelper.generateCrmDto(records);

		// then
		System.assert(dtos.size() > 0, 'no dtos generated from contracted prices records');
	}

	@isTest
	static void shouldGetContractedPricesByAccountId() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];

		// when
		List<SBQQ__ContractedPrice__c> records = GpCrmI_ContractedPriceHelper.getContractedPricesByAccountId(acc.Id);

		// then
		// TODO System.assert(records.size() > 0, 'no contracted price records by account ud');
	}

	@isTest
	static void shouldCreateContractedPriceDtoByAccountId() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];

		// when
		GpCrmI_ContractedPriceHelper.createContractedPriceDtoByAccountId(acc.Id);

		// then
		// TODO
	}

	//

	@isTest
	static void shouldAddDiscountScheduleInfo() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		SBQQ__ContractedPrice__c price = getContractedPrice();

		// when
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		GpCrmI_ContractedPriceHelper.addDiscountScheduleInfo(price, gen);
		gen.writeEndObject();

		// then
		System.assert(gen.getAsString() != null);
	}

	@isTest
	static void shouldAddDiscountTierToJSON() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		SBQQ__ContractedPrice__c price = getContractedPrice();
		Product2 product = TestDataFactory.createManagementFeeProduct();
		SBQQ__DiscountSchedule__c discount = TestDataFactory.createRandomDiscountSchedule(product);
		SBQQ__DiscountTier__c tier1 = TestDataFactory.createRandomTier(discount);
		JSONGenerator gen = JSON.createGenerator(false);

		// when
		GpCrmI_ContractedPriceHelper.addDiscountTierToJSON(tier1, gen);

		// then
		System.assert(gen.getAsString() != null);
	}

	@isTest
	static void shouldAddContractedPriceToJSON() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		SBQQ__ContractedPrice__c price = getContractedPrice();
		JSONGenerator gen = JSON.createGenerator(false);

		// when
		GpCrmI_ContractedPriceHelper.addContractedPriceToJSON(price, gen);

		// then
		System.assert(gen.getAsString() != null);
	}

	@isTest
	static void percentageShouldTakePrecedenceOverPrice() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		SBQQ__ContractedPrice__c price = getContractedPrice();
		// set both price and percentage
		price.Percentage_Price_operational__c = 10;
		price.SBQQ__Price__c = 20;
		JSONGenerator gen = JSON.createGenerator(false);

		// when
		GpCrmI_ContractedPriceHelper.addContractedPriceToJSON(price, gen);

		// then
		Map<String, Object> contractedPriceDto = (Map<String, Object>) JSON.deserializeUntyped(gen.getAsString());
		System.assertEquals(contractedPriceDto.get('id'), price.Id);
		System.assertEquals(contractedPriceDto.get('percentage'), 10);
		System.assertEquals(contractedPriceDto.get('price'), null); // no price in JSON
	}

	@isTest
	static void percentageShouldTakePrecedenceOverPriceIfBothAreZero() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];
		SBQQ__ContractedPrice__c price = getContractedPrice();
		// set both price and percentage
		price.Percentage_Price_operational__c = 0;
		price.SBQQ__Price__c = 0;
		JSONGenerator gen = JSON.createGenerator(false);

		// when
		GpCrmI_ContractedPriceHelper.addContractedPriceToJSON(price, gen);

		// then
		Map<String, Object> contractedPriceDto = (Map<String, Object>) JSON.deserializeUntyped(gen.getAsString());
		System.assertEquals(contractedPriceDto.get('id'), price.Id);
		System.assertEquals(contractedPriceDto.get('percentage'), 0);
		System.assertEquals(contractedPriceDto.get('price'), null); // no price in JSON
	}

	/*@IsTest 
    static void shouldUpdatedNotSupportedRecords() {
        // given
        Account acc = [SELECT Id FROM Account LIMIT 1];
        SBQQ__ContractedPrice__c price = getContractedPrice();
        List<Id> ids = new List<Id>();
        ids.add(price.Id);
        
        // when
        GpCrmI_ContractedPriceHelper.updatedNotSupportedRecords(ids);
        
        // then
        SBQQ__ContractedPrice__c price2 = getContractedPrice();
        System.assert(price.GPP_Last_Pricing_Sync_Up_Date__c == null);
        System.assert(price.GPP_Last_Pricing_Sync_Up_Error_Message__c == null);
    }*/
}