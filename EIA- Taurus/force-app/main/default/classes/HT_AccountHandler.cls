public class HT_AccountHandler {
	private static final String[] fieldsToTrack = new List<String>{
		'Name',
		'Client_Legal_Entity_Name__c',
		'Price_Book_of_last_closed_won_Opp__c',
		'Industry',
		'BillingStreet',
		'BillingCity',
		'BillingCountry',
		'BillingCountryCode',
		'BillingPostalCode',
		'BillingState',
		'Pricing_Model__c',
		'Refundable_deposit_in_months__c',
		'Current_Contracting_Currency__c',
		'CurrencyIsoCode',
		'GP_Entity_Country__c',
		'Is_GP_Contractor_Customer__c',
		'Is_GP_Recruit_Customer__c',
		'Inactive_Cliente__c',
		'Transfer_Minimum_Terms__c',
		'Account_Type_Defined__c',
		'Payment_Method__c',
		'OwnerId',
		'Proffesional_Account_Manager__c',
		'MA_Payment_Terms__c',
		'Customer_Lifecycle_Stage__c',
		'DNBI__DnB_Application_ID__c',
		'DNBI__DnB_DUNS_NO__c',
		'LD_Classifier__c',
		'Segmentation_Score__c',
		'Sync_with_Zendesk__c',
		'GPP_Client_Id__c',
		'GPP_Last_Sent_Date__c',
		'GPP_Sync_Up_Summary_Error_Message__c',
		'GPP_Last_Pricing_Sync_Up_Date__c',
		'GPP_Last_Pricing_Sync_Up_Error_Message__c',
		'GPP_Last_Sync_Up_Date__c',
		'Segmentation_Has_Been_Validated__c',
		'Customer_Adoption_Manager__c',
        'Additional_Segmentation_Points__c',
        'LD_Territory__c',
        'BDR_Owner__c'
	};

	public static void track(List<Account> newAccounts, Map<Id, Account> oldAccounts) {
		List<HT_History_Tracker__c> trackers = new List<HT_History_Tracker__c>();
		// only load fields Old_Value_Text__c and New_Value_Text__c if we are updating only one account
		// due to potential performance issues
		Boolean lookupRelationships = newAccounts.size() == 1;
		for (Account newAccount : newAccounts) {
			final Account oldAccount = oldAccounts.get(newAccount.Id);

			for (String field : fieldsToTrack) {
				Object oldValue = oldAccount.get(field);
				Object newValue = newAccount.get(field);

				if (oldValue != newValue) {
					HT_History_Tracker__c track = new HT_History_Tracker__c();
					track.Record_Id__c = oldAccount.Id;
					track.Account__c = oldAccount.Id;
					track.Object_Name__c = 'Account';
					track.Field_Name__c = field;
					String oldValueCurated = String.valueOf(oldValue);
					if (oldValue != null) {
						oldValueCurated = oldValueCurated.abbreviate(255);
					}

					String newValueCurated = String.valueOf(newValue);
					if (newValue != null) {
						newValueCurated = newValueCurated.abbreviate(255);
					}
					track.Old_Value__c = oldValueCurated;
					track.New_Value__c = newValueCurated;
					track.Old_Value_Text__c = track.Old_Value__c;
					track.New_Value_Text__c = track.New_Value__c;

					// we have to take care with these asignments because we may reach out the limits quickly when
					// massively update records so that's why we only do this when we are only updating one account
					if (lookupRelationships && field == 'OwnerId') {
						track.Old_Value_Text__c = getUserName(oldAccount.OwnerId);
						track.New_Value_Text__c = getUserName(newAccount.OwnerId);
					}

					if (lookupRelationships && field == 'Proffesional_Account_Manager__c') {
						track.Old_Value_Text__c = getUserName(oldAccount.Proffesional_Account_Manager__c);
						track.New_Value_Text__c = getUserName(newAccount.Proffesional_Account_Manager__c);
					} // New Lookup field added in REV-15482
					if (lookupRelationships && field == 'Customer_Adoption_Manager__c') {
						track.Old_Value_Text__c = getUserName(oldAccount.Customer_Adoption_Manager__c);
						track.New_Value_Text__c = getUserName(newAccount.Customer_Adoption_Manager__c);
					}

					trackers.add(track);
				}
			}
		}
		insert trackers;
	}

	private static String getUserName(Id userId) {
		List<User> users = [SELECT Name FROM User WHERE Id = :userId];
		if (users.size() > 0)
			return users.get(0).Name;
		else
			return null;
	}
}