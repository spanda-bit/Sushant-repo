@IsTest(IsParallel=false)
public class GpCrmI_SyncUpStatusControllerTest {
	@TestSetup
	static void setUp() {
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Contact contact = TestDataFactory.createContact(acc.Id, true);
		Pricebook2 priceBook = TestDataFactory.createPriceBook('USD Price Book', true);
		String mainRecordTypeId =
			'' + Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
		Opportunity opp = TestDataFactory.createOpportunity(mainRecordTypeId, acc.Id, priceBook.id, contact, true);

		opp.GPP_Last_Sent_Date__c = Date.today();
		opp.GP_Sync_Up_Error_Message__c = 'test';
		update opp;
	}

	@IsTest
	static void getSyncUpStatusForAccount() {
		// given
		Account acc = [SELECT Id FROM Account LIMIT 1];

		// when
		Account accAux = GpCrmI_SyncUpStatusController.getSyncUpStatusAccount(acc.Id);

		// then
		System.assert(accAux != null);
		System.assert(accAux.GPP_Last_Sent_Date__c != null);
	}

	@IsTest
	static void getSyncUpStatusForOpportunity() {
		// given
		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

		// when
		Opportunity oppAux = GpCrmI_SyncUpStatusController.getSyncUpStatusOpportunity(opp.Id);

		// then
		System.assert(oppAux != null);
		System.assert(oppAux.GPP_Last_Sent_Date__c != null);
		System.assert(oppAux.GP_Sync_Up_Error_Message__c != null);
	}

	@IsTest
	static void getSyncUpStatusForAnotherObject() {
		String recordId = 'a48Ru0000000yAfIAI';
		try {
			// ask for status for an object we do not deal with
			// there should be an error
			GpCrmI_SyncUpStatusController.getSyncUpStatusOpportunity(recordId);
			System.assertEquals(true, false);
		} catch (AuraHandledException e) {
			System.assert(e.getMessage() != null);
		}
	}

	@isTest
	static void getSyncUpStatusForInvalidAccount() {
		try {
			GpCrmI_SyncUpStatusController.getSyncUpStatusAccount('00199999');
			System.assertEquals(true, false);
		} catch (AuraHandledException e) {
			System.assert(e.getMessage() != null);
		}
	}

	@isTest
	static void getSyncUpStatusForInvalidOpportunity() {
		try {
			GpCrmI_SyncUpStatusController.getSyncUpStatusOpportunity('00699999');
			System.assertEquals(true, false);
		} catch (AuraHandledException e) {
			System.assert(e.getMessage() != null);
		}
	}

	@isTest
	static void isOpportunityCosedWonSuccess() {
		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
		GpCrmI_SyncUpStatusController.isOpportunityCosedWon(opp.Id);
	}

	@isTest
	static void isOpportunityCosedWonError() {
		try {
			GpCrmI_SyncUpStatusController.isOpportunityCosedWon('00699999');
			System.assertEquals(true, false);
		} catch (AuraHandledException e) {
			System.assert(e.getMessage() != null);
		}
	}

	@isTest
	static void testGetUserInfo() {
		Id userId = UserInfo.getUserId();
		Profile profile = GpCrmI_SyncUpStatusController.getUserInfo(userId);
		System.assert(profile != null);
	}

	@isTest
	static void testGetOrgInfo() {
		Organization org = GpCrmI_SyncUpStatusController.getOrgInfo();
		System.assert(org != null);
	}

	@isTest
	static void testResyncOpportunity() {
		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
		GpCrmI_SyncUpStatusController.reSyncOpportunity(opp.Id);
	}

	@isTest
	static void testResyncAccount() {
		Account acc = [SELECT Id FROM Account LIMIT 1];
		GpCrmI_SyncUpStatusController.reSyncAccount(acc.Id);
	}

	@isTest
	static void testHasNotAtLeastClosedWonOpportunity() {
		Account acc = [SELECT Id FROM Account LIMIT 1];
		Boolean result = GpCrmI_SyncUpStatusController.hasAtLeastClosedWonOpportunity(acc.Id);
		System.assertEquals(false, result);
	}
}