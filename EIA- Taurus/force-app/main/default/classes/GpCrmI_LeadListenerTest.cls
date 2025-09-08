@isTest(IsParallel=true)
public class GpCrmI_LeadListenerTest {
	@testSetUp
	static void setUp() {
		Lead leadd = GpCrmI_TestUtils.instanciateRandomLead();
		leadd.FirstName = 'Test Lead';
		System.assert(lead.GPP_DES_ID__c != null, 'GPP_DES_ID__c must be not null for this tests');
		insert leadd;
	}
	@isTest
	static void shouldSyncUpLead() {
		// given
		Lead leadd = [SELECT Id FROM Lead WHERE FirstName = 'Test Lead'];
		leadd.FirstName = 'Test Lead Updated';
		// when
		Test.startTest();
		update leadd;
		Test.stopTest();

		// then
		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForLead();
		System.assert(dtos.size() > 0, 'no sync up dtos generated as part Lead listener, make sure the flow is active');
		GpCrmI_TestUtils.assertDtoLead(dtos.get(0));
	}
}