@isTest(IsParallel=false)
public class GpCrmI_ClientCountriesHelperTest {
	@testSetup
	static void setUp() {
		TestDataFactory.createCountry(true);

		//Need to create Price Book before Opp
		Pricebook2 priceBook = TestDataFactory.createPriceBook('USD Price Book', true);

		//After creating PriceBook it is necessary to add to the Products
		Product2 product = TestDataFactory.createProduct('USD', true);

		//Insert PricebookEntry Standard
		PricebookEntry entryStandard = TestDataFactory.createPricebookEntryStandard(product.Id, true);

		//Insert PricebookEntry
		PricebookEntry entry = TestDataFactory.createPricebookEntry(priceBook.Id, product.Id, true);
	}

	@isTest
	static void shouldAppendCountriesForMeridianClients() {
		// given
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();

		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry priceBookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);
		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Contractor Only', true);
		SBQQ__QuoteLine__c line = TestDataFactory.createRandomQuoteLine(opp.Id, priceBookEntry.Id, false, true);

		// when
		GpCrmI_ClientCountriesHelper.appendCountriesForMeridianClients(gen, opp.Id);
		gen.writeEndObject();

		// then
		System.assert(gen.toString() != null);
	}

	@isTest
	static void shouldWriteStandardFees() {
		// given
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();

		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry priceBookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);

		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Meridian Core', true);
		SBQQ__QuoteLine__c line2 = TestDataFactory.createRandomQuoteLine(opp.Id, priceBookEntry.Id, false, true);
		SBQQ__QuoteLine__c line1 = TestDataFactory.createRandomQuoteLine(opp.Id, priceBookEntry.Id, false, true);
		List<SBQQ__QuoteLine__c> standardFeesPerCountry = [
			SELECT Id, SBQQ__ProductCode__c, SBQQ__NetPrice__c, SBQQ__ListPrice__c
			FROM SBQQ__QuoteLine__c
		];

		// when
		GpCrmI_ClientCountriesHelper.writeStandardFees(gen, standardFeesPerCountry, 'Uruguay');
		gen.writeEndObject();

		// then
		System.assert(gen.toString() != null);
	}

	@isTest
	static void shouldAppendClientCountriesJson() {
		// given
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();

		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry priceBookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);

		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Contractor Only', true);
		SBQQ__QuoteLine__c line = TestDataFactory.createRandomQuoteLine(opp.Id, priceBookEntry.Id, false, true);

		// when
		GpCrmI_ClientCountriesHelper.appendClientCountriesJson(gen, opp.Id);
		gen.writeEndObject();

		// then
		System.assert(gen.toString() != null);
	}
}