//
//
//  To run an e2e test open one of those:
//  -> https://demo.globalization-partners.us/selfserve/register
//  -> https://uat.release.globalization-partners.us/selfserve/register
//
//  You have to use https://mailosaur.com/ to use a random email. Do the login with SSO
//
//  User's Flow:
//  - The customer creates a user through https://[ENV_URL]/selfserve/register
//  - The customer clicks on "Verify company information" and submits the necessary information we need through GpCrmI_SelfServePayload.
//  - This request creates the account, the contact and the oppportunity as open
//  - The message "We are creating your account. Please check again later." is displayed to the user
//  - Once the three objects are created, the cusomer will move forward through the wizard to provide more info.
//  - Once the extra info is submited, we received a second requet to update the Account, Contact and Opportunity.
//  - The oppty is updated with the info provided by the user.
//  	- We set here oppt.RunCreditCheck__c=true to trigger the Credit Check
//  	- The Quote and the quote line are created
//  - Once the credit check is executed:
//    	- if it is approved, the oppty is closed as won
//    	- if it is NOT approved, the oppty is keeps open awaiting for a manual credit check review
//    		- if after the manual review the credit check is approved, the oppty is closed as won
//    		- if after the manual review the credit check is NOT approved the oppty is closed as lost manually by a human
//
//  Tech details:
//  When oppt.RunCreditCheck__c is true -> the flow
//  When the credit check is approved (opp.DNBI__DnB_Status__c) the trigger GpCrmI_SelfServeCreditCheck calls this class to close the oppty as won
//
//  opp.DNBI__DnB_Status__c keeps th credit check status:
//  	- Approved
//  	- Completed
//  	- Further Review Required
//  	- Declined
//
//  Reelated flows:
//  - CPQ_2_GP_Contractor (deactivated as part of this redesign)
//  - SelfServe_Update_Opportunity_Before_Save. It closes the oppty when the credit check is approved. (deactivated as part of redesign)
//  - UpdateDNBStatus (it sets several DnB fields on the Account record)
//  - Process builder: CPQ_Quote (deactivated) // TODO see if can be deactivated forever on all envs
//  - Process builder: DE_Marketing_Ops (deactivated) // TODO see if can be deactivated forever on all envs
//  - Proces builder: Customer_Advocate_Source (deactivated) // TODO see if can be deactivated forever on all envs
//  - Flow: Update_Quote_in_before_insert (deactivated) // TODO see if can be deactivated forever on all envs
//  - Flow: Closed_won_to_Client_Partner (executed when the oppty is closed as won)
//  - Flow: Populating_Date_Last_MA_Signed_c (poplates that field in the Account object from the the value in the quote)
//
//  To test from Salesforce:
//   String email = GpCrmI_FakeDataGenerator.getRandomEmail();
//   String companyName = GpCrmI_FakeDataGenerator.getRandomCompany();
//   GpCrmI_SelfServePayload payload = GpCrmI_TestUtils.generatePayload(email, companyName, 'USD');
//   payload.autoUpdate = true;
//   GpCrmI_SelfServeResult result = GpCrmI_SelfServeHelper.processPayload(payload);
//
public class GpCrmI_SelfServeHelper {
	private static final String DEFAULT_OWNER_NAME = 'Marketing Operations';
	private static final String CONTACT_PROFESSIONAL_RT = 'Professional';
	private static final String LOG_PROCESS_NAME = 'SelfServe';

