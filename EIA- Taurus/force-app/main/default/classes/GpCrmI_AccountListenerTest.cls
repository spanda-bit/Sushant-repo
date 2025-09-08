@IsTest(IsParallel=true)
public class GpCrmI_AccountListenerTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
	}

	// Tests the Flow to listen to update is enabled
	@IsTest
	static void shouldSyncUpSuccessWhenUpdate() {
		// given
		Account acc = [SELECT Id, Pricing_Model__c, GPP_Client_Id__c, GPP_Last_Sync_Up_Date__c FROM Account LIMIT 1];
		acc.Pricing_Model__c = 'Meridian Core'; // the pricing model is set when the oppty is closed won. Here we are not in that context
		acc.GPP_Client_Id__c = '1234'; // the sync up will be only triggered if this field is populated
		acc.GPP_Last_Sync_Up_Date__c = Date.today(); // to avoid triggering the sync up
		update acc;

		// when
		Test.startTest();
		Account accToUpdate = [SELECT Id, Name FROM Account WHERE Id = :acc.Id];
		accToUpdate.Name = 'New name';
		update accToUpdate;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForAccount();
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part of the account update');
		GpCrmI_TestUtils.assertDtoAccount(dtos.get(0), 'salesforceAccountUpdated');
	}

	@IsTest
	static void shouldSyncUpSuccess() {
		// given
		Account acc = [SELECT Id, Pricing_Model__c FROM Account LIMIT 1];
		acc.Pricing_Model__c = 'Meridian Core'; // the pricing model is set when the oppty is closed won. Here we are not in that context
		update acc;
		List<Id> ids = new List<Id>();
		ids.add(acc.Id);

		// when
		Test.startTest();
		GpCrmI_AccountListener.syncUp(ids);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForAccount();
		System.assert(dtos.size() > 0, 'no sync up dtos generated');
		GpCrmI_TestUtils.assertDtoAccount(dtos.get(0), 'salesforceAccountUpdated');
	}

	@IsTest
	static void shouldNotSyncUpOnMissingLegalEntityName() {
		// given
		Account acc = [SELECT Id, Client_Legal_Entity_Name__c FROM Account LIMIT 1];
		acc.Client_Legal_Entity_Name__c = null;
		update acc;
		List<Id> ids = new List<Id>();
		ids.add(acc.Id);

		// when
		Test.startTest();
		GpCrmI_AccountListener.syncUp(ids);
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForAccount();
		System.assertEquals(0, dtos.size(), 'sync up should not run on empty legal entity name');

		acc = [SELECT Id, GPP_Last_Sync_Up_Error_Message__c FROM Account WHERE Id = :acc.Id];
		System.assertEquals(
			'Legal entity name is empty for the Account. Sync up with GPP failed',
			acc.GPP_Last_Sync_Up_Error_Message__c
		);
	}
}