@isTest(IsParallel=true)
public class GpCrmI_DESListenerTest {
	@isTest
	static void shouldProcessPlatformEvent() {
		// given
		String desId = GpCrmI_FakeDataGenerator.getRandomString(25);
		GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent(desId);

		// when
		Test.startTest();
		GpCrmI_TestUtils.createDesPlatformEvent(event);
		Test.stopTest();

		// then
		// make sure the platform event trigger works by creating the lead
		List<Lead> leads = [SELECT Id FROM Lead WHERE GPP_DES_ID__c = :desId];
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForLead();
		System.assertEquals(1, leads.size());

		List<DES_Lead__c> desLeads = [SELECT Id, Lead__c FROM DES_Lead__c WHERE DES_Id__c = :desId LIMIT 1];
		System.assertEquals(1, desLeads.size());

		DES_Lead__c desLead = desLeads.get(0);
		System.assert(desLead.Lead__c != null, 'Lead was not related to the DES Lead');
	}
}