	public static GpCrmI_SelfServeResult processPayload(GpCrmI_SelfServePayload payload) {
		if (payload.accountId == null) {
			GpCrmI_Logger.info(
				'Self serve process started. Company name: ' + payload.companyName + ' Email: ' + payload.email,
				'Account',
				LOG_PROCESS_NAME
			);
		} else {
			GpCrmI_Logger.info(
				'Self serve update. Company name: ' + payload.companyName + ' Email: ' + payload.email,
				payload.accountId,
				'Account',
				LOG_PROCESS_NAME
			);
		}

		GpCrmI_SelfServeResult result = new GpCrmI_SelfServeResult();
		validatePayload(payload);
		Id ownerId = getDefaultOwnerId();
		Id priceBookId = getPriceBookId(payload.currencyIsoCode);
		Account account = processAccount(payload, ownerId);
		Contact contact = processContact(payload, account.Id);
		Opportunity oppty = processOpportunity(payload, account, priceBookId, contact.Id, ownerId);

		if (payload.opportunityId != null || (payload.autoUpdate != null && payload.autoUpdate)) {
			payload.opportunityId = oppty.Id;
			// update the oppty in order trigger the flow that creates the quote and close the oppty as won
			processOpportunity(payload, account, priceBookId, contact.Id, ownerId);
		}

		result.accountId = account.Id;
		result.contactId = contact.Id;
		result.opportunityId = oppty.Id;
		result.message = 'success';
		result.opportunityStageName = getOpportunity(oppty.Id).StageName;
		Account accCreated = getAccount(account.Id);
		if (accCreated.Partner__c != null) {
			result.partnerId = accCreated.Partner__c;
			result.partnerName = accCreated.Partner__r != null ? accCreated.Partner__r.Name : null;
		}

		return result;
	}

	private static Opportunity getOpportunity(Id opptyId) {
		return [
			SELECT
				Id,
				StageName,
				DNBI__DnB_Status__c,
				Account.Client_Legal_Entity_Name__c,
				Contracting_Country__c,
				Contracting_Currency__c,
				Contracting_Region__c,
				CurrencyIsoCode,
				Pricebook2Id,
				SBQQ__PrimaryQuote__c,
				Required_Detail_on_Win_Loss__c,
				SBQQ__PrimaryQuote__r.MA_Effective_Date__c
			FROM Opportunity
			WHERE Id = :opptyId
		];
	}

	public static void validatePayload(GpCrmI_SelfServePayload payload) {
		String error = '';
		if (payload.companyName == null)
			error += 'companyName is required. ';
		if (payload.currencyIsoCode == null)
			error += 'currencyIsoCode is required. ';
		if (payload.email == null)
			error += 'email is required. ';
		if (payload.lastName == null)
			error += 'lastName is required. ';
		if (payload.billingCountry == null)
			error += 'billingCountry is required. ';
		// there are more required fields for billing address but depend on every country. We don't want to duplicate business logic,
		// worst case scenario, the VR will catch it

		if (error.length() > 0)
			throw new GpCrmI_Exception(error);
	}

	public static Account processAccount(GpCrmI_SelfServePayload payload, Id ownerId) {
		Account account = new Account();
		account.Name = payload.companyName;
		account.Phone = payload.phoneNumber;
		account.BillingCity = payload.billingCity;
		account.BillingCountry = payload.billingCountry;
		account.BillingCountryCode = GpCrmI_Utils.getIsoCodeByCountryName(payload.billingCountry);
		account.BillingPostalCode = payload.billingPostalCode;
		account.BillingState = payload.billingState;
		account.BillingStreet = payload.billingStreet;
		account.CurrencyIsoCode = payload.currencyIsoCode;
		if (payload.accountId != null) {
			account.Id = payload.accountId;
			update account;
		} else {
			account.Client_Legal_Entity_Name__c = payload.companyName;
			account.Is_GP_Contractor_Customer__c = true;
			account.Phone = payload.phoneNumber;
			account.Top_Level_Industry__c = 'Other';
			account.Industry = account.Top_Level_Industry__c;
			account.Type = 'Prospect';
			account.CreatedById = ownerId; //Audit Fields permission set needs to be assigned in order to work this assignment
			account.OwnerId = ownerId;
			account.Payment_Method__c = 'Wire';
			account.Pricing_Model__c = 'Contractor only';
			insert account;
		}
		validateAccount(account.Id);
		return account;
	}

