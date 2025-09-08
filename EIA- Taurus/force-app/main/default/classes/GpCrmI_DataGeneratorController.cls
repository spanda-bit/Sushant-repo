public class GpCrmI_DataGeneratorController {
	public class Params {
		public String withQuote;
		public String withMsa;
		public String newOrExistingBusiness;
		public String currencyName;
		public String paymentMethod;
		public String msaType;
		public String pricingModel;
		public String accountId;
	}

	public class DESParam {
		public String desId;
		public String leadName;
		public String leadEmail;
	}

	public class ContractorOptInParam {
		public String accountId;
	}

	public class SelfServeParam {
		public String companyName;
		public String currencyName;
	}

	public static Params parse(String json) {
		return (Params) System.JSON.deserialize(json, Params.class);
	}

	public class ParamsQuoteLine {
		public String opptyId;
		public String opptyName;
		public String countryName;
		public Double monthlyServiceFee; // aka flatManagementFee
		public Double estimatedSocialCharges;
		public Double monthlyCurrencyFee;
		public Double refundableDeposit; // months, aka Deposit
		public Double accruingStatutorySeverance;
		public Double indirectTax;
		public Double oneTimeFee;
		public Double currencyFee;
		public Double expensesMarkupPercentage;
		public Double expensesMarkupFlat;
	}

	@AuraEnabled
	public static void doCreateDESPlatformEvent(String params) {
		System.debug(params);
		DESParam desParam = (DESParam) System.JSON.deserialize(params, DESParam.class);
		GpCrmI_DES__e e = GpCrmI_TestUtils.instanciateDesPlatformEvent(
			desParam.desId,
			desParam.leadEmail,
			desParam.leadName
		);
		List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>();
		events.add(e);
		if (!Test.isRunningTest()) {
			GpCrmI_TestUtils.createDesPlatformEvents(events);
		}
	}

	@AuraEnabled
	public static void doCreateContractorOptInPlatformEvent(String params) {
		System.debug(params);
		ContractorOptInParam param = (ContractorOptInParam) System.JSON.deserialize(params, ContractorOptInParam.class);
		if (!Test.isRunningTest()) {
			GpCrmI_TestUtils.createOptInPlatformEvent(param.accountId);
		}
	}

	@AuraEnabled
	public static GpCrmI_SelfServeResult doCreateSelfServe(String params) {
		System.debug(params);
		String email = GpCrmI_FakeDataGenerator.getRandomEmail();
		SelfServeParam param = (SelfServeParam) System.JSON.deserialize(params, SelfServeParam.class);
		GpCrmI_SelfServeResult result = new GpCrmI_SelfServeResult();
		if (!Test.isRunningTest()) {
			GpCrmI_SelfServePayload payload = GpCrmI_TestUtils.generatePayload(
				email,
				param.companyName,
				param.currencyName
			);
			payload.autoUpdate = true;
			result = GpCrmI_SelfServeHelper.processPayload(payload);
		}
		return result;
	}

	@AuraEnabled
	public static void createOpportunityWithParams(String params) {
		Params pParams = parse(params);
		System.debug('createOpportunityWithParams: ' + params);
		Boolean withQuote = pParams.withQuote != null && pParams.withQuote.equals('yes') ? true : false;
		Boolean withMsa = pParams.withMsa != null && pParams.withMsa.equals('yes') ? true : false;
		Boolean withPartner = true;
		Boolean withCompanyAdmin = true;
		Boolean withFileMSA = true;
		Boolean existingBusiness = pParams.newOrExistingBusiness != null &&
			pParams.newOrExistingBusiness.equals('existingBusiness')
			? true
			: false;
		String currencyName = pParams.currencyName; // USD, AUD, CAD, etc
		String paymentMethod = pParams.paymentMethod; // Wire, BACS, ACH, etc
		String msaType = pParams.msaType; // MSA, MSA - Ireland, etc
		String pricingModel = pParams.pricingModel;
		String accountId = pParams.accountId;
		//if(!Test.isRunningTest()){
		/*GpCrmI_TestUtils.createOpportunity(GpCrmI_FakeDataGenerator.getRandomCompany(), withQuote, withPartner, withCompanyAdmin,
		 existingBusiness, currencyName, paymentMethod, pricingModel, accountId);*/

		String companyName = GpCrmI_FakeDataGenerator.getRandomCompany();
		Account acc;
		if (accountId == null) {
			acc = createAccount(companyName, currencyName, pricingModel, paymentMethod);
		} else {
			acc = [SELECT Id FROM Account WHERE Id = :accountId LIMIT 1];
		}

		Contact contact = createContact(acc.Id);
		Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = 'Universal Price Book' LIMIT 1];

		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = createOpportunity(companyName, mainRecordTypeId, acc.Id, priceBook.id, contact);

		createQuote(opp.Id);
		OpportunityContactRole championContact = addContactRole('Champion', contact.Id, opp.Id);
		OpportunityContactRole economicBuyerContact = addContactRole('Economic Buyer', contact.Id, opp.Id);

		//}
	}

	public static Account createAccount(
		String name,
		String currencyIsoCode,
		String pricingModel,
		String paymentMethod
	) {
		String gppLegalEntity = GpCrmI_Utils.getGPLegalEntityFromIsoCode(currencyIsoCode);

		String countryName = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(currencyIsoCode);

		Country__c country = [SELECT Id FROM Country__c WHERE Name = :countryName LIMIT 1];

		//In below line Country_Record__c = countryRecord.Id is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Account is linked to an Country.
		Account acc = new Account(
			Name = name,
			Client_Legal_Entity_Name__c = name,
			CurrencyIsoCode = currencyIsoCode,
			Phone = Integer.valueOf((Math.random() * 1000)) +
				'' +
				Integer.valueOf((Math.random() * 1000)) +
				' ' +
				Integer.valueOf((Math.random() * 1000)),
			Account_Type_Defined__c = 'Public',
			Website = 'https://www.google.com',
			Top_Level_Industry__c = 'Other',
			Proffesional_Account_Manager__c = UserInfo.getUserId(),
			OwnerId = UserInfo.getUserId(),
			Pricing_Model__c = pricingModel,
			//DNBoptimizer__DNB_D_U_N_S_Number__c  = 'CLeCVCXt', DNBI__DnB_DUNS_NO__c = 'whjNuOZc', Is_GP_Recruit_Customer__c = false,
			DNBI__DnB_Status__c = 'Completed',
			DNBI__DnB_Application_ID__c = 'test' + Math.random(),
			Industry = 'Transportation',
			GP_Legal_Entity__c = gppLegalEntity,
			Payment_Method__c = paymentMethod,
			Country_Record__c = country.Id,
			Refundable_deposit_in_months__c = 6.0,
			Customer_Adoption_Manager__c = UserInfo.getUserId()
		);

		acc.BillingCity = GpCrmI_BillingAddressUtils.getBillingCityFromIsoCode(currencyIsoCode);
		acc.BillingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(currencyIsoCode);
		acc.BillingCountryCode = GpCrmI_BillingAddressUtils.getBillingCountryCodeFromIsoCode(currencyIsoCode);
		acc.BillingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode(currencyIsoCode);
		acc.BillingStreet = GpCrmI_BillingAddressUtils.getBillingStreetFromIsoCode(currencyIsoCode);
		acc.BillingPostalCode = GpCrmI_BillingAddressUtils.getBillingPostalCodeFromIsoCode(currencyIsoCode);
		acc.HR_System__c = 'ADP';
		acc.North_American_Payroll_System__c = 'ADP';
		acc.Global_Payroll_System__c = 'ADP';
		acc.Applicant_Tracking_Platform__c = 'ADP';

		insert acc;
		return acc;
	}

	public static Contact createContact(Id acctId) {
		Contact contact = new Contact(
			LastName = 'Lorem',
			FirstName = 'Ipsum',
			Email = 'ipsumhjkasy36789@admin.com',
			AccountId = acctId,
			Title = 'Tester',
			MailingCountry = 'United States',
			MailingState = 'New York',
			Phone = '1290456739',
			Mobile_Phone__c = '7585367891'
		);
		insert contact;
		return contact;
	}

	public static Opportunity createOpportunity(
		String oppName,
		Id recordTypeId,
		Id accId,
		Id priceBookId,
		Contact contact
	) {
		Opportunity opp = new Opportunity(
			Name = oppName,
			AccountId = accId,
			RecordTypeId = recordTypeId,
			StageName = 'Discovery & Value Setting',
			DNBI__DnB_Application_ID__c = 'abc',
			DNBI__DnB_Status__c = 'Completed',
			CloseDate = Date.today(),
			SAL_by_Sales__c = 'yes',
			Required_Detail_on_Win_Loss__c = 'test',
			Type = 'New Business',
			Existing_Business_Deal_Classification__c = '',
			Customer_Advocate_Source__c = 'Discount Provided',
			ADP_Lead_Source__c = 'ADP Canada',
			Pricebook2Id = priceBookId,
			NCA_Is_customer_ready_to_send_an_offer__c = 'yes',
			Competitors_Involved__c = 'yes',
			NCA_Has_new_hire_candidate_been_selected__c = 'yes',
			NCA_Is_new_hire_a_current_contractor__c = 'no',
			NCA_Is_new_hire_working_with_customer__c = 'yes',
			NCANeed_to_onboard_for_less_than_10_day__c = 'yes',
			NCA_Strategic_account__c = 'yes',
			Need_Background__c = 'no',
			Immediate_Headcount__c = '1',
			M_A__c = '1',
			Any_specific_terms__c = '1',
			Headcount__c = '1',
			Expected_Onboarding_Date__c = Date.today(),
			Are_we_recognizing_seniority__c = '1',
			Any_specific_discounts__c = '1',
			Provide_Supplemental_benefits__c = '1',
			CurrencyIsoCode = 'USD',
			Contracting_Country__c = 'United States',
			Contracting_Currency__c = 'USD',
			OwnerId = UserInfo.getUserId(),
			Customer_Company_Admin__c = contact.Id,
			Location_Customer_Company_Admin__c = contact.MailingCountry,
			LeadSource = 'ABM',
			NextStep = 'test oppty',
			Engagement_Type__c = 'Inbound',
			Post_Sale_Survey_Response_Received__c = true,
			Metrics__c = 'Increase revenue in 50% in 2 years',
			Economic_Buyer__c = 'Jonathan E.',
			Decision_Criteria__c = 'Meeting with CEO',
			Decision_Process__c = 'Analyze Proposal > See Benefits',
			Paper_Process__c = 'Proposal, MA',
			Identified_Pain__c = 'Cannot hire professionals in Brazil',
			Champion__c = 'Timothy K.',
			Competition__c = 'X Company'
		);
		insert opp;
		return opp;
	}

	public static SBQQ__Quote__c createQuote(Id opptyId) {
		Opportunity opp = [
			SELECT
				Contracting_Country__c,
				Account.Client_Legal_Entity_Name__c,
				Type,
				AccountId,
				Account.GP_Legal_Entity__c,
				Account.Contracting_Country__c,
				Account.Payment_Method__c,
				Account.CurrencyIsoCode,
				Account.Pricing_Model__c
			FROM Opportunity
			WHERE Id = :opptyId
		];

		SBQQ__Quote__c quote = new SBQQ__Quote__c(
			SBQQ__Opportunity2__c = opptyId,
			SBQQ__Primary__c = true,
			SBQQ__StartDate__c = Date.today().addDays(6),
			CurrencyIsoCode = opp.Account.CurrencyIsoCode,
			Pricing_Model__c = opp.Account.Pricing_Model__c,
			Contracting_Country__c = opp.Contracting_Country__c,
			SBQQ__Account__c = opp.AccountId,
			Contracting_Currency__c = opp.Account.CurrencyIsoCode,
			Refundable_deposit_in_months__c = 3,
			SBQQ__SubscriptionTerm__c = 12,
			Invoices_withdrawal_type__c = 'Wire',
			Contracting_Region__c = 'Americas',
			Payment_Terms__c = '3',
			Payment_Method__c = opp.Account.Payment_Method__c,
			MA_Effective_Date__c = Date.today(),
			Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c
		);

		String pricingModel = opp.Account.Pricing_Model__c;
		Boolean isMeridian = pricingModel.toLowerCase().startsWith('meridian');
		Boolean isContractorOnly = pricingModel.toLowerCase().startsWith('contractor only');
		Boolean isExistingBusiness = opp.Type == 'Existing Business';

		if (!isExistingBusiness) {
			String hex = EncodingUtil.convertToHex(Crypto.generateAesKey(128)).substring(0, 12);
			quote.Docu_Envelope_ID__c = '7e5bd754-357b-4f7b-b368-' + hex;
		}

		if (isMeridian) {
			if (isExistingBusiness) {
				quote.Sub_Type__c = 'Meridian Renegotiation';
			} else {
				quote.Sub_Type__c = 'Meridian Quote';
			}
		} else {
			if (isExistingBusiness) {
				quote.Sub_Type__c = 'Enterprise Expansion';
			} else {
				quote.Sub_Type__c = 'Legacy';
			}

			if (isContractorOnly) {
				quote.Sub_Type__c = 'Meridian Quote';
			}

			// this fields makes the CPQ 1 products appear when clicking on "Edit products"
			quote.SBQQ__QuoteProcessId__c = getDefaultQuoteProcessId();
		}

		insert quote;
		return quote;
	}

	public static Id getDefaultQuoteProcessId() {
		List<SBQQ__QuoteProcess__c> records = [SELECT Id, Name FROM SBQQ__QuoteProcess__c ORDER BY CreatedDate LIMIT 1];
		if (records.size() == 0) {
			//SBQQ__QuoteProcess__c process= createRandomQuoteProcess(True);
			//return process.Id;
			throw new GpCrmI_Exception('no SBQQ__QuoteProcess__c found');
		}
		return records.get(0).Id;
	}

	public static OpportunityContactRole addContactRole(String roleType, Id contactId, Id oppId) {
		OpportunityContactRole contactRole = new OpportunityContactRole(
			ContactId = contactId,
			OpportunityId = oppId,
			Role = roleType
		);
		insert contactRole;
		return contactRole;
	}

	@AuraEnabled
	public static List<Opportunity> getLatestOpportunities() {
		return [
			SELECT
				Id,
				Type,
				Name,
				StageName,
				CreatedDate,
				Account.Name,
				Account.Pricing_Model__c,
				AccountId,
				SBQQ__PrimaryQuote__c,
				SBQQ__PrimaryQuote__r.Name,
				CreatedBy.Name,
				SBQQ__PrimaryQuote__r.Pricing_Model__c,
				Contracting_Country__c,
				DNBI__DnB_Status__c
			FROM Opportunity
			ORDER BY CreatedDate DESC
			LIMIT 25
		];
	}

	private static void doUpdateCreditCheck(String opptyName, String statusName) {
		List<Opportunity> opps = [
			SELECT Id, DNBI__DnB_Status__c
			FROM Opportunity
			WHERE name = :opptyName
			ORDER BY DNBI__DnB_Status__c DESC
			LIMIT 1
		];
		if (opps != null && opps.size() > 0) {
			Opportunity opp = opps.get(0);
			opp.DNBI__DnB_Status__c = statusName;
			update opp;
		}
	}

	@AuraEnabled
	public static void doCreditCheckReview(String opptyName) {
		doUpdateCreditCheck(opptyName, 'Further Review Required');
	}

	@AuraEnabled
	public static void doCreditCheckApproved(String opptyName) {
		doUpdateCreditCheck(opptyName, 'Approved');
	}

	@AuraEnabled
	public static void doCreditCheckCompleted(String opptyName) {
		doUpdateCreditCheck(opptyName, 'Completed');
	}

	@AuraEnabled
	public static void doCreditCheckDeclined(String opptyName) {
		doUpdateCreditCheck(opptyName, 'Declined');
	}

	@AuraEnabled
	public static List<Opportunity> doFindCpq1Candidates() {
		return [
			SELECT Id, Name, AccountId, Account.Name, Account.CurrencyIsoCode, CurrencyIsoCode, Account.Pricing_Model__c
			FROM Opportunity
			WHERE
				Type = 'Existing Business'
				AND IsWon = TRUE
				AND (Account.Pricing_Model__c = 'Enterprise'
				OR Account.Pricing_Model__c = 'Standard'
				OR Account.Pricing_Model__c = 'Contractor only')
			ORDER BY Account.Pricing_Model__c, createdDate DESC
			LIMIT 100
		];
	}
}