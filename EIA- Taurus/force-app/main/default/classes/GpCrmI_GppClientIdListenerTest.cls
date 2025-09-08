@isTest(IsParallel=false)
public class GpCrmI_GppClientIdListenerTest {
	@testSetup
	static void setUp() {
		//Need to create Price Book before Opp
		Pricebook2 priceBook = TestDataFactory.createPriceBook(
			'USD Price Book ' + GpCrmI_FakeDataGenerator.getRandomString(8),
			true
		);

		//After creating PriceBook it is necessary to add to the Products
		Product2 product = TestDataFactory.createProduct('USD', true);

		//Insert PricebookEntry Standard
		PricebookEntry entryStandard = TestDataFactory.createPricebookEntryStandard(product.Id, true);

		//Insert PricebookEntry
		PricebookEntry entry = TestDataFactory.createPricebookEntry(priceBook.Id, product.Id, true);
	}

	@isTest
	static void shouldCallListener() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Contractor Only', true);

		// when
		GpCrmI_GppClientIdListener.syncUp(new List<Id>{ acc.Id });
		// then
		// nothing
	}

	@isTest
	static void shouldSyncUpOnGppClientIdSet() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Contractor Only', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry priceBookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);
		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Contractor Only', true);
		SBQQ__QuoteLine__c line = TestDataFactory.createRandomQuoteLine(opp.Id, priceBookEntry.Id, false, true);

		quote.Approval_Status__c = 'Approved';
		update quote;

		opp.StageName = 'Closed Won';
		opp.Allow_Update_Increment__c = 2;
		update opp;

		// when
		Test.startTest();
		acc.GPP_Client_Id__c = '668796';
		update acc;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of the account update');
		CrmIntegrationDto__c dto = dtos.get(0);
		System.assert(dto.Payload__c.contains('SALESFORCE_OPPORTUNITY_CLOSED_WON'));
		System.assert(dto.Payload__c.contains('contractedPrices'));
	}

	@isTest
	static void shouldSyncUpLatestOpptyOnGppClientIdSet() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Contractor Only', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry priceBookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);
		Opportunity opp2 = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);

		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp2.Id, 'USD', 'Wire', 'Contractor Only', true);
		SBQQ__QuoteLine__c line = TestDataFactory.createRandomQuoteLine(opp2.Id, priceBookEntry.Id, false, true);

		quote.Approval_Status__c = 'Approved';
		update quote;

		opp2.StageName = 'Closed Won';
		opp2.Allow_Update_Increment__c = 2;
		update opp2;

		// when
		Test.startTest();
		acc.GPP_Client_Id__c = '236327';
		update acc;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of the account update');
		CrmIntegrationDto__c dto = dtos.get(0);
		System.assert(dto.Payload__c.contains('SALESFORCE_OPPORTUNITY_CLOSED_WON'));
		System.assert(dto.Payload__c.contains('contractedPrices'));
		System.assert(dto.Payload__c.contains(opp2.Id));
	}

	@isTest
	static void shouldNotSyncUpOnGppClientIdSet() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Contractor Only', true);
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
		acc.GPP_Client_Id__c = null;
		update acc;

		quote.Approval_Status__c = 'Approved';
		update quote;

		opp.StageName = 'Closed Won';
		opp.Allow_Update_Increment__c = 2;
		update opp;

		// then
		//
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assertEquals(0, dtos.size(), 'sync up was triggered with missing GPP_Client_Id__c');
	}

	@isTest
	static void shouldSyncUpContractedPricesChangesForMeridianCustomers() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);

		SBQQ__ContractedPrice__c contractedPrice = TestDataFactory.createRandomContractedPrice(acc.Id, Date.today(), true);

		// when
		Test.startTest();
		acc.GPP_Client_Id__c = '345764';
		update acc;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'contractedPrice'
		];
		// in this case we cannot ask for a specific size because we do not have control over
		// the process that generates the contracted prices
		System.assert(dtos.size() > 0, 'error on sync up dtos generation as part of gpp client id update');
		System.assertEquals(dtos.get(0).AccountId__c, acc.Id);
	}
}