	public static Contact processContact(GpCrmI_SelfServePayload payload, Id accountId) {
		Contact contact;

		List<Contact> contacts = [
			SELECT Id, AccountId, Email, FirstName, LastName, Job_Function__c
			FROM Contact
			WHERE Email = :payload.email AND AccountId = :accountId AND RecordType.DeveloperName != :CONTACT_PROFESSIONAL_RT
			LIMIT 1
		];
		if (contacts.size() > 0) {
			contact = contacts.get(0);
		} else {
			contact = new Contact();
		}
		contact.AccountId = accountId;
		contact.Email = payload.email;
		contact.FirstName = payload.firstName != null ? payload.firstName.split('@')[0] : null;
		contact.LastName = payload.lastName != null ? payload.lastName.split('@')[0] : null;
		contact.Job_Function__c = payload.jobFunction;
		upsert contact;

		return contact;
	}

	public static Opportunity processOpportunity(
		GpCrmI_SelfServePayload payload,
		Account account,
		Id priceBookId,
		Id contactId,
		Id ownerId
	) {
		if (payload.opportunityId != null) {
			return updateOpportunity(payload);
		} else {
			return createOpportunity(payload, account, priceBookId, contactId, ownerId);
		}
	}

	public static Id getPriceBookId(String currencyIsoCode) {
		List<PricebookEntry> results = [
			SELECT Id, Pricebook2Id, CurrencyIsoCode, Minimum_Monthly_Service_Fee__c, Product2Id, Product2.Contractor__c
			FROM PricebookEntry
			WHERE
				Product2.ProductCode = 'GP_CONTRACTOR'
				AND CurrencyIsoCode = :currencyIsoCode
				AND Pricebook2.Default_Price_Book__c = TRUE
		];
		if (results.size() > 0)
			return results.get(0).Pricebook2Id;
		else
			throw new GpCrmI_Exception('pricebook not found by currency iso code: ' + currencyIsoCode);
	}

	public static Id getDefaultOwnerId() {
		return getOwnerIdByName(DEFAULT_OWNER_NAME);
	}

	public static Id getOwnerIdByName(String name) {
		List<User> results = [SELECT Id FROM User WHERE Name = :name];
		if (results.size() > 0)
			return results.get(0).Id;
		else
			throw new GpCrmI_Exception('owner user not found by the name ' + name);
	}

	private static Id getPartnerId(GpCrmI_SelfServePayload payload) {
		if (payload.partnerName == null)
			return null;
		if (payload.partnerName == 'iris') {
			return '0010W00002cOtUjQAK';
		} else if (payload.partnerName == 'paychex') {
			return '001d0000027OkyDAAS';
		} else {
			throw new GpCrmI_Exception('not supported partner supported: ' + payload.partnerName);
		}
	}

	private static Account getAccount(Id accId) {
		if (accId == null)
			return null;
		List<Account> results = [
			SELECT Id, Name, Partner__c, Partner__r.Name, Date_Last_MA_Signed__c
			FROM Account
			WHERE Id = :accId
		];
		if (results.size() > 0)
			return results.get(0);
		else
			return null;
	}

	private static void validatePartner(Id accId) {
		Account acc = getAccount(accId);
		if (acc == null)
			throw new GpCrmI_Exception('Self Serve. Not partner found by id: ' + accId);
	}

	public static void validateAccount(Id accountId) {
		// make sure the flow "Account_GP_Legal_Entity_assignment" assigned the GP Legal Entity properly
		// otherwise there will be issues ahead in the Contractor process
		Account account = [SELECT Id, Country_Record__c, GP_Legal_Entity__c FROM Account WHERE Id = :accountId];
		if (account.Country_Record__c == null)
			throw new GpCrmI_Exception('Country_Record__c field was not assigned for the account: ' + account.Id);
		if (account.GP_Legal_Entity__c == null)
			throw new GpCrmI_Exception('GP_Legal_Entity__c field was not assigned for the account: ' + account.Id);
	}

