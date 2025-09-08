@IsTest(IsParallel=true)
public class HT_AccountHandlerTest {
	@IsTest
	static void shouldTrackAccount() {
		// given
		User owner = TestDataFactory.createUserByProfile('System Administrator', true);
		TestDataFactory.createCountryByCurrencyIsoCode('Uganda', 'EUR');
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		String oldLegalValue = acc.Client_Legal_Entity_Name__c;
		String oldNameValue = acc.Name;

		// when
		acc.Name = 'updated name';
		update acc;

		acc.Client_Legal_Entity_Name__c = 'updated legal name';
		acc.DNBI__DnB_Application_ID__c = 'abc';
		acc.DNBI__DnB_DUNS_NO__c = 'bcd';
		acc.Customer_Lifecycle_Stage__c = 'Retain';
		acc.LD_Classifier__c = 'class 1';
		acc.Segmentation_Score__c = 1;
		acc.Sync_with_Zendesk__c = true;
		acc.MA_Payment_Terms__c = '5';
		acc.Payment_Method__c = 'Wire';
		acc.Industry = 'a';
		acc.BillingStreet = 'another';
		acc.BillingCity = 'uganda city';
		acc.BillingCountry = 'uganda'; // a country to force update of GP_Entity_Country__c
		acc.BillingPostalCode = '653';
		acc.BillingState = null;
		acc.Refundable_deposit_in_months__c = 7;
		acc.Inactive_Cliente__c = true;
		acc.Transfer_Minimum_Terms__c = 9;
		acc.GPP_Sync_Up_Summary_Error_Message__c = GpCrmI_FakeDataGenerator.getRandomString(255);
		acc.GPP_Last_Pricing_Sync_Up_Error_Message__c = GpCrmI_FakeDataGenerator.getRandomString(255);
		acc.GPP_Client_Id__c = '543';
		acc.GPP_Last_Sent_Date__c = DateTime.now();
		acc.GPP_Last_Pricing_Sync_Up_Date__c = DateTime.now();
		acc.GPP_Last_Sync_Up_Date__c = DateTime.now();
		acc.Proffesional_Account_Manager__c = null;
		acc.OwnerId = owner.Id;
		acc.Customer_Adoption_Manager__c = owner.Id;
		acc.Segmentation_Has_Been_Validated__c = true;
        acc.LD_Territory__c = 'California(1)-Greater LA';
        acc.BDR_Owner__c =owner.Id;
		update acc;

		// then
		List<HT_History_Tracker__c> tracks = [
			SELECT Id, Record_Id__c, Object_Name__c, Old_Value__c, New_Value__c, Field_Name__c, Account__c
			FROM HT_History_Tracker__c
			WHERE Field_Name__c = 'NAME' OR Field_Name__c = 'Client_Legal_Entity_Name__c'
			ORDER BY Field_Name__c
		];
		System.assert(tracks.size() > 0, 'No history generated');

		HT_History_Tracker__c historyLegal = tracks.get(0);
		System.assertEquals(oldLegalValue, historyLegal.Old_Value__c);
		System.assertEquals(acc.Client_Legal_Entity_Name__c, historyLegal.New_Value__c);
		System.assertEquals(acc.Id, historyLegal.Record_Id__c);
		System.assertEquals(acc.Id, historyLegal.Account__c);
		System.assertEquals('Account', historyLegal.Object_Name__c);
		System.assertEquals('Client_Legal_Entity_Name__c', historyLegal.Field_Name__c);

		HT_History_Tracker__c historyName = tracks.get(1);
		System.assertEquals(oldNameValue, historyName.Old_Value__c);
		System.assertEquals(acc.Name, historyName.New_Value__c);
		System.assertEquals(acc.Id, historyName.Record_Id__c);
		System.assertEquals(acc.Id, historyName.Account__c);
		System.assertEquals('Account', historyName.Object_Name__c);
		System.assertEquals('Name', historyName.Field_Name__c);

		// check the rest of the fields
		List<HT_History_Tracker__c> allTracks = [
			SELECT Id, Record_Id__c, Object_Name__c, Old_Value__c, New_Value__c, Field_Name__c, Account__c
			FROM HT_History_Tracker__c
			ORDER BY Field_Name__c
		];
		System.assert(allTracks.size() > 0);
	}
}