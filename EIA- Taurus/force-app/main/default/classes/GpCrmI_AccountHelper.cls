public class GpCrmI_AccountHelper {
	public static void syncUpByIds(List<Id> ids) {
		List<Account> accounts = getAccounts(ids);
		syncUp(accounts);
	}
	public static void syncUp(List<Account> accounts) {
		List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
		List<Account> accountsToSave = new List<Account>();
		List<GpCrmI_Log__c> logs = new List<GpCrmI_Log__c>();
		for (Account account : accounts) {
			String error = '';
			String payload = null;
			try {
				payload = generateJson(account);
				// create a DTO to trigger the sync up
				CrmIntegrationDto__c dto = new CrmIntegrationDto__c(
					AccountId__c = account.Id,
					Payload__c = payload,
					PayloadType__c = 'salesforceAccountUpdated'
				);
				dtos.add(dto);
			} catch (Exception e) {
				error = e.getMessage();
				if (error == null)
					error = 'unexpected error';
				GpCrmI_Log__c log = GpCrmI_Logger.error(error, 'Account', 'GpCrmI_AccountHelper', account.Id, false);
				logs.add(log);
			}

			// update the latest synced date for the account
			Account accountToSave = new Account(
				Id = account.Id,
				GPP_Last_Sent_Date__c = DateTime.now(),
				GPP_Sync_Up_Summary_Error_Message__c = error.abbreviate(250),
				GPP_Last_Sync_Up_Error_Message__c = error
			);
			accountsToSave.add(accountToSave);
		}

		insert dtos;
		insert logs;

		// update the records this way to avoid a fail on the DTO creation when upating the acc sync up date
		List<Database.SaveResult> sr = Database.update(accountsToSave, false);
		GpCrmI_Logger.saveLogs(sr, 'Account', 'GpCrmI_AccountHelper');
	}

	private static String generateJson(Account account) {
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		appendJson(gen, account);
		gen.writeStringField('operation', 'UPDATE');
		gen.writeStringField('processSource', 'SALESFORCE_ACCOUNT_UPDATED');
		gen.writeEndObject();
		return gen.getAsString();
	}

	public static void appendJson(JSONGenerator gen, Account account) {
		gen.writeStringField('salesforceAccountId', account.Id);
		String accountName = getShortAccountName(account.Name);
		gen.writeStringField('name', accountName);
		if (account.Client_Legal_Entity_Name__c == null) {
			throw new GpCrmI_Exception('Legal entity name is empty for the Account. Sync up with GPP failed');
		} else {
			gen.writeStringField('legalEntityName', account.Client_Legal_Entity_Name__c);
			gen.writeStringField('legalEntityNameSource', 'Client Legal Entity Name from the Account');
		}

		// EIA-4267 Add Migration Renegotiation Status field values in the payload
		if (
			account.Migration_Renegotiation_Status__c != null &&
			account.Migration_Renegotiation_Status__c != 'Migration: Pending'
		) {
			// "Migration: Pending" it's only for smoke tests purposes, it is not part of the sync up
			gen.writeStringField('migrationRenegotiationStatus', account.Migration_Renegotiation_Status__c);
			gen.writeStringField(
				'migrationRenegotiationStatusSource',
				'Migration Renegotiation Status field from the Account'
			);
		}
		// EIA-4288 Add Pricebook field values in the payload
		Boolean isUniversalPricebook = false;
		if (account.Price_Book_of_last_closed_won_Opp__c != null) {
			gen.writeStringField('priceBookExternalId', account.Price_Book_of_last_closed_won_Opp__c);
			if (account.Price_Book_of_last_closed_won_Opp__r.Name != null) {
				gen.writeStringField('priceBookName', account.Price_Book_of_last_closed_won_Opp__r.Name);
				gen.writeStringField('priceBookNameSource', 'Pricebook from the Account');
				isUniversalPricebook = account.Price_Book_of_last_closed_won_Opp__r.Name == 'Universal Price Book';
			}
		}
		if (account.Industry != null) {
			gen.writeStringField('industry', account.Industry);
			gen.writeStringField('industrySource', 'Industry field from the Account');
		}
		if (account.BillingStreet != null) {
			gen.writeStringField('address', account.BillingStreet);
			gen.writeStringField('addressSource', 'BillingStreet field from the Account');
		}
		if (account.BillingCity != null) {
			gen.writeStringField('city', account.BillingCity);
			gen.writeStringField('citySource', 'BillingCity from the Account');
		}
		if (account.BillingCountry != null) {
			String country = GpCrmI_BillingAddressUtils.getCountryNameForGPP(account.BillingCountry);
			if (country != null) {
				gen.writeStringField('countryName', country);
				gen.writeStringField(
					'countryNameSource',
					'BillingCountry field from the Account (with country gpp mapping)'
				);
			} else {
				gen.writeStringField('countryName', account.BillingCountry);
				gen.writeStringField(
					'countryNameSource',
					'BillingCountry field from the Account (without country gpp mapping)'
				);
			}
		}
		if (account.BillingCountryCode != null) {
			gen.writeStringField('countryIsoCode', account.BillingCountryCode);
			gen.writeStringField('countryIsoCodeSource', 'BillingCountryCode field from the BillingCountryCode');
		}
		if (account.BillingPostalCode != null) {
			gen.writeStringField('postalCode', account.BillingPostalCode);
			gen.writeStringField('postalCodeSource', 'BillingPostalCode from the Account');
		}
		if (account.BillingState != null) {
			String provinceName = GpCrmI_BillingAddressUtils.getDynProvinceNameForGPP(account.BillingState);
			if (provinceName != null) {
				gen.writeStringField('provinceName', provinceName);
				gen.writeStringField('provinceNameSource', 'BillingState from the Account (with province gpp mapping)');
			} else {
				gen.writeStringField('provinceName', account.BillingState);
				gen.writeStringField(
					'provinceNameSource',
					'BillingState from the Account (without province gpp mapping)'
				);
			}
		}

		String accountExecutiveEmail = account.Owner != null ? account.Owner.Email : null;
		if (accountExecutiveEmail != null) {
			if (accountExecutiveEmail.endsWith('.invalid')) {
				accountExecutiveEmail = accountExecutiveEmail.split('.invalid').get(0);
			}
			gen.writeStringField('accountExecutiveEmail', account.Owner.Email);
			gen.writeStringField('accountExecutiveEmailSource', 'Owner\'s email from the Account');
		}

		String accountManagerEmail = account.Proffesional_Account_Manager__c != null
			? account.Proffesional_Account_Manager__r.Email
			: null;
		Boolean isAccountManagerEmailDefaulted = false;
		if (accountManagerEmail != null) {
			if (accountManagerEmail.endsWith('.invalid')) {
				accountManagerEmail = accountManagerEmail.split('.invalid').get(0);
			}
		} else {
			// EIA-2485 send a default value to GPP
			accountManagerEmail = 'sscsupport@g-p.com';
			isAccountManagerEmailDefaulted = true;
		}
		gen.writeStringField('accountManagerEmail', accountManagerEmail);
		if (isAccountManagerEmailDefaulted) {
			gen.writeStringField(
				'accountManagerEmailSource',
				'defaulted to sscsupport@g-p.com due to empty Proffesional_Account_Manager__c from the Account'
			);
		} else {
			gen.writeStringField('accountManagerEmailSource', 'Proffesional_Account_Manager__c field from the Account');
		}

		String customerAdoptionManagerEmail = account.Customer_Adoption_Manager__c != null
			? account.Customer_Adoption_Manager__r.Email
			: null;

		if (customerAdoptionManagerEmail != null) {
			if (customerAdoptionManagerEmail.endsWith('.invalid')) {
				customerAdoptionManagerEmail = customerAdoptionManagerEmail.split('.invalid').get(0);
			}
			gen.writeStringField('customerAdoptionManagerEmail', customerAdoptionManagerEmail);
		}

		if (account.Pricing_Model__c != null) {
			String pricingModel = account.Pricing_Model__c.replace(' ', '_').toUpperCase();
			gen.writeStringField('pricingModel', pricingModel);
			gen.writeStringField('pricingModelSource', 'Pricing model from the Account');
		}

		if (account.MA_Payment_Terms__c != null) {
			gen.writeStringField('clientTermDays', account.MA_Payment_Terms__c);
			gen.writeStringField('clientTermDaysSource', 'MA_Payment_Terms__c field from the Account');
		}
		if (account.Payment_Method__c != null) {
			gen.writeStringField('paymentMethod', account.Payment_Method__c);
			gen.writeStringField('paymentMethodSource', 'Payment_Method__c field field from the Account');
		}
		if (account.Refundable_deposit_in_months__c != null) {
			gen.writeNumberField('refundableDepositInMonths', account.Refundable_deposit_in_months__c);
			gen.writeStringField(
				'refundableDepositInMonthsSource',
				'Refundable_deposit_in_months__c field from the Account'
			);
		}

		Boolean isMeridian =
			account.Pricing_Model__c != null && account.Pricing_Model__c.toLowerCase().startsWith('meridian');
		Boolean isContractor =
			account.Pricing_Model__c != null && account.Pricing_Model__c.toLowerCase().startsWith('contractor');
		Boolean isCpq2 = isMeridian || (isContractor && isUniversalPricebook);

		// Enterprise, Standard and Contractor Only have these fields in the Quote. For Meridian we get them from the Account
		/*if (account.Current_Contracting_Currency__c != null) {
gen.writeStringField('currencyCode', account.Current_Contracting_Currency__c);
gen.writeStringField('currencyCodeSource', 'Current_Contracting_Currency__c field from the Account');
}*/

		if (account.CurrencyIsoCode != null) {
			gen.writeStringField('currencyCode', account.CurrencyIsoCode);
			gen.writeStringField('currencyCodeSource', 'CurrencyIsoCode field from the Account');
		}

		if (account.GP_Entity_Country__c != null) {
			// GP_Entity_Country__c can be "USA" or, "Ireland" or "Singapore"
			String contractCountry = GpCrmI_Utils.getMAContractCountry(account.GP_Entity_Country__c);
			gen.writeStringField('contractCountry', contractCountry);
			gen.writeStringField(
				'contractCountrySource',
				'MA Contract Country based on GP_Entity_Country__c from the Account'
			);

			// sending twice with two differen attributes for backward compatibility
			gen.writeStringField('msaContractCountry', contractCountry);
			gen.writeStringField(
				'msaContractCountrySource',
				'MA Contract Country based on GP_Entity_Country__c from the Account'
			);

			// this is sent to the integration in order to have extra information to debug
			gen.writeStringField('contractingCountry', account.GP_Entity_Country__c);
			gen.writeStringField(
				'contractingCountrySource',
				'Contracting country raw based on GP_Entity_Country__c from the Account'
			);
		}

		if (account.Is_GP_Contractor_Customer__c != null) {
			gen.writeBooleanField('isGPContractorCustomer', account.Is_GP_Contractor_Customer__c);
			gen.writeStringField('isGPContractorCustomerSource', 'Is_GP_Contractor_Customer__c field from the Account');
		}
		if (account.Is_GP_Recruit_Customer__c != null) {
			gen.writeBooleanField('isGPRecruitCustomer', account.Is_GP_Recruit_Customer__c);
			gen.writeStringField('isGPRecruitCustomerSource', 'Is_GP_Recruit_Customer__c field from the Account');
		}
		if (account.Inactive_Cliente__c != null) {
			gen.writeBooleanField('inactive', account.Inactive_Cliente__c);
			gen.writeStringField('inactiveSource', 'Inactive_Cliente__c field from the Account');
		}
		if (account.Transfer_Minimum_Terms__c != null) {
			//AKA transferMinimumTermCostPerProfessional
			gen.writeNumberField('minEngagementLength', Math.roundToLong(account.Transfer_Minimum_Terms__c));
			gen.writeStringField(
				'minEngagementLengthSource',
				'Transfer_Minimum_Terms__c AKA transferMinimumTermCostPerProfessional from Account'
			);
		}

		String accType = account.Account_Type_Defined__c;
		if (accType == null || accType.trim() == '')
			accType = 'UNKNOWN';
		// to be compliance with GPP sync up
		if (accType.toUpperCase() == 'NON PROFIT')
			accType = 'NON-PROFIT';
		gen.writeStringField('orgType', accType.toUpperCase());
		gen.writeStringField('orgTypeSource', 'Account_Type_Defined__c field from the Account');

		// Account Contracted Prices
		List<SBQQ__ContractedPrice__c> contractedPrices = GpCrmI_ContractedPriceHelper.getContractedPricesByAccountId(
			account.Id
		);
		gen.writeFieldName('contractedPrices');
		gen.writeStartArray();
		for (SBQQ__ContractedPrice__c cp : contractedPrices) {
			GpCrmI_ContractedPriceHelper.addContractedPriceToJSON(cp, gen);
		}

		GpCrmI_Utils.validateCurrencyAndPaymentMethod(
			account.Id,
			account.GP_Entity_Country__c,
			account.CurrencyIsoCode,
			account.Payment_Method__c
		);

		gen.writeEndArray();
	}

	public static String getShortAccountName(String accountName) {
		if (accountName == null)
			return null;
		if (accountName.length() >= 100) {
			// the integration doesn't support long names
			accountName = accountName.substring(0, 90) + '...';
		}
		return accountName;
	}

	public static List<Account> getAccounts(List<Id> ids) {
		return [
			SELECT
				Id,
				Name,
				Industry,
				BillingStreet,
				BillingCity,
				BillingCountry,
				BillingPostalCode,
				BillingState,
				Account_Type_Defined__c,
				Proffesional_Account_Manager__r.Email,
				Owner.Email,
				Pricing_Model__c,
				Is_GP_Recruit_Customer__c,
				Inactive_Cliente__c,
				Is_GP_Contractor_Customer__c,
				GPP_Client_Id__c,
				Client_Legal_Entity_Name__c,
				MA_Payment_Terms__c,
				Payment_Method__c,
				Refundable_deposit_in_months__c,
				BillingCountryCode,
				GP_Entity_Country__c,
				Current_Contracting_Currency__c,
				GP_Legal_Entity__c,
				Transfer_Minimum_Terms__c,
				Price_Book_of_last_closed_won_Opp__c,
				Migration_Renegotiation_Status__c,
				Price_Book_of_last_closed_won_Opp__r.Name,
				GPP_Sync_Up_Summary_Error_Message__c,
				Current_Contracting_Country__c,
				CurrencyIsoCode,
				Customer_Adoption_Manager__r.Email
			FROM Account
			WHERE Id IN :ids
		];
	}

	public static Account getAccount(Id accountId) {
		List<Account> accounts = getAccounts(new List<Id>{ accountId });
		if (accounts != null && accounts.size() > 0)
			return accounts.get(0);
		else
			throw new GpCrmI_Exception('account not found by id: ' + accountId);
	}

	public static Boolean hasAtLeastClosedWonOpportunity(String accountId) {
		List<Opportunity> oppties = [
			SELECT Id
			FROM Opportunity
			WHERE AccountId = :accountId AND IsWon = TRUE
			LIMIT 1
		];
		return oppties.size() > 0;
	}
}