@IsTest(IsParallel=false)
public class GpCrmI_DataGeneratorControllerTest {
	@TestSetup
	static void setUp() {
		Country__c country = TestDataFactory.createCountryIfMissing(true);
		Pricebook2 priceBook = TestDataFactory.createPriceBook('Universal Price Book', true);
	}

	private static String getDefaultParams(String opptyName) {
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		gen.writeStringField('opptyName', opptyName);
		gen.writeStringField('pricingModel', 'MERIDIAN CORE');
		gen.writeBooleanField('withQuote', true);
		gen.writeBooleanField('withMsa', true);
		gen.writeStringField('currencyName', 'USD');
		gen.writeStringField('paymentMethod', 'Wire');
		gen.writeStringField('msaType', 'MSA');
		gen.writeStringField('acountId', 'fgh123');
		gen.writeEndObject();
		return gen.getAsString();
	}

	@isTest
	static void testCreateOpportunityWithParams() {
		// given
		String params = getDefaultParams(GpCrmI_FakeDataGenerator.getRandomCompany());

		// when
		Test.startTest();
		GpCrmI_DataGeneratorController.createOpportunityWithParams(params);
		Test.stopTest();

		// then
	}

	@isTest
	static void testGetLatestOpportunities() {
		List<Opportunity> records = GpCrmI_DataGeneratorController.getLatestOpportunities();
		System.assert(records != null);
	}

	@isTest
	static void shouldDoFindCpq1Candidates() {
		List<Opportunity> records = GpCrmI_DataGeneratorController.doFindCpq1Candidates();
		System.assertEquals(0, records.size()); // we cannot create New Business Enteprise or Standard records so we cannot validate this as > 0
	}

	@IsTest
	static void shouldDoUpdateCreditCheck() {
		// given
		String name = 'test';

		// when
		GpCrmI_DataGeneratorController.doCreditCheckReview(name);
		GpCrmI_DataGeneratorController.doCreditCheckApproved(name);
		GpCrmI_DataGeneratorController.doCreditCheckCompleted(name);
		GpCrmI_DataGeneratorController.doCreditCheckDeclined(name);

		// then
		// nothing
	}

	@IsTest
	static void shouldDoCreateDESPlatformEvent() {
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		gen.writeStringField('desId', 'abc1234');
		gen.writeStringField('leadName', 'abc');
		gen.writeStringField('leadEmail', 'abc@abc.com');
		gen.writeEndObject();
		String params = gen.getAsString();

		GpCrmI_DataGeneratorController.doCreateDESPlatformEvent(params);
	}

	@IsTest
	static void shouldDoCreateContractorOptInPlatformEvent() {
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		gen.writeStringField('accountId', 'abc1234');
		gen.writeEndObject();
		String params = gen.getAsString();

		GpCrmI_DataGeneratorController.doCreateContractorOptInPlatformEvent(params);
	}

	@IsTest
	static void shouldDoCreateSelfServe() {
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		gen.writeStringField('companyName', 'test');
		gen.writeStringField('currencyName', 'USD');
		gen.writeEndObject();
		String params = gen.getAsString();

		GpCrmI_DataGeneratorController.doCreateSelfServe(params);
	}
}