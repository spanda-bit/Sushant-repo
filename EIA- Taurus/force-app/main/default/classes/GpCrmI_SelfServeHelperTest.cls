@IsTest(IsParallel=false)
public class GpCrmI_SelfServeHelperTest {
	@TestSetUp
	static void setUp() {
		Country__c country = TestDataFactory.createCountry(true);
		Product2 contractorProduct = TestDataFactory.createProduct('GP Contractor', 'GP_CONTRACTOR', 'USD', true);
        Product2 contractorFeeProduct = TestDataFactory.createProduct('Contractor Fee', 'CONTRACTOR_FEE','USD',true);
        SBQQ__ProductOption__c option = TestDataFactory.createProductOption(contractorProduct.Id, contractorFeeProduct.Id, true);
		PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(contractorProduct.Id, true);
        PricebookEntry standardPricebookEntry2 = TestDataFactory.createPricebookEntryStandard(contractorFeeProduct.Id,true);
		Pricebook2 testPricebook = TestDataFactory.createPriceBook('Universal Price Book', true, true);
		PricebookEntry contractorPricebookEntry = TestDataFactory.createPricebookEntry(
			testPricebook.id,
			contractorProduct.Id,
			true
		);
        PricebookEntry contractorFeePricebookEntry = TestDataFactory.createPricebookEntry(
			testPricebook.id,
			contractorFeeProduct.Id,
			true
		);
		Account partner = TestDataFactory.createPartnerAccount('partner account');
	}

	@IsTest
	static void shouldSelfServe() {
		// given
		String email = GpCrmI_FakeDataGenerator.getRandomEmail();
		String companyName = GpCrmI_FakeDataGenerator.getRandomCompany();
		GpCrmI_SelfServePayload payload = GpCrmI_TestUtils.generatePayload(email, companyName, 'USD');
		payload.autoUpdate = true;
		Account partner = [SELECT Id FROM Account WHERE Name = 'partner account'];

		// when
		Test.startTest();
		// create and update the oppty, quote and quote line
		GpCrmI_SelfServeResult result = GpCrmI_SelfServeHelper.processPayload(payload);

		// approve credit check to automatically close the oppty as won
		Opportunity opp = [SELECT Id, DNBI__DnB_Status__c FROM Opportunity ORDER BY DNBI__DnB_Status__c DESC LIMIT 1];
		opp.DNBI__DnB_Status__c = 'Approved';
		update opp;
		Test.stopTest();

		// then
		List<GpCrmI_Log__c> logs = [SELECT Id, Summary__c FROM GpCrmI_Log__c WHERE Level__c = 'ERROR' LIMIT 1];
		System.assert(logs.size() == 0, 'at least one log error was created');

		List<Opportunity> oppties = [SELECT Id, Partner2__c, IsWon FROM Opportunity LIMIT 1];
		System.assert(oppties.size() > 0, 'no opportunity created');
		System.assertEquals(partner.Id, oppties.get(0).Partner2__c, 'no partner account assigned to the oppty');
		System.assertEquals(true, oppties.get(0).IsWon, 'the oppty was not closed as won');

		List<Account> accounts = [SELECT Id, Partner__c FROM Account LIMIT 1];
		System.assert(accounts.size() > 0, 'no account created');
		//System.assertEquals(partner.Id, accounts.get(0).Partner__c, 'no partner account assigned to the account');

		List<Contact> contacts = [SELECT Id FROM Contact LIMIT 1];
		System.assert(contacts.size() > 0, 'no contact created');
	}
}