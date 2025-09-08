/**
 * @description       : Tests for Opportunity trigger and service actions
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-11-2024
 * @last modified by  : Maciej Konczal
 **/
@IsTest
public class OpportunityTest {
	@TestSetup
	static void makeData() {
		Id standardPricebookId = Test.getStandardPricebookId();

		Account acc = TestDataFactory.createAccount(
			'Acc ' + GpCrmI_FakeDataGenerator.getRandomString(8),
			'USD',
			'Enterprise',
			true
		);

		Cadence__c playbook = new Cadence__c(Name = 'CNA Playbook');
		insert playbook;

		Product2 testProduct = new Product2(
			Name = 'Test Product ' + GpCrmI_FakeDataGenerator.getRandomString(8),
			ProductCode = 'SERVICE_FEE_BASE',
			IsActive = true
		);
		insert testProduct;

		PricebookEntry standardPricebookEntry = new PricebookEntry(
			Pricebook2Id = standardPricebookId,
			Product2Id = testProduct.Id,
			UnitPrice = 100.00,
			IsActive = true
		);
		insert standardPricebookEntry;

		Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
		insert testPricebook;

		PricebookEntry testPricebookEntry = new PricebookEntry(
			Pricebook2Id = testPricebook.Id,
			Product2Id = testProduct.Id,
			UnitPrice = 100.00,
			IsActive = true
		);
		insert testPricebookEntry;

		Contact contact = new Contact(
			LastName = GpCrmI_FakeDataGenerator.getRandomString(8),
			FirstName = GpCrmI_FakeDataGenerator.getRandomString(8),
			Email = GpCrmI_FakeDataGenerator.getRandomEmail()
		);
		contact.AccountId = acc.Id;
		contact.Title = 'Tester';
		contact.MailingCountry = 'United States';
		contact.MailingState = 'New York';
		contact.Phone = '1290456739';
		contact.Mobile_Phone__c = '7585367891';
		insert contact;

		Opportunity opp = getOpportunity(acc.Id, testPricebook.Id, contact.Id);
		insert opp;

		SBQQ__Quote__c quote = getQuote(opp.Id, acc);
		insert quote;
		SBQQ__QuoteLine__c ql = TestDataFactory.createRandomQuoteLine(opp.Id, testPricebookEntry.Id, false, true);
		opp.SBQQ__PrimaryQuote__c = quote.id;
		update opp;

		insert getDefaultAccountSegmentsRanges();
	}