	public static Opportunity createOpportunity(
		GpCrmI_SelfServePayload payload,
		Account account,
		Id priceBookId,
		Id contactId,
		Id ownerId
	) {
		RecordType selfServeRecordType = [
			SELECT Id
			FROM RecordType
			WHERE SobjectType = 'Opportunity' AND Name = 'Self Serve'
		];

		Opportunity oppty = new Opportunity();
		// follow the same name convention as Contractor Opt-in and Country Expansion
		oppty.Name = account.Name + ' - Self Serve - ' + DateTime.now() + ' GMT';
		oppty.AccountId = account.Id;
		//oppty.Pricing_Model__c = 'Contractor only'; // is a formula field
		oppty.CloseDate = Date.today();
		oppty.Contracting_Country__c = account.BillingCountry;
		oppty.Contracting_Currency__c = account.CurrencyIsoCode;
		oppty.CurrencyIsoCode = account.CurrencyIsoCode;
		oppty.LeadSource = 'Self Serve';
		oppty.Location_Customer_Company_Admin__c = account.BillingCountry;
		oppty.Pricebook2Id = priceBookId;
		oppty.RecordTypeId = selfServeRecordType.Id;
		oppty.StageName = 'Discovery & Value Setting';
		oppty.CreatedById = ownerId;
		oppty.OwnerId = ownerId;
		oppty.Competitors_Involved__c = 'No';
		oppty.Customer_Company_Admin__c = contactId;
		oppty.Required_Detail_on_Win_Loss__c = 'Self Serve';
		oppty.What_is_your_primary_product_interest__c = 'G-P Contractor';

		Id partnerId = getPartnerId(payload);

		if (partnerId != null) {
			if (Test.isRunningTest()) {
				// the partner is being assigned by id but during unit tests we cannot do that so we assign one
				// that we assume the tests has previously created
				Account acc = [SELECT Id FROM Account WHERE Name = 'partner account'];
				partnerId = acc.Id;
			} else {
				validatePartner(partnerId);
			}

			oppty.Partner2__c = partnerId;
		}

		insert oppty;
		return oppty;
	}

	public static void onCreditCheckApproved(Id opptyId) {
		Opportunity opp = getOpportunity(opptyId);
		try {
			Account acc = getAccount(opp.AccountId);
			acc.Date_Last_MA_Signed__c = opp.SBQQ__PrimaryQuote__r.MA_Effective_Date__c;
			update acc;

			opp.Required_Detail_on_Win_Loss__c = 'SelfServe AutoWon opportunity';
			opp.StageName = 'Closed Won';
			update opp;
			GpCrmI_Logger.info('oppty closed as fon as part of self serve', opp.id, 'Opportunity', LOG_PROCESS_NAME);
		} catch (Exception e) {
			GpCrmI_Logger.error(
				'error closing won oppty as part of self serve flow. ' + e.getMessage(),
				'Opportunity',
				LOG_PROCESS_NAME,
				opp.Id,
				true
			);
		}
	}

	// Get_Parent_Product_of_Bundel
	private static Product2 getContractorProduct() {
		// the CPQ 2.0 contractor product
		List<Product2> records = [
			SELECT Id
			FROM Product2
			WHERE ProductCode = 'GP_CONTRACTOR'
			LIMIT 1
		];
		if (records.size() > 0)
			return records.get(0);
		else
			throw new GpCrmI_Exception('No product found with the product code "GP_CONTRACTOR"');
	}

	// Get_Pricebook_Entry_Record
	public static PricebookEntry getPriceBookEntry(String currencyIsoCode, Id pricebook2Id, Id product2Id) {
		List<PricebookEntry> results = [
			SELECT
				Id,
				Minimum_Monthly_Service_Fee__c,
				Product2.Contractor__c,
				Monthly_Fee_Standard__c,
				Monthly_Service_Fee__c,
				Product2.Description,
				Product2.SBQQ__PricingMethod__c,
				Product2.SBQQ__SubscriptionType__c,
				Product2Id
			FROM PricebookEntry
			WHERE
				IsActive = TRUE
				AND Pricebook2Id = :pricebook2Id
				AND Product2Id = :product2Id
				AND CurrencyIsoCode = :currencyIsoCode
		];
		if (results.size() > 0)
			return results.get(0);
		else
			throw new GpCrmI_Exception('pricebook entry not found: ' + currencyIsoCode);
	}

