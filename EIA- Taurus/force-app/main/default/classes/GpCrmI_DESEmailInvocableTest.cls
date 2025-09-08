@isTest(IsParallel=false)
private class GpCrmI_DESEmailInvocableTest {
	@testSetup
	public static void setupMethod() {
		Country__c country = TestDataFactory.createCountry(true);
		Id standardPricebookId = Test.getStandardPricebookId();

		Contact contact = new Contact(
			LastName = 'Admin3',
			FirstName = 'Company',
			Email = 'admin-' + GpCrmI_FakeDataGenerator.getRandomString(10) + '@admin.com'
		);
		contact.Title = 'Dev';
		contact.MailingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode('USD');
		contact.MailingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode('USD');
		contact.Phone = '4827943894';
		contact.Mobile_Phone__c = '8729274732';
		insert contact;

		Account acc = TestDataFactory.createAccount('Acc1', 'USD', 'Meridian Core', true);

		Contact con = new Contact(
			LastName = 'Test Contact ',
			Email = 'test@test.com',
			MailingCountry = 'United States',
			MailingState = 'California',
			AccountId = acc.Id
		);
		insert con;

		Product2 testProduct = new Product2(Name = 'Test Product', ProductCode = 'SERVICE_FEE_BASE', IsActive = true);
		insert testProduct;

		PricebookEntry standardPricebookEntry = new PricebookEntry(
			Pricebook2Id = standardPricebookId,
			Product2Id = testProduct.Id,
			UnitPrice = 100.00,
			IsActive = true
		);
		insert standardPricebookEntry;

		Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
		insert testPricebook;

		PricebookEntry testPricebookEntry = new PricebookEntry(
			Pricebook2Id = testPricebook.Id,
			Product2Id = testProduct.Id,
			UnitPrice = 100.00,
			IsActive = true
		);
		insert testPricebookEntry;

		Opportunity oppCreated = new Opportunity(
			Name = 'Opp1',
			AccountId = acc.Id,
			Type = 'New Business',
			Pricebook2Id = testPricebook.Id,
			SBQQ__QuotePricebookId__c = testPricebook.Id,
			Contracting_Country__c = 'United States',
			Contracting_Currency__c = 'USD',
			CloseDate = Date.today(),
			StageName = 'Proposal',
			Immediate_Headcount__c = '1',
			Headcount__c = '4 - 9 Professionals',
			M_A__c = 'Yes',
			Provide_Supplemental_benefits__c = 'No',
			NCA_Has_new_hire_candidate_been_selected__c = 'No',
			NCANeed_to_onboard_for_less_than_10_day__c = 'No',
			NCA_Strategic_account__c = 'No',
			Any_specific_discounts__c = 'No',
			NCA_Notes__c = 'test',
			Competitors_Involved__c = 'No',
			Any_specific_terms__c = 'No',
			Are_we_recognizing_seniority__c = 'No',
			Are_visas_sponsorship_required__c = 'No',
			NCA_Is_customer_ready_to_send_an_offer__c = 'No',
			NCA_Is_new_hire_a_current_contractor__c = 'No',
			NCA_Is_new_hire_working_with_customer__c = 'No',
			Location_Customer_Company_Admin__c = 'Albania'
		);

		insert oppCreated;

		Lead lead = GpCrmI_TestUtils.instanciateRandomLead();
		lead.GPP_DES_ID__c = 'testDesId';
		insert lead;

		insertUser();
	}

	@future
	public static void insertUser() {
		string templateText = '<messaging:emailTemplate subject="{!relatedTo.Name}" recipientType="User" relatedToType="Opportunity"><messaging:htmlEmailBody ><ul><li>test content</li></ul></messaging:htmlEmailBody></messaging:emailTemplate>';
		EmailTemplate template = new EmailTemplate(
			DeveloperName = 'TestEmailVFTemplate',
			TemplateType = 'Visualforce',
			FolderId = UserInfo.getUserId(),
			Name = 'TestEmailVFTemplate',
			IsActive = true
		);

		template.Markup = templateText;
		insert template;
	}

	static testMethod void testSendNotificationToDESTeam_lead() {
		Lead lead = [SELECT id FROM Lead LIMIT 1];
		Contact con = [SELECT Id FROM contact LIMIT 1];
		EmailTemplate template = [SELECT Id FROM EmailTemplate LIMIT 1];
		GpCrmI_DESEmailInvocable.DataWrapper testData = new GpCrmI_DESEmailInvocable.DataWrapper();
		testData.leadid = lead.Id;
		testData.emailTemplateID = template.Id;

		// Test the method
		Test.startTest();
		GpCrmI_DESEmailInvocable gpCrmI_DESEmailInvocable = new GpCrmI_DESEmailInvocable();
		gpCrmI_DESEmailInvocable.sendNotificationToDESTeam(testData);

		System.assertEquals(2, Limits.getEmailInvocations());
		Test.stopTest();
	}

	static testMethod void testSendNotificationToDESTeam() {
		Opportunity oppCreated = [SELECT id FROM Opportunity LIMIT 1];
		Contact con = [SELECT Id FROM contact LIMIT 1];
		EmailTemplate template = [SELECT Id FROM EmailTemplate LIMIT 1];
		GpCrmI_DESEmailInvocable.DataWrapper testData = new GpCrmI_DESEmailInvocable.DataWrapper();
		testData.opportunityId = oppCreated.Id;
		testData.contactID = con.Id;
		testData.emailTemplateID = template.Id;

		// Test the method
		Test.startTest();
		GpCrmI_DESEmailInvocable gpCrmI_DESEmailInvocable = new GpCrmI_DESEmailInvocable();
		gpCrmI_DESEmailInvocable.sendNotificationToDESTeam(testData);

		System.assertEquals(2, Limits.getEmailInvocations());
		Test.stopTest();
	}
}