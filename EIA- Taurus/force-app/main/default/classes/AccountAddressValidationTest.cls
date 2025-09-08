/**
 * @description       :
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-10-2025
 * @last modified by  : Maciej Konczal
 **/
@IsTest(IsParallel=true)
public class AccountAddressValidationTest {
	@TestSetup
	static void makeData() {
		insert new Country__c(
			ISO_2_Code__c = 'US',
			GP_Legal_Entity__c = 'Globalization Partners LLC',
			Local_Currency__c = 'USD',
			ZipCodeRegExp__c = '^\\d{5}(-\\d{4})?$',
			IsCityMandatory__c = true,
			IsStateMandatory__c = true,
			IsStreetMandatory__c = true,
			IsZipCodeMandatory__c = true,
			AllowOnlyListedStates__c = true,
			EnableValidtionBeforeInsert__c = true,
			EnableValidtionBeforeUpdate__c = true,
			Continent__c = 'Europe',
			ValidateZipCode__c = true,
			ZipCodeFailMessage__c = 'error',
			Name = 'United States'
		);

		Account acc = new Account(
			Name = 'Acc1',
			BillingCountry = 'United States',
			BillingCountryCode = 'US',
			BillingStreet = '44st',
			BillingCity = 'New York',
			BillingState = 'New York',
			BillingPostalCode = '12345-6789',
			Top_Level_Industry__c = 'Consumer Products',
			Industry = 'Administration of Human Resource Programs',
			Client_Legal_Entity_Name__c = 'test',
			Type = 'Client',
			Pricing_Model__c = Consts.ACCOUNT.PRICING_MODEL.ENTERPRISE
		);
		AccountTriggerHandler.ACCOUNT_TRIGGER_ENABLED = false;
		insert acc;
		AccountTriggerHandler.ACCOUNT_TRIGGER_ENABLED = true;
	}

	@IsTest
	static void validateInvalidStateNoConfigRecords() {
		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(1, errors.size());
		Assert.areEqual(Label.Invalid_Billing_State, String.valueOf(errors[0].getMessage()));
	}

	@IsTest
	static void validateInvalidStateNoConfigRecordsFoundByAlternativeName() {
		List<Country__c> countries = [SELECT Name FROM Country__c];
		countries[0].Name = 'USSSAAAA';
		update countries[0];

		insert new AlternativeCountry__c(OriginalCountry__c = countries[0].Id, Name = 'United States');

		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(1, errors.size());
		Assert.areEqual(Label.Invalid_Billing_State, String.valueOf(errors[0].getMessage()));
	}

	@IsTest
	static void validateInvalidStateNoConfigRecordsSkipDueToExcludedCountries() {
		AccountTriggerHandler.mockExcludedCountries = new List<String>{ 'US' };
		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(0, errors.size());
	}

	@IsTest
	static void validateInvalidStateNoConfigRecordsSkipDueToExcludedAccountTypes() {
		AccountTriggerHandler.mockExcludedAccountTypes = new List<String>{ 'Client' };
		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(0, errors.size());
	}

	@IsTest
	static void validateInvalidStateNoConfigRecordsButNotChecked() {
		skipStatesValidation();

		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(0, errors.size());
	}

	@IsTest
	static void validateInvalidStateConfigRecordsExistMatchByName() {
		List<Country__c> countries = [SELECT Id FROM Country__c];
		insert new State__c(Country__c = countries[0].Id, Name = 'New York', FullIsoCode__c = 'NY');

		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(0, errors.size());
	}

	@IsTest
	static void validateInvalidStateConfigRecordsExistMatchByISOCode() {
		List<Country__c> countries = [SELECT Id FROM Country__c];
		insert new State__c(Country__c = countries[0].Id, Name = 'New York 222', FullIsoCode__c = 'NY');

		Account acc = validateAddress();
		List<Database.Error> errors = acc.getErrors();
		Assert.areEqual(0, errors.size());
	}

