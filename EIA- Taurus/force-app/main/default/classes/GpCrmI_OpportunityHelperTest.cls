@isTest(IsParallel=false)
public class GpCrmI_OpportunityHelperTest {
	@testSetup
	static void setUp() {
		//
	}

	@isTest
	static void shouldSyncUpSuccessMeridianCore() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
		List<Opportunity> opps = new List<Opportunity>();
		opps.add(opp);

		// when
		GpCrmI_OpportunityHelper.syncUp(opps);

		// then
		Opportunity oppSaved = [
			SELECT
				GPP_Last_Sent_Date__c,
				GPP_Last_Sync_Up_Date__c,
				GPP_Sync_Up_Summary_Error_Message__c,
				GP_Sync_Up_Error_Message__c
			FROM Opportunity
			WHERE Id = :opp.Id
		];
		System.assert(oppSaved.GPP_Last_Sent_Date__c != null);
		System.assert(oppSaved.GPP_Last_Sync_Up_Date__c != null);
		System.assert(
			oppSaved.GPP_Sync_Up_Summary_Error_Message__c == null,
			'GPP sync up message it should be null. Message: ' + oppSaved.GPP_Sync_Up_Summary_Error_Message__c
		);
		System.assert(oppSaved.GP_Sync_Up_Error_Message__c == null);

		List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForOpportunity();
		System.assert(dtos.size() > 0, 'no sync up dtos generated');
	}

	@isTest
	static void shouldReturnFalseIsCpq1ExistingBusinessWithContractorQuote() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);

		// when
		Boolean result = GpCrmI_OpportunityHelper.isCpq1ExistingBusinessWithContractorQuote(opp);

		// then
		System.assertEquals(false, result);
	}

	@isTest
	static void shouldNotGenerateContractorOnlyJson() {
		// given
		Account acc = TestDataFactory.createAccount('USD', 'Meridian Core', true);
		Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);

		// when
		String result = GpCrmI_OpportunityHelper.generateContractorOnlyJson(opp.Id);

		// then
		System.assert(result == null);
	}
}