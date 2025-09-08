/**
 * Test class to make sure the Flow Quote and Quote Line Creator Flow
 */
@isTest
public class GPSelfServeTest {
	@testSetup
	static void setUp() {
		//Create Country
		Country__c country = TestDataFactory.createCountry(true);

		TimeZone tz = UserInfo.getTimeZone();
		DateTime dt = Datetime.now();
		String acctName =
			'Test Account for Self Serve' +
			' ' +
			Integer.valueOf((Math.random() * 1000)) +
			' ' +
			dt.addSeconds((tz.getOffset(dt) / 1000));
		//Insert Account Record
		Account acc = TestDataFactory.createAccount(acctName, 'USD', 'Contractor only', false);
		acc.Is_GP_Contractor_Customer__c = (acc.Pricing_Model__c.toLowerCase() == 'contractor only') ? true : false;
		insert acc;

		//Need to create Price Book before Opp
		Pricebook2 priceBook = TestDataFactory.createPriceBook('USD Price Book', true);

		//After creating PriceBook it is necessary to add to the Products
		Product2 product = TestDataFactory.createProduct('USD', true);

		//Insert PricebookEntry Standard
		PricebookEntry entryStandard = TestDataFactory.createPricebookEntryStandard(product.Id, true);

		//Insert PricebookEntry
		PricebookEntry entry = TestDataFactory.createPricebookEntry(priceBook.Id, product.Id, true);

		//Insert Contact for Opportunity
		Contact contact = TestDataFactory.createContact(acc.Id, true);

		//Insert Opportunity
		String oppName =
			'Test for Self Serve ' +
			Integer.valueOf((Math.random() * 1000)) +
			' ' +
			dt.addSeconds((tz.getOffset(dt) / 1000));
		String selfServeRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Self Serve').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(
			oppName,
			selfServeRecordTypeId,
			acc.Id,
			priceBook.id,
			contact,
			true
		);
	}

	/** In all the below get functions we are getting only one record not more then that and when a record is created from main record type we won't get any record thus using Inline If else and List to pass NULL values*/
	private static SBQQ__Quote__c getPrimaryQuote(Id oppId) {
		List<SBQQ__Quote__c> quote = [
			SELECT Id, SBQQ__Primary__c, SBQQ__Opportunity2__c, SBQQ__Account__c, Contracting_Currency__c, Pricing_Model__c
			FROM SBQQ__Quote__c
			WHERE SBQQ__Opportunity2__c = :oppId
			ORDER BY Createddate DESC
			LIMIT 1
		];
		return (quote.size() > 0 ? quote[0] : null); //Inline If else since when a quote is not created we will pass NULL to avoid 'List has no rows for assignment expection'
	}

	private static SBQQ__QuoteLine__c getQuoteLine(Id quoteId) {
		List<SBQQ__QuoteLine__c> line = [
			SELECT
				Id,
				SBQQ__Product__r.Name,
				Monthly_Fee_Standard__c,
				Min_Monthly_Service_Fee_Original__c,
				SBQQ__SubscriptionType__c,
				Contractor__c
			FROM SBQQ__QuoteLine__c
			WHERE SBQQ__Quote__c = :quoteId
		];
		return (line.size() > 0 ? line[0] : null); //Inline If else since when a quote is not created we will pass NULL to avoid 'List has no rows for assignment expection'
	}

	private static Account getRelatedAccount(Id accountId) {
		List<Account> acct = [SELECT Industry FROM Account WHERE Id = :accountId];
		return (acct.size() > 0 ? acct[0] : null); //Inline If else since when a quote is not created we will pass NULL to avoid 'List has no rows for assignment expection'
	}

	private static Opportunity getOpportunity(Id oppId) {
		List<Opportunity> opp = [
			SELECT Id, SBQQ__PrimaryQuote__c, AccountId, Contracting_Currency__c
			FROM Opportunity
			WHERE Id = :oppId
		];
		return (opp.size() > 0 ? opp[0] : null); //Inline If else since when a quote is not created we will pass NULL to avoid 'List has no rows for assignment expection'
	}

	/*
    @isTest 
    static void selfServeRecordTypeMustCreateQuoteAndQuoteLine() {
        
        Opportunity opp = [SELECT Name, AccountId, RunCreditCheck__c FROM Opportunity Limit 1];
       
        Test.startTest();
        //Update the currency and start the Credit Check.
        opp.RunCreditCheck__c = true;
        update opp;       
        Test.stopTest();
        
        // then
        SBQQ__Quote__c quote = getPrimaryQuote(opp.Id);
        Account account = getRelatedAccount(opp.AccountId);
        opp = getOpportunity(opp.Id);
        //Check if Quote is linked to Opportunity
        System.assert((opp.Id == quote.SBQQ__Opportunity2__c), 'Quote is not linked to the Opportunity');
        //Check if Primary Quote of Opportunity is the new Quote which got created
        System.assert((opp.SBQQ__PrimaryQuote__c == quote.Id), 'Opportunity is not linked to the Quote');

        //Check if primary checkbox is checked
        System.assert(quote.SBQQ__Primary__c, 'Primary checkbox for Quote is not checked');
        SBQQ__QuoteLine__c line = getQuoteLine(quote.Id);
        System.assertEquals('G-P Contractor', line.SBQQ__Product__r.Name);
        
        //Check if Subscription Type is Renewable same as Product
        System.assertEquals('Renewable', line.SBQQ__SubscriptionType__c, 'Subscription Type is not Renewable');

        System.assertEquals(3, line.Contractor__c, 'Contractor value is not same as Product');
        
        //Check if Quote is linked with same Account as Opp
        System.assert((opp.AccountId == quote.SBQQ__Account__c), 'Opportunity and Quote Account is not same');
        
        //Check if Account's Industry is set to Other
        System.assertEquals('Other',account.Industry, 'Account\'s Industry is not set to Other');

        //Check if Contracting Currency is same as Opp        
        System.assertEquals(opp.Contracting_Currency__c, quote.Contracting_Currency__c, 'Opportunity and Quote Contracting Currency is not same');
        
        //Check if Quote's Pricing Model is Contractor only
        System.assertEquals('Contractor only', quote.Pricing_Model__c, 'Quote Pricing Model is not Contractor Only');
    }*/

	@isTest
	static void selfMainRecordTypeMustNotCreateQuoteAndQuoteLine() {
		Opportunity opp = [SELECT Name, RecordTypeId, RunCreditCheck__c FROM Opportunity LIMIT 1];
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Test.startTest();
		//Update the RecordTypeId.
		opp.RecordTypeId = mainRecordTypeId;
		update opp;
		Test.stopTest();

		SBQQ__Quote__c quote = getPrimaryQuote(opp.Id);
		//Check if Quote is null or not
		System.assert(
			(quote == null),
			'Quote was not created as Record Type is not Self Serve record type id: 0120W000001h1vkQAA'
		);
	}
}