	@IsTest
	static void validateMissingCity() {
		// disable state validation and run city mandatory validation
		skipStatesValidation();

		List<Account> accs = [SELECT Id FROM Account];
		accs[0].BillingCity = '';

		Boolean excRaised = false;
		Test.startTest();
		try {
			update accs[0];
		} catch (Exception e) {
			excRaised = true;
			Assert.isTrue(
				e.getMessage().contains(Label.Billing_City_Is_Required),
				'Billing City is required msg should be raised.'
			);
		}
		Test.stopTest();
		Assert.isTrue(excRaised, 'Exception should be raised.');

		// make sure the class AccountTriggerHandler generated a log message
		List<GpCrmI_Log__c> logs = [SELECT Log__c, Summary__c FROM GpCrmI_Log__c];
		Assert.areEqual(1, logs.size(), logs.toString());
		Assert.isNotNull(logs[0].Summary__c, 'summary log is null for the log: ' + logs[0].Log__c);
		Assert.isTrue(
			logs[0].Summary__c.containsIgnoreCase('User'),
			'log summary does not contain User. Full log message: ' + logs[0].Log__c
		);
		Assert.isTrue(
			logs[0].Summary__c.containsIgnoreCase('DT'),
			'log summary does not contain DT. Full log message: ' + logs[0].Log__c
		);
	}

	@IsTest
	static void validateMissingStreet() {
		// disable state validation and run street mandatory validation
		skipStatesValidation();

		List<Account> accs = [SELECT Id FROM Account];
		accs[0].BillingStreet = '';

		Boolean excRaised = false;
		try {
			update accs[0];
		} catch (Exception e) {
			excRaised = true;
			Assert.isTrue(
				e.getMessage().contains(Label.Billing_Street_Is_Required),
				'Billing Street is required msg should be raised.'
			);
		}
		Assert.isTrue(excRaised, 'Exception should be raised.');
	}

	@IsTest
	static void validateZipCodeRegex() {
		// disable state validation and run street mandatory validation
		List<Country__c> countries = [SELECT ZipCodeFailMessage__c FROM Country__c];
		countries[0].AllowOnlyListedStates__c = false;
		update countries[0];

		List<Account> accs = [SELECT Id FROM Account];
		accs[0].BillingPostalCode = '23';

		Boolean excRaised = false;
		try {
			update accs[0];
		} catch (Exception e) {
			excRaised = true;
			Assert.isTrue(
				e.getMessage().contains(countries[0].ZipCodeFailMessage__c),
				'Incorrect zip code error msg should be raised.'
			);
		}
		Assert.isTrue(excRaised, 'Exception should be raised.');
	}

	@IsTest
	static void validateZipCodeRegexOnInsert() {
		// disable state validation and run street mandatory validation
		List<Country__c> countries = [SELECT ZipCodeFailMessage__c FROM Country__c];
		countries[0].AllowOnlyListedStates__c = false;
		update countries[0];

		Account acc = new Account(
			Name = 'Acc23',
			BillingCountry = 'United States',
			BillingCountryCode = 'US',
			BillingStreet = '44st',
			BillingCity = 'New York',
			BillingState = 'New York',
			BillingPostalCode = '23', // invalid code
			Top_Level_Industry__c = 'Consumer Products',
			Industry = 'Administration of Human Resource Programs',
			Client_Legal_Entity_Name__c = 'test',
			Type = Consts.ACCOUNT.TYPE.CLIENT,
			Pricing_Model__c = Consts.ACCOUNT.PRICING_MODEL.ENTERPRISE
		);

		Boolean excRaised = false;
		try {
			insert acc;
		} catch (Exception e) {
			excRaised = true;
			Assert.isTrue(
				e.getMessage().contains(countries[0].ZipCodeFailMessage__c),
				'Incorrect zip code error msg should be raised.'
			);
		}
		Assert.isTrue(excRaised, 'Exception should be raised.');
	}

	private static void skipStatesValidation() {
		List<Country__c> countries = [SELECT AllowOnlyListedStates__c FROM Country__c];
		countries[0].AllowOnlyListedStates__c = false;
		update countries[0];
	}

	private static Account validateAddress() {
		List<Account> accs = [
			SELECT BillingCountry, BillingCity, BillingState, BillingStateCode, BillingPostalCode, Type, BillingStreet
			FROM Account
			LIMIT 1
		];
		AccountTriggerHandler.validateAddress(accs);
		return accs[0];
	}
}