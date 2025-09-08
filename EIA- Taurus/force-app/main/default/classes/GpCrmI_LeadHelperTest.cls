@isTest(IsParallel=false)
public class GpCrmI_LeadHelperTest {

    @testSetUp
    static void setUp() {
        Country__c country = TestDataFactory.createCountry(True);
        Lead lead = GpCrmI_TestUtils.instanciateRandomLead();
        lead.GPP_DES_ID__c = 'testDesId';
        lead.Email = 'email@email.com';
        insert lead;

        Contact contact = new Contact(LastName = 'Admin3', FirstName = 'Company', Email = 'admin-' + GpCrmI_FakeDataGenerator.getRandomString(10) + '@admin.com');
        contact.Title = 'Dev';
        contact.MailingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode('USD');
        contact.MailingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode('USD');
        contact.Phone = '4827943894';
        contact.Mobile_Phone__c = '8729274732';
        insert contact;
        
        Account acc = TestDataFactory.createAccount('Test Account', 'USD', 'Meridian Prime', true);
    }

    @isTest
    static void shouldNotSyncUpDuplicate() {
        //given
        // try to create a new lead with a different DES id but with an existing email
        GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent('anotherDesId', 'email@email.com');
        List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{
                event
        };

        //when
        Test.startTest();
        GpCrmI_LeadHelper.processDESPlatformEvent(events);
        Test.stopTest();

        // then
        List<CrmIntegrationDto__c> dtos = GpCrmI_TestUtils.getDtosForLead();
        System.assert(dtos.size() > 0, 'no sync up dtos generated as part Lead insert error, make sure the flow is active');
        for (CrmIntegrationDto__c dto : dtos) {
            GpCrmI_TestUtils.assertDtoLead(dto);
        }
    }

    @isTest
    static void shouldSyncUpSuccess() {
        //given
        String desId = GpCrmI_FakeDataGenerator.getRandomString(8);
        GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent(desId, GpCrmI_FakeDataGenerator.getRandomEmail());

        List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{
                event
        };

        //when
        Test.startTest();
        GpCrmI_LeadHelper.processDESPlatformEvent(events);
		Test.stopTest();

        // then
        List<Lead> records = [SELECT Id FROM Lead WHERE GPP_DES_ID__c = :desId];
        System.assert(records.size() > 0, 'no leads created');
    }


    @isTest
    static void shouldProcessError() {
        // given
        Database.UpsertResult sr = (Database.UpsertResult) JSON.deserialize('{"success":false,"errors":[{"message":"test error message","statusCode":"DUPLICATES_DETECTED"}]}', Database.UpsertResult.class);

        // when
        CrmIntegrationDto__c dto = GpCrmI_LeadHelper.processError(sr, 'test', 'payload raw test');

        // then 
        System.assert(dto != null);

    }

    @isTest
    static void shouldMapCompanySizeNull() {
        // given
        String companySize = null;

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(null, result);

    }

    @isTest
    static void shouldMapCompanySizeDefault() {
        // given
        String companySize = 'any value';

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(companySize, result);

    }

    @isTest
    static void shouldMapCompanySize1001To2500() {
        // given
        String companySize = '1001-2500';

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(result, '1,001-2,500');

    }

    @isTest
    static void shouldMapCompanySize2501To5000() {
        // given
        String companySize = '2501-5000';

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(result, '2,501-5,000');

    }

    @isTest
    static void shouldMapCompanySize5001To10000() {
        // given
        String companySize = '5001-10000';

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(result, '5,001-10,000');

    }

    @isTest
    static void shouldMapCompanySize10000Plus() {
        // given
        String companySize = '10000+';

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(result, '10,000+');

    }

    @isTest
    static void shouldMapCompanySize10001Plus() {
        // given
        String companySize = '10001+';

        // when
        String result = GpCrmI_LeadHelper.mapCompanySize(companySize);

        // then
        System.assertEquals(result, '10,001+');

    }

    @isTest
    static void shouldProcessError_SaveResult() {
        // given
        Database.SaveResult sr = (Database.SaveResult) JSON.deserialize('{"success":false,"errors":[{"message":"test error message","statusCode":"DUPLICATES_DETECTED"}]}', Database.SaveResult.class);

        // when
        CrmIntegrationDto__c dto = GpCrmI_LeadHelper.processError(sr, 'test', 'payload raw test');

        // then 
        System.assert(dto != null);

    }

