@IsTest(IsParallel=true)
public class GpCrmI_DESDataViewerControllerTest {
	@TestSetup
	static void setUp() {
		String desId = GpCrmI_FakeDataGenerator.getRandomString(8).toLowerCase();
		GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent(desId);
		List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>();
		events.add(event);
		GpCrmI_LeadHelper.processDESPlatformEvent(events);
		Lead lead = [SELECT Id, GPP_DES_ID__c FROM Lead LIMIT 1];
		System.assert(lead.GPP_DES_ID__c != null);
	}

	@IsTest
	static void shouldDoGetMeetings() {
		// given
		Lead lead = [SELECT Id FROM Lead LIMIT 1];

		// when
		List<DES_Meeting__c> records = GpCrmI_DESDataViewerController.doGetMeetings(lead.Id);

		// then
		System.assert(records != null);
		System.assert(records.size() > 0 != null);
	}

	@IsTest
	static void shouldDoGetQuestions() {
		// given
		Lead lead = [SELECT Id FROM Lead LIMIT 1];

		// when
		List<DES_Lead_Question__c> records = GpCrmI_DESDataViewerController.doGetQuestions(lead.Id);

		// then
		System.assert(records != null);
		System.assert(records.size() > 0 != null);
	}

	@IsTest
	static void shouldDoGetProposals() {
		// given
		Lead lead = [SELECT Id FROM Lead LIMIT 1];

		// when
		List<DES_Proposal__c> records = GpCrmI_DESDataViewerController.doGetProposals(lead.Id);

		// then
		System.assert(records != null);
		System.assert(records.size() > 0 != null);
	}

	@IsTest
	static void shouldDoGetDesLeads() {
		// given
		Lead lead = [SELECT Id FROM Lead LIMIT 1];

		// when
		List<DES_Lead__c> records = GpCrmI_DESDataViewerController.doGetDesLeads(lead.Id);

		// then
		System.assert(records != null);
		System.assert(records.size() > 0 != null);
	}
}