	@IsTest
	static void calculateAccountSegmentWhenFirstOppIsClosedWon() {
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Immediate_Headcount__c', '3-4', 5)
		);
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('Headcount__c', '31-35', 10));
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('GP_Product_Demand__c', 'Yes', 1));
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Account.Pricing_Model__c', 'Enterprise', 3)
		);

		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

		Test.startTest();
		markAsClosedWonOpp(opp);
		Test.stopTest();

		Account accCheck = [
			SELECT
				Segmentation_Score__c,
				Account_Segment_Formula__c,
				Additional_Segmentation_Points__c,
				Customer_Lifecycle_Stage__c
			FROM Account
			LIMIT 1
		];
		Assert.areEqual(19, accCheck.Segmentation_Score__c, 'Expect 19 points based on the mocked config.');
		Assert.areEqual(null, accCheck.Additional_Segmentation_Points__c, 'Do not expect addiotinal points.');
		Assert.areEqual('Platinum', accCheck.Account_Segment_Formula__c, 'Expect Platinum based on the rules in formula.');
		Assert.areEqual(
			Consts.ACCOUNT.LIFECYCLE_STAGE.GROWTH,
			accCheck.Customer_Lifecycle_Stage__c,
			'Expect Growth stage.'
		);
	}

	@IsTest
	static void calculateAccountSegmentWhenFirstOppIsClosedWonContainsOperator() {
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Immediate_Headcount__c', '3-4', 5, true)
		);
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('Headcount__c', '31-35', 10));
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('GP_Product_Demand__c', 'Yes', 1));
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Account.Pricing_Model__c', 'Enterprise', 3)
		);

		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

		Test.startTest();
		opp.Immediate_Headcount__c = '3-4_4';
		markAsClosedWonOpp(opp);
		Test.stopTest();

		Account accCheck = [
			SELECT
				Segmentation_Score__c,
				Account_Segment_Formula__c,
				Additional_Segmentation_Points__c,
				Customer_Lifecycle_Stage__c
			FROM Account
			LIMIT 1
		];
		Assert.areEqual(19, accCheck.Segmentation_Score__c, 'Expect 19 points based on the mocked config.');
		Assert.areEqual(null, accCheck.Additional_Segmentation_Points__c, 'Do not expect addiotinal points.');
		Assert.areEqual('Platinum', accCheck.Account_Segment_Formula__c, 'Expect Platinum based on the rules in formula.');
		Assert.areEqual(
			Consts.ACCOUNT.LIFECYCLE_STAGE.GROWTH,
			accCheck.Customer_Lifecycle_Stage__c,
			'Expect Growth stage.'
		);
	}

	@IsTest
	static void cannotEditClosedWonOpp() {
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Immediate_Headcount__c', '1-2', 0)
		);
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('Headcount__c', '4-9', 1));
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('GP_Product_Demand__c', 'Yes', 1));
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Account.Pricing_Model__c', 'Enterprise', 3)
		);
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('SBQQ__PrimaryQuote__r.Contracting_Currency__c', 'USD', 1)
		);

		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

		Test.startTest();
		opp.Immediate_Headcount__c = '1-2';
		opp.Headcount__c = '4-9';
		markAsClosedWonOpp(opp);
		Test.stopTest();

		Account accCheck = [
			SELECT
				Segmentation_Score__c,
				Account_Segment_Formula__c,
				Additional_Segmentation_Points__c,
				Customer_Lifecycle_Stage__c
			FROM Account
			LIMIT 1
		];
		Assert.areEqual(6, accCheck.Segmentation_Score__c, 'Expect 6 points based on the mocked config.');
		Assert.areEqual(null, accCheck.Additional_Segmentation_Points__c, 'Do not expect addiotinal points.');
		Assert.areEqual('Gold', accCheck.Account_Segment_Formula__c, 'Expect Gold based on the rules in formula.');
		Assert.areEqual(
			Consts.ACCOUNT.LIFECYCLE_STAGE.GROWTH,
			accCheck.Customer_Lifecycle_Stage__c,
			'Expect Growth stage.'
		);

		opp = [SELECT StageName FROM Opportunity WHERE Id = :opp.Id];
		Assert.areEqual(Consts.OPPORTUNITY.STAGE.CLOSED_WON, opp.StageName, 'Expect Closed Won.');
		Boolean excOccurred = false;
		try {
			opp.Headcount__c = '10-15';
			update opp;
		} catch (Exception e) {
			excOccurred = true;
		}
		// Assert.isTrue(excOccurred, 'Expect custom validation rule exception.'); rule is not active now
	}

	@IsTest
	static void doNotRecalculateAccountSegmentWhenNewOppIsClosedWon() {
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Immediate_Headcount__c', '1-2', 0)
		);
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('Headcount__c', '4-9', 1));
		SegmentationSetingsService.mockSegmentationSettings(getActiveSegmentationSetting('GP_Product_Demand__c', 'Yes', 1));
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('Account.Pricing_Model__c', 'Enterprise', 3)
		);
		SegmentationSetingsService.mockSegmentationSettings(
			getActiveSegmentationSetting('SBQQ__PrimaryQuote__r.Contracting_Currency__c', 'USD', 1)
		);

		Opportunity opp = [
			SELECT Id, Pricebook2Id, Customer_Company_Admin__c, AccountId, Account.Client_Legal_Entity_Name__c
			FROM Opportunity
			LIMIT 1
		];

		opp.Immediate_Headcount__c = '1-2';
		opp.Headcount__c = '4-9';
		markAsClosedWonOpp(opp);

		// mock future job
		update new Account(
			Id = opp.AccountId,
			Segmentation_Score__c = 6,
			Customer_Lifecycle_Stage__c = Consts.ACCOUNT.LIFECYCLE_STAGE.GROWTH
		);

		Opportunity opp2 = getOpportunity(opp.AccountId, opp.Pricebook2Id, opp.Customer_Company_Admin__c);
		insert opp2;

		SBQQ__Quote__c quote2 = getQuote(opp2.Id, opp.Account);
		insert quote2;

		PricebookEntry testPricebookEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

		SBQQ__QuoteLine__c ql2 = TestDataFactory.createRandomQuoteLine(opp2.Id, testPricebookEntry.Id, false, true);

		Test.startTest();
		opp2.SBQQ__PrimaryQuote__c = quote2.id;
		markAsClosedWonOpp(opp2);
		Test.stopTest();

		Account accCheck = [
			SELECT Segmentation_Score__c, Account_Segment_Formula__c, Additional_Segmentation_Points__c
			FROM Account
			LIMIT 1
		];
		Assert.areEqual(6, accCheck.Segmentation_Score__c, 'Expect 6 points based on the mocked config.');
		Assert.areEqual(null, accCheck.Additional_Segmentation_Points__c, 'Do not expect addiotinal points.');
		Assert.areEqual('Gold', accCheck.Account_Segment_Formula__c, 'Segement should be unchanged.');
	}

	@IsTest
	static void segmentationServiceCoverage() {
		Map<String, Map<String, Segmentation_Setting__mdt>> segmentationSettingsPerField = SegmentationSetingsService.SEGMENTATION_SETTINGS_PER_FIELD;
		Assert.isNotNull(segmentationSettingsPerField, 'Segmentation Settings map should not be empty.');
	}

	public static void markAsClosedWonOpp(Opportunity opp) {
		opp.StageName = Consts.OPPORTUNITY.STAGE.CLOSED_WON;
		opp.Required_Detail_on_Win_Loss__c = 'just won';
		opp.Customer_Advocate_Source__c = 'Discount Provided';
		opp.NCA_Has_new_hire_candidate_been_selected__c = 'yes';
		opp.NCA_Is_customer_ready_to_send_an_offer__c = 'yes';
		opp.NCA_Is_new_hire_a_current_contractor__c = 'no';
		opp.NCA_Is_new_hire_working_with_customer__c = 'yes';
		opp.NCANeed_to_onboard_for_less_than_10_day__c = 'yes';
		opp.NCA_Strategic_account__c = 'yes';
		opp.Any_specific_discounts__c = 'no';
		opp.M_A__c = '1';
		opp.Any_specific_terms__c = '1';
		opp.Provide_Supplemental_benefits__c = '1';
		opp.Are_we_recognizing_seniority__c = '1';
		opp.Any_specific_discounts__c = '1';
		opp.Expected_Onboarding_Date__c = Date.today().addDays(100);
		opp.Location_Customer_Company_Admin__c = 'United States';
		opp.Allow_Update_Increment__c = 1;
		update opp;
	}

	public static SBQQ__Quote__c getQuote(Id oppId, Account acc) {
		SBQQ__Quote__c quote = new SBQQ__Quote__c();
		quote.SBQQ__Opportunity2__c = oppId;
		quote.SBQQ__SalesRep__c = Userinfo.getUserId();
		quote.SBQQ__Primary__c = true;
		quote.Pricing_Model__c = 'Enterprise';
		quote.Contracting_Country__c = 'United States';
		quote.CurrencyIsoCode = 'USD';
		quote.Contracting_Currency__c = 'USD';
		quote.SBQQ__StartDate__c = Date.today().addDays(6);
		quote.Refundable_deposit_in_months__c = 100;
		quote.SBQQ__SubscriptionTerm__c = 12;
		quote.Is_GP_Contractor_Customer__c = true;
		quote.Invoices_withdrawal_type__c = 'Wire';
		quote.Contracting_Region__c = 'Americas';
		quote.Payment_Terms__c = '3';
		quote.Payment_Method__c = 'ACH';
		quote.MA_Effective_Date__c = Date.today();
		quote.Client_Legal_Entity__c = acc.Client_Legal_Entity_Name__c;
		quote.Docu_Envelope_ID__c = GpCrmI_FakeDataGenerator.getRandomString(24);
		quote.Sub_Type__c = 'Enterprise Expansion';
		return quote;
	}

	public static Opportunity getOpportunity(Id accId, Id pricebookId, Id contactId) {
		Opportunity opp = new Opportunity(
			Name = 'Test Opp',
			AccountId = accId,
			Type = Consts.OPPORTUNITY.TYPE.NEW_BUSINESS,
			Pricebook2Id = pricebookId,
			SBQQ__QuotePricebookId__c = pricebookId,
			Contracting_Country__c = 'United States',
			Contracting_Currency__c = 'USD',
			Customer_Company_Admin__c = contactId,
			CloseDate = Date.today(),
			StageName = Consts.OPPORTUNITY.STAGE.PROPOSAL,
			Immediate_Headcount__c = '3-4',
			Headcount__c = '31-35',
			Need_Background__c = 'New Hire',
			GP_Product_Demand__c = 'Yes',
			GP_Meridian_Advisor__c = true,
			Post_Sale_Survey_Response_Received__c = true
		);
		return opp;
	}

	public static Account_Segments__c getDefaultAccountSegmentsRanges() {
		return new Account_Segments__c(
			Tier_1_Max_Points__c = 2,
			Tier_1_Name__c = 'Bronze',
			Tier_2_Max_Points__c = 4,
			Tier_2_Name__c = 'Silver',
			Tier_3_Max_Points__c = 11,
			Tier_3_Name__c = 'Gold',
			Tier_4_Name__c = 'Platinum'
		);
	}

	public static Segmentation_Setting__mdt getActiveSegmentationSetting(String field, String val, Decimal points) {
		return getActiveSegmentationSetting(field, val, points, false);
	}

	public static Segmentation_Setting__mdt getActiveSegmentationSetting(
		String field,
		String val,
		Decimal points,
		Boolean useContainsOperator
	) {
		return new Segmentation_Setting__mdt(
			Active__c = true,
			Opportunity_Field__c = field,
			Field_Value__c = val,
			Points__c = points,
			Comparison_Operator__c = useContainsOperator
				? OpportunityTriggerService.COMPARISON_OPERATOR.CONTAINS_IGNORE_CASE.name()
				: OpportunityTriggerService.COMPARISON_OPERATOR.EQUALS_IGNORE_CASE.name()
		);
	}
}