    @isTest
    static void shouldHandleConverted() {
        Contact contact = new Contact(LastName = 'Admin3', FirstName = 'Company', Email = 'admin-' + GpCrmI_FakeDataGenerator.getRandomString(10) + '@admin.com');
        contact.Title = 'Dev';
        contact.MailingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode('USD');
        contact.MailingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode('USD');
        contact.Phone = '4827943894';
        contact.Mobile_Phone__c = '8729274732';
        insert contact;

        Account acc = new Account(Name = 'Acc1',
                Top_Level_Industry__c = 'Consumer Products',
                Industry = 'Administration of Human Resource Programs',
                BillingCity = 'New York',
                BillingState = 'New York',
                BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                BillingCountry = 'United States',
                Other_Competitor__c = 'Another competitor',
                CurrencyIsoCode = 'USD',
                Orientation_Complete__c = 'no',

                Proffesional_Account_Manager__c = Userinfo.getuserId(),
                GPP_Primary_Admin__c = contact.id,
                Client_Legal_Entity_Name__c = GpCrmI_FakeDataGenerator.getRandomCompany() + ' ' + GpCrmI_FakeDataGenerator.getRandomString(8));
        insert acc;
        Lead newLead = new Lead(firstName = 'Cole', lastName = 'Swain', company = 'BlueWave', leadSource = 'DES', Email = 'test@test.com', GPP_DES_ID__c = 'testDesIdNew', status = 'open', country = 'India') ;
        insert newLead;

        test.startTest();
        database.leadConvert lc = new database.leadConvert();
        lc.setLeadId(newLead.id);
        lc.setAccountId(acc.id);
        lc.setOwnerId(UserInfo.getUserId());
        lc.setOpportunityName('Cole Swain');

        leadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);

        Database.LeadConvertResult lcr = Database.convertLead(lc);

        System.assert(lcr.isSuccess());

        List<Lead> leads = [SELECT Id, GPP_DES_ID__c, Email FROM Lead WHERE GPP_DES_ID__c = 'testDesIdNew'];
        Lead lead = GpCrmI_TestUtils.instanciateRandomLead();
        lead.GPP_DES_ID__c = 'testDesId';
        lead.Email = leads.get(0).Email;

        // try to create a new lead with a different DES id but with an existing email
        GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent('anotherDesId', leads.get(0).Email);
        List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{
                event
        };

        //when
        GpCrmI_LeadHelper.processDESPlatformEvent(events);
        System.assertEquals(2, Limits.getEmailInvocations());
        test.stopTest();
    }

    @isTest
    static void shouldhHandleUnconvertedDuplicates_BeingWorkedOn() {

        List<Lead> leads = [SELECT Id, GPP_DES_ID__c, Email FROM Lead WHERE GPP_DES_ID__c = 'testDesId'];
        Lead lead = GpCrmI_TestUtils.instanciateRandomLead();
        lead.GPP_DES_ID__c = 'testDesId';
        lead.Email = leads.get(0).Email;

        // try to create a new lead with a different DES id but with an existing email
        GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent('anotherDesId', leads.get(0).Email);
        List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{
                event
        };

        test.startTest();
        GpCrmI_LeadHelper.processDESPlatformEvent(events);
        System.assertNotEquals(0, [Select id from DES_Proposal__c where Lead__c = :leads[0].id].size());
        test.stopTest();
    }

    @isTest
    static void shouldhHandleUnconvertedDuplicates_DisQualified() {

        List<Lead> leads = [SELECT Id, GPP_DES_ID__c, Email FROM Lead WHERE GPP_DES_ID__c = 'testDesId'];
        leads[0].Status = 'Disqualified';
        update leads;
        Lead lead = GpCrmI_TestUtils.instanciateRandomLead();
        lead.GPP_DES_ID__c = 'testDesId';
        lead.Email = leads.get(0).Email;

        // try to create a new lead with a different DES id but with an existing email
        GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent('anotherDesId', leads.get(0).Email);
        List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{
                event
        };

        test.startTest();
        GpCrmI_LeadHelper.processDESPlatformEvent(events);
        System.assertNotEquals(0, [Select id from DES_Proposal__c where Lead__c = :leads[0].id].size());
        test.stopTest();
    }

    @isTest
    static void shouldhHandle_NewLeads() {

        List<Lead> leads = [SELECT Id, GPP_DES_ID__c, Email FROM Lead WHERE GPP_DES_ID__c = 'testDesId'];
        Lead lead = GpCrmI_TestUtils.instanciateRandomLead();
        lead.GPP_DES_ID__c = 'testDesId';
        lead.Email = leads.get(0).Email;
        delete leads;

        // try to create a new lead with a different DES id but with an existing email
        GpCrmI_DES__e event = GpCrmI_TestUtils.instanciateDesPlatformEvent('testDesId', leads.get(0).Email);
        List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{
                event
        };

        test.startTest();
        GpCrmI_LeadHelper.processDESPlatformEvent(events);
        System.assertNotEquals(0, [Select id from DES_Proposal__c].size());
        test.stopTest();
    }

}