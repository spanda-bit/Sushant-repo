@IsTest(IsParallel=true)
public class GpCrmI_UtilsTest {
	private static final Id TEST_ACCOUNT_ID = '001U700000CCMtxIAH';

	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
	}

	@isTest
	static void getIsoCodeByCountryName() {
		// given
		String countryName = 'Poland';

		// when
		String isoCode = GpCrmI_Utils.getIsoCodeByCountryName(countryName);

		// then
		System.assertEquals('PL', isoCode);
	}

	@isTest
	static void getIsoCodeByCountryNameNull() {
		// given
		String countryName = null;

		// when
		String isoCode = GpCrmI_Utils.getIsoCodeByCountryName(countryName);

		// then
		System.assertEquals(null, isoCode);
	}

	@isTest
	static void testGetCountryNameByMsaName() {
		// given
		Map<String, String> names = new Map<String, String>();
		names.put('MSA', 'United States');
		names.put('MSA - Ireland', 'Ireland');
		names.put('MSA - Singapore', 'Singapore');
		names.put('random', 'Unknown');
		for (String key : names.keySet()) {
			// when
			String value = names.get(key);
			String country = GpCrmI_Utils.getCountryNameByMsaName(key);
			// then
			System.assertEquals(value, country);
		}
	}

	@isTest
	static void testGetIsoCodeByCountryNameInvalid() {
		// given
		String country = 'invalid country';
		// when
		String isoCode = GpCrmI_Utils.getIsoCodeByCountryName(country);
		// then
		System.assert(isoCode == null);
	}

	@isTest
	static void testGetIsoCodeByCountryNameNull() {
		// given
		String country = null;
		// when
		String isoCode = GpCrmI_Utils.getIsoCodeByCountryName(country);
		// then
		System.assert(isoCode == null);
	}

	@isTest
	static void testValidDocuSignEnvelopeId() {
		// given
		String envelopeId = '12345678-1234-1234-1234-123456789101';
		// when
		Boolean envelopeIsValid = GpCrmI_Utils.isValidDocuSignEnvelopeId(envelopeId);
		// then
		System.assert(envelopeIsValid == true);
	}

	@isTest
	static void testInvalidDocuSignEnvelopeId() {
		// given
		String envelopeId = '12asdasd101-asdsad-aaaa-a';
		// when
		Boolean envelopeIsValid = GpCrmI_Utils.isValidDocuSignEnvelopeId(envelopeId);
		// then
		System.assert(envelopeIsValid == false);
	}

	@isTest
	static void testEmptyDocuSignEnvelopeId() {
		// given
		String envelopeId = '';
		// when
		Boolean envelopeIsValid = GpCrmI_Utils.isValidDocuSignEnvelopeId(envelopeId);
		// then
		System.assert(envelopeIsValid == false);
	}

	@isTest
	static void testNullDocuSignEnvelopeId() {
		// given
		String envelopeId = null;
		// when
		Boolean envelopeIsValid = GpCrmI_Utils.isValidDocuSignEnvelopeId(envelopeId);
		// then
		System.assert(envelopeIsValid == false);
	}

	@isTest
	static void testUpperCaseDocuSignEnvelopeIdShouldBeValid() {
		// given
		String envelopeId = '83625D9D-AE60-415B-ADB8-20DAC208DAB5';
		// when
		Boolean envelopeIsValid = GpCrmI_Utils.isValidDocuSignEnvelopeId(envelopeId);
		// then
		System.assertEquals(true, envelopeIsValid);
	}

	@isTest
	static void testGetMAContractCountryForUSA() {
		// given
		String entityCountry = 'USA';
		// when
		String result = GpCrmI_Utils.getMAContractCountry(entityCountry);
		// then
		System.assertEquals('MSA', result);
	}

	@isTest
	static void testGetMAContractCountryForIreland() {
		// given
		String entityCountry = 'Ireland';
		// when
		String result = GpCrmI_Utils.getMAContractCountry(entityCountry);
		// then
		System.assertEquals('MSA - Ireland', result);
	}

	@isTest
	static void testGetMAContractCountryForSingapore() {
		// given
		String entityCountry = 'Singapore';
		// when
		String result = GpCrmI_Utils.getMAContractCountry(entityCountry);
		// then
		System.assertEquals('MSA - Singapore', result);
	}

	@isTest
	static void testGetMAContractCountryForNull() {
		// given
		String entityCountry = null;
		// when
		try {
			GpCrmI_Utils.getMAContractCountry(entityCountry);
			System.assert(false, 'It should throw an error for null entity country');
		} catch (Exception e) {
			// then
			System.assertEquals('Null entity country', e.getMessage());
		}
	}

	@isTest
	static void testGetMAContractCountryForInvalid() {
		// given
		String entityCountry = 'ABC';
		// when
		try {
			GpCrmI_Utils.getMAContractCountry(entityCountry);
			System.assert(false, 'It should throw an error for invalid entity country');
		} catch (Exception e) {
			// then
			System.assertEquals('Unsupported entity country ' + entityCountry, e.getMessage());
		}
	}

	@isTest
	static void testInstanciateDesPlatformEvent() {
		GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent('abc');
		System.assert(event != null);
		GpCrmI_TestUtils.createDesPlatformEvent(event);
		Lead lead = GpCrmI_TestUtils.createRandomLead();
		System.assert(lead != null);
	}

	@IsTest
	static void testGetGPLegalEntityFromIsoCode() {
		String value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('USD');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('AUD');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('CAD');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('GBP');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('EUR');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('SGD');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('ANY');
		System.assert(value != null);
		value = GpCrmI_Utils.getGPLegalEntityFromIsoCode('USD');
		System.assert(value != null);
	}

	@isTest
	static void testCrmDtos() {
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForOpportunity();
		System.assert(dtos != null);
		dtos = GpCrmI_TestUtils.getDtosForLead();
		System.assert(dtos != null);
		dtos = GpCrmI_TestUtils.getDtosForInsertedLead();
		System.assert(dtos != null);
		dtos = GpCrmI_TestUtils.getDtosForContractedPrice();
		System.assert(dtos != null);
		dtos = GpCrmI_TestUtils.getDtosForAccount();
		System.assert(dtos != null);
		dtos = GpCrmI_TestUtils.getDtosForCreditCheck();
		System.assert(dtos != null);
		dtos = GpCrmI_TestUtils.getDtosForCountryFeeChanged();
		System.assert(dtos != null);
	}

	@isTest
	static void testParseDtosWithNull() {
		try {
			GpCrmI_TestUtils.parseContractedPrice(null);
		} catch (Exception e) {
			System.assert(e != null);
		}

		try {
			GpCrmI_TestUtils.parsePayloadCountryFee(null);
		} catch (Exception e) {
			System.assert(e != null);
		}

		try {
			GpCrmI_TestUtils.parsePayloadCreditCheck(null);
		} catch (Exception e) {
			System.assert(e != null);
		}

		try {
			GpCrmI_TestUtils.parsePayloadOpportunity(null);
		} catch (Exception e) {
			System.assert(e != null);
		}

		try {
			GpCrmI_TestUtils.parsePayloadAccount(null);
		} catch (Exception e) {
			System.assert(e != null);
		}

		try {
			GpCrmI_TestUtils.parsePayloadLead(null);
		} catch (Exception e) {
			System.assert(e != null);
		}
	}

	@isTest
	static void testAssertDtoCreditCheck() {
		GpCrmI_TestUtils.PayloadCreditCheck payload = new GpCrmI_TestUtils.PayloadCreditCheck();
		payload.accountId = 'test';
		payload.accountName = 'test';
		payload.dnbStatus = 'test';
		payload.opportunityId = 'test';
		payload.opportunityName = 'test';
		payload.salesforceOpportunityId = 'payload';
		List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
		CrmIntegrationDto__c dto = new CrmIntegrationDto__c();
		dto.Payload__c = JSON.serialize(payload);
		dto.AccountId__c = 'test';
		dtos.add(dto);
		GpCrmI_TestUtils.assertDtoCreditCheck(dtos);
	}

	@isTest
	static void testAssertDtoOpportunity() {
		GpCrmI_TestUtils.PayloadOpportunity payload = new GpCrmI_TestUtils.PayloadOpportunity();
		payload.salesforceOpportunityId = 'test';
		payload.salesforceOpportunityName = 'test';
		payload.minEngagementLength = 1;
		payload.partnersReferralSalesforceId = 'test';
		payload.partnersReferralName = 'test';
		payload.anySpecificTerms = 'test';
		payload.priceBookExternalId = 'test';
		payload.priceBookName = 'test';
		payload.adpLeadSource = 'test';
		payload.leadSource = 'test';
		payload.customerCompanyAdminId = 'test';
		payload.customerCompanyAdminFirstName = 'test';
		payload.customerCompanyAdminLastName = 'test';
		payload.customerCompanyAdminEmail = 'test';
		payload.customerCompanyAdminBusinessPhone = 'test';
		payload.customerCompanyAdminMobilePhone = 'test';
		payload.salesforceQuoteId = 'test';
		payload.currencyCode = 'test';
		payload.refundableDepositInMonths = 'test';
		payload.contractCountry = 'test';
		payload.clientTermDays = 'test';
		payload.paymentMethod = 'test';
		payload.msaContractCountry = 'test';
		payload.campaignCode = 'test';
		payload.salesRepEmail = 'test';
		payload.maEffectiveDate = 'test';
		payload.msaContractServicesStartDate = 'test';
		payload.msaContractPeoStartDate = 'test';
		payload.operation = 'test';
		payload.processSource = 'test';
		payload.pricingModel = 'test';

		CrmIntegrationDto__c dto = new CrmIntegrationDto__c();
		dto.PayloadType__c = 'salesforceOpportunityUpdated';
		dto.Payload__c = JSON.serialize(payload);
		dto.AccountId__c = 'test';
		dto.OpportunityId__c = 'test';
		GpCrmI_TestUtils.assertDtoOpportunity(dto);
	}

	@isTest
	static void testAssertDtoAccount() {
		GpCrmI_TestUtils.PayloadAccount payload = new GpCrmI_TestUtils.PayloadAccount();
		payload.salesforceAccountId = 'test';
		payload.operation = 'test';
		payload.processSource = 'test';
		payload.name = 'test';
		payload.legalEntityName = 'test';
		payload.industry = 'test';
		payload.address = 'test';
		payload.city = 'test';
		payload.countryName = 'test';
		payload.countryIsoCode = 'test';
		payload.postalCode = 'test';
		payload.provinceName = 'test';
		payload.accountExecutiveEmail = 'test';
		payload.accountManagerEmail = 'test';
		payload.pricingModel = 'test';
		payload.isGPContractorCustomer = 'test';
		payload.isGPRecruitCustomer = 'test';
		payload.inactive = 'test';
		payload.orgType = 'test';
		payload.contractCountry = 'test';
		payload.msaContractCountry = 'test';
		payload.currencyCode = 'test';
		payload.customerAdoptionManagerEmail = 'test@test.com';

		CrmIntegrationDto__c dto = new CrmIntegrationDto__c();
		dto.PayloadType__c = 'salesforceAccountUpdated';
		dto.AccountId__c = 'test';
		dto.Payload__c = JSON.serialize(payload);
		GpCrmI_TestUtils.assertDtoAccount(dto, dto.PayloadType__c);
	}

	@isTest
	static void testAssertDtoLeadSuccess() {
		GpCrmI_TestUtils.PayloadLead payload = new GpCrmI_TestUtils.PayloadLead();
		payload.salesforceLeadId = 'test';
		payload.operation = 'test';
		payload.processSource = 'test';
		payload.error = false;
		CrmIntegrationDto__c dto = new CrmIntegrationDto__c();
		dto.PayloadType__c = 'salesforceLeadUpdated';
		dto.LeadId__c = 'test';
		dto.Payload__c = JSON.serialize(payload);
		GpCrmI_TestUtils.assertDtoLead(dto);
	}

	@isTest
	static void testAssertDtoLeadError() {
		GpCrmI_TestUtils.PayloadLead payload = new GpCrmI_TestUtils.PayloadLead();
		payload.salesforceLeadId = null;
		payload.error = true;
		CrmIntegrationDto__c dto = new CrmIntegrationDto__c();
		dto.PayloadType__c = 'salesforceLeadUpdated';
		dto.LeadId__c = null;
		dto.Payload__c = JSON.serialize(payload);
		GpCrmI_TestUtils.assertDtoLead(dto);
	}

	@isTest
	static void testAssertDtoCountryFee() {
		GpCrmI_TestUtils.PayloadCountryFee payload = new GpCrmI_TestUtils.PayloadCountryFee();
		payload.countryIsoCode = 'test';
		CrmIntegrationDto__c dto = new CrmIntegrationDto__c();
		dto.PayloadType__c = 'salesforceCountryFeeUpdated';
		dto.Payload__c = JSON.serialize(payload);

		List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
		dtos.add(dto);

		GpCrmI_TestUtils.assertDtoCountryFee(dtos);
	}

	@IsTest
	static void shouldTranslateSpecialCharactersTokyo() {
		// given
		String str = 'Tôkyô';
		// when
		String replaced = GpCrmI_Utils.translateSpecialCharacters(str);
		// then
		System.assertEquals('Tokyo', replaced, 'special characters were not translated to Tokyo');
	}

	@IsTest
	static void shouldTranslateSpecialCharactersLaaneVirumaa() {
		// given
		String str = 'Lääne-Virumaa';
		// when
		String replaced = GpCrmI_Utils.translateSpecialCharacters(str);
		// then
		System.assertEquals('Laane-Virumaa', replaced, 'special characters were not translated to Laane-Virumaa');
	}

	@IsTest
	static void shouldTranslateSpecialCharactersNull() {
		// given
		String str = null;
		// when
		String replaced = GpCrmI_Utils.translateSpecialCharacters(str);
		// then
		System.assertEquals(null, replaced, 'special characters were not translated to null');
	}

	@IsTest
	static void shouldTranslateSpecialCharactersEmpty() {
		// given
		String str = '';
		// when
		String replaced = GpCrmI_Utils.translateSpecialCharacters(str);
		// then
		System.assertEquals('', replaced, 'special characters were not translated to empty');
	}

	@IsTest
	static void shouldTranslateNoSpecialCharacters() {
		// given
		String str = 'normal test without special characters';
		// when
		String replaced = GpCrmI_Utils.translateSpecialCharacters(str);
		// then
		System.assertEquals(str, replaced, 'special characters were not translated to normal characters');
	}

	@IsTest
	static void shouldSleep() {
		GpCrmI_TestUtils.sleep(1);
	}

	@IsTest
	static void shouldCreateContractorOptInPlatformEvent() {
		GpCrmI_TestUtils.createOptInPlatformEvent('001Ru00000EH2yFIAT');
	}

	@IsTest
	static void shouldGenerateSelfServePayload() {
		GpCrmI_SelfServePayload result = GpCrmI_TestUtils.generatePayload('abc');
		System.assert(result != null);
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodUsaUsd() {
		// given
		String entity = 'USA';
		String currencyIsoCode = 'USD';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'ACH');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'IAT');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodUsaUsdError() {
		// given
		String entity = 'USA';
		String currencyIsoCode = 'USD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency USD and billing entity: USA Supported ones: ACH, IAT or Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodUsaUnsupportedCurrency() {
		// given
		String entity = 'USA';
		String currencyIsoCode = 'EUR';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported currency EUR for billing entity: USA. Supported ones: USD or CAD',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodUsaCad() {
		// given
		String entity = 'USA';
		String currencyIsoCode = 'CAD';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'IAT');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodUsaCadError() {
		// given
		String entity = 'USA';
		String currencyIsoCode = 'CAD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency CAD and billing entity: USA Supported ones: IAT or Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodIrelandUnsupportedCurrency() {
		// given
		String entity = 'Ireland';
		String currencyIsoCode = 'SGD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported currency SGD for billing entity: Ireland. Supported ones: EUR or GBP',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodIrelandEur() {
		// given
		String entity = 'Ireland';
		String currencyIsoCode = 'EUR';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'SEPA');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodIrelandEurError() {
		// given
		String entity = 'Ireland';
		String currencyIsoCode = 'EUR';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency EUR and billing entity: Ireland Supported ones: SEPA or Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodIrelandGbp() {
		// given
		String entity = 'Ireland';
		String currencyIsoCode = 'GBP';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'BACS');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodIrelandGbpError() {
		// given
		String entity = 'Ireland';
		String currencyIsoCode = 'GBP';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency GBP and billing entity: Ireland Supported ones: BACS or Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeUnsupportedCurrency() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'EUR';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported currency EUR for billing entity: Singapore. Supported ones: USD, AUD, SGD, CNY',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeUsd() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'USD';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeUsdError() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'USD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency USD and billing entity: Singapore Supported one: Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeAud() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'AUD';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'DDR');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeAUDError() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'AUD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency AUD and billing entity: Singapore Supported ones: DDR or Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeSgd() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'SGD';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'GIRO');
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeSgdError() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'SGD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency SGD and billing entity: Singapore Supported ones: GIRO or Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeCny() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'CNY';

		// when
		GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'Wire');

		// then
		// no error thrown
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodSingaporeCnyError() {
		// given
		String entity = 'Singapore';
		String currencyIsoCode = 'CNY';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unsupported payment method xx for currency CNY and billing entity: Singapore Supported one: Wire',
				e.getMessage()
			);
		}
	}

	@IsTest
	static void shouldValidateCurrencyAndPaymentMethodUnsupportedEntity() {
		// given
		String entity = 'xx';
		String currencyIsoCode = 'USD';

		// when
		try {
			GpCrmI_Utils.validateCurrencyAndPaymentMethod(TEST_ACCOUNT_ID, entity, currencyIsoCode, 'xx');
			Assert.fail('it should throw an error');
		} catch (Exception e) {
			// then
			System.assertEquals(
				'Unable to validate currency and payment method. Unsupported billing entity: xx',
				e.getMessage()
			);
		}
	}
}