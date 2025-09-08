@isTest(IsParallel=true)
public class GpCrmI_DESLeadHelperTest {
	@testSetUp
	static void setUp() {
		//
	}

	@isTest
	static void shouldCreateANewDESLead() {
		// given
		String desId = GpCrmI_FakeDataGenerator.getRandomString(8).toLowerCase();
		String email = GpCrmI_FakeDataGenerator.getRandomEmail().toLowerCase();
		GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent(desId, email);
		List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>();
		events.add(event);

		// when
		GpCrmI_DESLeadHelper.processDESPlatformEvent(events);

		// then
		List<DES_Lead__c> desLeads = [SELECT Id, DES_Id__c, Email__c FROM DES_Lead__c];
		System.assertEquals(1, desLeads.size());
		System.assertEquals(desId, desLeads.get(0).DES_Id__c);
		System.assertEquals(email, desLeads.get(0).Email__c);
	}

	@isTest
	static void shouldCreateANewCrmDtoError() {
		// given
		String desId = GpCrmI_FakeDataGenerator.getRandomString(8).toLowerCase();
		String email = GpCrmI_FakeDataGenerator.getRandomEmail().toLowerCase();
		GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent(desId, email);

		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		gen.writeStringField('randomField', 'any value');
		gen.writeEndObject();

		event.Payload__c = gen.getAsString();
		List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>();
		events.add(event);

		// when
		GpCrmI_DESLeadHelper.processDESPlatformEvent(events);

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForLead();
		System.assertEquals(1, dtos.size(), 'no dto error generated');
		CrmIntegrationDto__c dto = dtos.get(0);
		GpCrmI_TestUtils.assertDtoLead(dto);
	}
}