	// Quote_Line_Record_Creator
	private static SBQQ__Quote__c createQuote(Opportunity opp) {
		SBQQ__Quote__c quote = new SBQQ__Quote__c();
		quote.Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c;
		quote.Contracting_Country__c = opp.Contracting_Country__c;
		quote.CurrencyIsoCode = opp.CurrencyIsoCode;
		quote.Contracting_Currency__c = opp.Contracting_Currency__c;
		quote.Contracting_Region__c = opp.Contracting_Region__c;
		quote.Is_GP_Contractor_Customer__c = true;
		quote.SBQQ__Account__c = opp.AccountId;
		quote.SBQQ__Opportunity2__c = opp.Id;
		quote.SBQQ__Primary__c = true;
		quote.SBQQ__PricebookId__c = opp.Pricebook2Id;

		// TODO check the following default values
		quote.MA_Effective_Date__c = Date.today();
		quote.Payment_Method__c = 'Wire';
		quote.Pricing_Model__c = 'Contractor only';
		quote.SBQQ__StartDate__c = Date.newInstance(2023, 1, 1); // TODO the old flow does this, PLEASE CHECK
		quote.SBQQ__Status__c = 'Accepted';
		quote.SBQQ__SubscriptionTerm__c = 10;
		quote.Sub_Type__c = 'Meridian Quote';

		insert quote;
		return quote;
	}

	// Quote_Line_Record_Creator
	private static SBQQ__QuoteLine__c createQuoteLine(PricebookEntry entry, Id quoteId) {
		SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
		line.Contractor__c = entry.Product2.Contractor__c;
		line.Min_Monthly_Service_Fee_Original__c = entry.Minimum_Monthly_Service_Fee__c;
		line.Monthly_Fee_Standard__c = entry.Monthly_Fee_Standard__c;
		line.Monthly_Fee_Total__c = entry.Monthly_Fee_Standard__c;
		line.Monthly_Service_Fee_Original__c = entry.Monthly_Service_Fee__c;
		line.Original_Monthly_Total_Fee__c = entry.Monthly_Fee_Standard__c;
		line.ProductPriceModel__c = 'Meridian Prime';
		line.SBQQ__Description__c = entry.Product2.Description;
		line.SBQQ__Number__c = 1;
		line.SBQQ__PricebookEntryId__c = entry.Id;
		line.SBQQ__PricingMethod__c = entry.Product2.SBQQ__PricingMethod__c;
		line.SBQQ__ProductSubscriptionType__c = entry.Product2.SBQQ__SubscriptionType__c;
		line.SBQQ__Product__c = entry.Product2Id;
		line.SBQQ__Quantity__c = 1;
		line.SBQQ__Quote__c = quoteId;
		line.SBQQ__SubscriptionScope__c = 'Quote';
		line.SBQQ__SubscriptionType__c = entry.Product2.SBQQ__SubscriptionType__c;
		insert line;
		return line;
	}

