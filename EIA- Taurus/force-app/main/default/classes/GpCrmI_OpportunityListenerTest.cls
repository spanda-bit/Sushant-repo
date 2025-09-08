@isTest(IsParallel=false)
public class GpCrmI_OpportunityListenerTest {
	@testSetup
	static void setUp() {
		cadence__c playbook = new cadence__c(Name = 'CNA Playbook');
		insert playbook;
		//Need to create Price Book before Oppty
		Pricebook2 priceBook = TestDataFactory.createPriceBook('Universal Price Book', true); //As part of EIA-6479 changed the Price Book name to 'Universal Price Book' from 'USD Price Book'.

		//After creating PriceBook it is necessary to add to the Products
		Product2 product = TestDataFactory.createProduct('USD', true);

		//Insert PricebookEntry Standard
		PricebookEntry entryStandard = TestDataFactory.createPricebookEntryStandard(product.Id, true);

		//Insert PricebookEntry
		PricebookEntry entry = TestDataFactory.createPricebookEntry(priceBook.Id, product.Id, true);
	}

	@isTest
	static void shouldSyncUpSuccessMeridianCoreWhenCloseWon() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry testPricebookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];
		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);

		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Meridian Core', true);
		SBQQ__QuoteLine__c ql = TestDataFactory.createRandomQuoteLine(opp.Id, testPricebookEntry.Id, false, true);
		quote.Approval_Status__c = 'Approved';
		update quote;
		Test.startTest();
		opp.StageName = 'Closed Won';
		opp.Allow_Update_Increment__c = 2;
		update opp;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of close won (make sure the flow is active)');
	}

	@isTest
	static void shouldSyncUpSuccessMeridianPrimeWhenCloseWon() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		acc.Pricing_Model__c = 'Meridian Prime';
		update acc;
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PricebookEntry testPricebookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];
		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);
		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Meridian Prime', true);
		SBQQ__QuoteLine__c ql = TestDataFactory.createRandomQuoteLine(opp.Id, testPricebookEntry.Id, false, true);
		quote.Approval_Status__c = 'Approved';
		update quote;

		// when
		Test.startTest();
		opp.StageName = 'Closed Won';
		opp.Allow_Update_Increment__c = 2;
		update opp;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of close won (make sure the flow is active)');
	}

	@isTest
	static void shouldSyncUpMeridianCoreExistingBusiness() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		Account accPartner = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		//Insert Opportunity
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, con, true);

		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Meridian Core', true);
		quote.Approval_Status__c = 'Approved';
		update quote;

		// when

		acc.Current_Opportunity_Name__c = opp.Id;
		update acc;

		Opportunity existingBusinessOpp = TestDataFactory.createOpportunity(
			mainRecordTypeId,
			acc.Id,
			priceBook.id,
			con,
			false
		);

		existingBusinessOpp.Type = 'Existing Business';
		existingBusinessOpp.Existing_Business_Opp_Type__c = 'Expansion';
		existingBusinessOpp.Existing_Business_Opp_Type_Detail__c = 'New Country';
		existingBusinessOpp.Headcount__c = '1';
		existingBusinessOpp.Partner2__c = accPartner.Id;
		existingBusinessOpp.Expected_Onboarding_Date__c = Date.today();
		existingBusinessOpp.Need_Background__c = 'no';
		insert existingBusinessOpp;

		SBQQ__Quote__c existingBusinessQuote = TestDataFactory.createRandomQuote(
			existingBusinessOpp.Id,
			'USD',
			'Wire',
			'Meridian Core',
			true
		);
		existingBusinessQuote.Approval_Status__c = 'Approved';
		update existingBusinessQuote;

		PricebookEntry testPricebookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];
		SBQQ__QuoteLine__c ql = TestDataFactory.createRandomQuoteLine(
			existingBusinessOpp.Id,
			testPricebookEntry.Id,
			false,
			true
		);

		Test.startTest();
		existingBusinessOpp.StageName = 'Closed Won';
		existingBusinessOpp.Allow_Update_Increment__c = 2;
		update existingBusinessOpp;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of close won (make sure the flow is active)');
	}

	@isTest
	static void syncUpContractorOnlyTest() {
		Account acc = TestDataFactory.createAccount('USD', 'Contractor only', true);
		Contact con = TestDataFactory.createContact(acc.Id, true);
		//acc.Pricing_Model__c = 'Contractor only';
		//update acc;
		Product2 product = [SELECT Id, Name FROM Product2 LIMIT 1];
		product.Name = 'G-P Contractor';
		update product;
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 LIMIT 1];
		PriceBookEntry priceBookEntry = [SELECT Id FROM PriceBookEntry LIMIT 1];

		//Insert Opportunity
		String selfServeRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Self Serve').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(selfServeRecordTypeId, acc.Id, priceBook.id, con, true);
		SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(opp.Id, 'USD', 'Wire', 'Contractor only', true);
		SBQQ__QuoteLine__c quoteLine = TestDataFactory.createRandomQuoteLine(opp.Id, priceBookEntry.Id, false, true);
		// quoteLine.SBQQ__ProductName__c = 'G-P Contractor';
		quoteLine.Country_Product__c = false;
		update quoteLine;
		quote.Approval_Status__c = 'Approved';
		quote.Is_GP_Contractor_Customer__c = true;
		update quote;

		Test.startTest();
		opp.StageName = 'Closed Won';
		opp.Allow_Update_Increment__c = 2;
		update opp;
		GpCrmI_OpportunityHelper.syncUpContractorOnly(new List<Id>{ acc.Id });
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = 'salesforceOpportunityUpdated'
		];
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of close won (make sure the flow is active)');
	}
}