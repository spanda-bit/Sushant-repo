@IsTest(IsParallel=true)
public class GpCrmI_AccountHelperTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
	}

	@isTest
	static void shouldDealWithLongAccountName() {
		// given
		String accountName = 'LongName--'.repeat(10); // 100 character Name.
		// when
		String shortAccountName = GpCrmI_AccountHelper.getShortAccountName(accountName);
		// then
		System.assert(shortAccountName.length() == 93);
	}

	@isTest
	static void shouldDealWithShortAccountName() {
		// given
		String accountName = 'LongName--'.repeat(5); // 50 character Name.
		// when
		String shortAccountName = GpCrmI_AccountHelper.getShortAccountName(accountName);
		// then
		System.assert(shortAccountName.length() == 50);
	}

	@isTest
	static void shouldDealWithNullAccountName() {
		// given
		String accountName = null; // Null character Name.
		// when
		String shortAccountName = GpCrmI_AccountHelper.getShortAccountName(accountName);
		// then
		System.assert(shortAccountName == null);
	}

	@isTest
	static void shouldSyncUpMeridianCore() {
		// given
		Pricebook2 priceBook = new Pricebook2(Name = 'Test Price Book');
		insert priceBook;

		//Account acc = TestDataFactory.createAccount('Test Account '+GpCrmI_FakeDataGenerator.getRandomString(8), 'USD', 'Meridian Core',True);
		Account acc = [
			SELECT
				Id,
				Pricing_Model__c,
				MA_Payment_Terms__c,
				Payment_Method__c,
				Refundable_deposit_in_months__c,
				Migration_Renegotiation_Status__c,
				Price_Book_of_last_closed_won_Opp__c
			FROM Account
			LIMIT 1
		];
		acc.Pricing_Model__c = 'Meridian Core';
		acc.MA_Payment_Terms__c = '3';
		acc.Payment_Method__c = 'Wire';
		acc.Refundable_deposit_in_months__c = 1;
		acc.Migration_Renegotiation_Status__c = 'Renegotiation: In progress';
		acc.Price_Book_of_last_closed_won_Opp__c = priceBook.Id;
		update acc;

		// when
		Account accSaved = GpCrmI_AccountHelper.getAccount(acc.Id);
		GpCrmI_AccountHelper.syncUp(new List<Account>{ accSaved });
		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForAccount();
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of account sync up');
		GpCrmI_TestUtils.assertDtoAccount(dtos.get(0), 'salesforceAccountUpdated');
	}

	// from this test suite we do not test the value with True
	@isTest
	static void shouldHasAtLeastClosedWonOpportunityFalse() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];

		// when
		Boolean result = GpCrmI_AccountHelper.hasAtLeastClosedWonOpportunity(acc.Id);
		// then
		System.assertEquals(false, result);
	}
}