	private static List<SBQQ__QuoteLine__c> createQuoteLinesFromProductOptions(
		List<SBQQ__ProductOption__c> productOptions,
		Opportunity opp,
		Id quoteId,
		Id parentQuoteLineId
	) {
		List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();

		// iterate_over_product_options
		for (SBQQ__ProductOption__c productOption : productOptions) {
			// Get_Price_book_Entry_Record
			PricebookEntry entry = getPriceBookEntry(
				opp.CurrencyIsoCode,
				opp.Pricebook2Id,
				productOption.SBQQ__OptionalSKU__c
			);

			// Create_and_Assign_values_to_Quote_Line
			SBQQ__QuoteLine__c quoteLine = new SBQQ__QuoteLine__c();
			quoteLine.Contractor__c = entry.Product2.Contractor__c;
			quoteLine.Min_Monthly_Service_Fee_Original__c = entry.Minimum_Monthly_Service_Fee__c;
			quoteLine.Monthly_Fee_Standard__c = entry.Monthly_Fee_Standard__c;
			quoteLine.Monthly_Fee_Total__c = entry.Monthly_Fee_Standard__c;
			quoteLine.Monthly_Service_Fee_Original__c = entry.Monthly_Service_Fee__c;
			quoteLine.Original_Monthly_Total_Fee__c = entry.Monthly_Fee_Standard__c;
			quoteLine.ProductPriceModel__c = 'Meridian Prime';
			quoteLine.SBQQ__Description__c = entry.Product2.Description;
			quoteLine.SBQQ__Number__c = 1; // TODO check, it should be incremental because we are iterating
			quoteLine.SBQQ__PricebookEntryId__c = entry.Id;
			quoteLine.SBQQ__PricingMethod__c = entry.Product2.SBQQ__PricingMethod__c;
			quoteLine.SBQQ__ProductSubscriptionType__c = entry.Product2.SBQQ__SubscriptionType__c;
			quoteLine.SBQQ__Product__c = entry.Product2Id;
			quoteLine.SBQQ__Quantity__c = 1;
			quoteLine.SBQQ__Quote__c = quoteId;
			quoteLine.SBQQ__SubscriptionScope__c = 'Quote';
			quoteLine.SBQQ__SubscriptionType__c = entry.Product2.SBQQ__SubscriptionType__c;
			quoteLine.SBQQ__RequiredBy__c = parentQuoteLineId;
			quoteLine.SBQQ__ProductOption__c = productOption.Id;

			quoteLines.add(quoteLine);
		}

		// insert_Product_Option_Quote_Lines
		insert quoteLines;
		return quoteLines;
	}

	// Product2 id
	// Get_Product_Options
	private static List<SBQQ__ProductOption__c> getProductOptions(Id productId) {
		// no product options is a valid scenario
		return [SELECT Id, SBQQ__OptionalSKU__c FROM SBQQ__ProductOption__c WHERE SBQQ__ConfiguredSKU__c = :productId];
	}

	//
	public static Opportunity updateOpportunity(GpCrmI_SelfServePayload payload) {
		Opportunity oppty = getOpportunity(payload.opportunityId);
		oppty.Id = payload.opportunityId;
		oppty.Contracting_Currency__c = payload.currencyIsoCode;
        if(!Test.isRunningTest())
			oppty.RunCreditCheck__c = true;
		oppty.Contracting_Country__c = payload.billingCountry;
		if (payload.contactId != null)
			oppty.Customer_Company_Admin__c = payload.contactId;

		SBQQ__Quote__c quote = createQuoteAndQuoteAndQuoteLine(oppty);

		oppty.StageName = 'Proposal';
		oppty.SBQQ__PrimaryQuote__c = quote.Id;

		update oppty;

		return oppty;
	}

	private static SBQQ__Quote__c createQuoteAndQuoteAndQuoteLine(Opportunity opp) {
		SBQQ__Quote__c quote = createQuote(opp);

		Product2 contractorProduct = getContractorProduct();
		PricebookEntry pricebookEntry = getPriceBookEntry(opp.CurrencyIsoCode, opp.Pricebook2Id, contractorProduct.Id);
		SBQQ__QuoteLine__c quoteLine = createQuoteLine(pricebookEntry, quote.Id);

		List<SBQQ__ProductOption__c> productOptions = getProductOptions(contractorProduct.Id);

		List<SBQQ__QuoteLine__c> lineOptions = createQuoteLinesFromProductOptions(
			productOptions,
			opp,
			quote.Id,
			quoteLine.id
		);

		return quote;
	}
}