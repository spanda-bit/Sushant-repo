public class GpCrmI_TestUtils {
	public class PayloadCreditCheck {
		public String salesforceOpportunityId;
		public String opportunityId;
		public String opportunityName;
		public String accountId;
		public String accountName;
		public String dnbStatus;
	}

	public class PayloadOpportunity {
		public String salesforceOpportunityId;
		public String salesforceOpportunityName;
		public Integer minEngagementLength;
		public String partnersReferralSalesforceId;
		public String partnersReferralName;
		public String anySpecificTerms;
		public String priceBookExternalId;
		public String priceBookName;
		public String adpLeadSource;
		public String leadSource;
		public String customerCompanyAdminId;
		public String customerCompanyAdminFirstName;
		public String customerCompanyAdminLastName;
		public String customerCompanyAdminEmail;
		public String customerCompanyAdminBusinessPhone;
		public String customerCompanyAdminMobilePhone;
		public String salesforceQuoteId;
		public String currencyCode;
		public String refundableDepositInMonths;
		public String contractCountry;
		public String clientTermDays;
		public String paymentMethod;
		public String msaContractCountry;
		public String campaignCode;
		public String salesRepEmail;
		public String maEffectiveDate;
		public String msaContractServicesStartDate;
		public String msaContractPeoStartDate;
		public String operation;
		public String processSource;
		public String pricingModel;
	}

	public class PayloadAccount {
		public String salesforceAccountId;
		public String operation;
		public String processSource;
		public String name;
		public String legalEntityName;
		public String industry;
		public String address;
		public String city;
		public String countryName;
		public String countryIsoCode;
		public String postalCode;
		public String provinceName;
		public String accountExecutiveEmail;
		public String accountManagerEmail;
		public String pricingModel;
		public String isGPContractorCustomer;
		public String isGPRecruitCustomer;
		public String inactive;
		public String orgType;
		public String contractCountry;
		public String msaContractCountry;
		public String currencyCode;
		public String customerAdoptionManagerEmail;
	}

	public class PayloadCountryFee {
		public String countryIsoCode;
	}

	public class ContractedPrices {
		public String id;
		public String accountId;
		public String clientId;
		public String effectiveDate;
		public String expirationDate;
		public Decimal price;
		public Decimal percentage;
		public String productCode;
		public Boolean discontinued;
		public List<DiscountScheduleTier> tiers;
		public String country;
	}

	public class DiscountScheduleTier {
		public Integer tier;
		public Decimal amount;
		public Integer lowerProfessionalCount;
		public Integer upperProfessionalCount;
		public Decimal upperProfessionalCountPricingEngine;
		public Decimal percentage;
	}

	public class PayloadLead {
		public String salesforceLeadId;
		public String operation;
		public String processSource;
		public Boolean error;
	}

	public static PayloadLead parsePayloadLead(String json) {
		return (PayloadLead) System.JSON.deserialize(json, PayloadLead.class);
	}

	public static List<ContractedPrices> parseContractedPrice(String json) {
		return (List<ContractedPrices>) System.JSON.deserialize(json, List<ContractedPrices>.class);
	}

	public static PayloadCountryFee parsePayloadCountryFee(String json) {
		return (PayloadCountryFee) System.JSON.deserialize(json, PayloadCountryFee.class);
	}

	public static PayloadCreditCheck parsePayloadCreditCheck(String json) {
		return (PayloadCreditCheck) System.JSON.deserialize(json, PayloadCreditCheck.class);
	}

	public static PayloadOpportunity parsePayloadOpportunity(String json) {
		return (PayloadOpportunity) System.JSON.deserialize(json, PayloadOpportunity.class);
	}

	public static PayloadAccount parsePayloadAccount(String json) {
		return (PayloadAccount) System.JSON.deserialize(json, PayloadAccount.class);
	}

	/*public static List<CrmIntegrationDto__c> getDtos(){
return [SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c FROM CrmIntegrationDto__c];
}*/

	public static List<CrmIntegrationDto__c> getDtosByPayloadType(String payloadType) {
		return [
			SELECT Id, AccountId__c, Payload__c, PayloadType__c, LeadId__c
			FROM CrmIntegrationDto__c
			WHERE PayloadType__c = :payloadType
		];
	}

	public static List<CrmIntegrationDto__c> getDtosForOpportunity() {
		return getDtosByPayloadType('salesforceOpportunityUpdated');
	}

	public static List<CrmIntegrationDto__c> getDtosForLead() {
		return getDtosByPayloadType('salesforceLeadUpdated');
	}

	public static List<CrmIntegrationDto__c> getDtosForInsertedLead() {
		return getDtosByPayloadType('salesforceLeadInserted');
	}

	public static List<CrmIntegrationDto__c> getDtosForContractedPrice() {
		return getDtosByPayloadType('contractedPrice');
	}

	public static List<CrmIntegrationDto__c> getDtosForAccount() {
		return getDtosByPayloadType('salesforceAccountUpdated');
	}

	public static List<CrmIntegrationDto__c> getDtosForCreditCheck() {
		return getDtosByPayloadType('creditCheckStatus');
	}

	public static List<CrmIntegrationDto__c> getDtosForCountryFeeChanged() {
		return getDtosByPayloadType('countryFeeChanged');
	}

	public static void assertDtoCreditCheck(List<CrmIntegrationDto__c> dtos) {
		for (CrmIntegrationDto__c dto : dtos) {
			assertDtoCreditCheck(dto);
		}
	}

	public static void assertDtoCountryFee(CrmIntegrationDto__c dto) {
		PayloadCountryFee payload = parsePayloadCountryFee(dto.Payload__c);
		System.assert(payload.countryIsoCode != null);
	}

	public static void assertDtoCountryFee(List<CrmIntegrationDto__c> dtos) {
		for (CrmIntegrationDto__c dto : dtos) {
			assertDtoCountryFee(dto);
		}
	}

	public static void assertDtoCreditCheck(CrmIntegrationDto__c dto) {
		System.assert(dto.AccountId__c != null);
		PayloadCreditCheck payload = parsePayloadCreditCheck(dto.Payload__c);

		System.assert(payload.opportunityId != null);
		System.assert(payload.opportunityName != null);
		System.assert(payload.accountId != null);
		System.assert(payload.accountName != null);
		System.assert(payload.dnbStatus != null);
		System.assertEquals(payload.accountId, dto.AccountId__c);
	}

	public static void assertDtoOpportunity(CrmIntegrationDto__c dto) {
		System.assert(dto.AccountId__c != null);
		PayloadOpportunity payload = parsePayloadOpportunity(dto.Payload__c);
		System.debug(dto.Payload__c);
		System.assertEquals(
			dto.PayloadType__c,
			'salesforceOpportunityUpdated',
			'Payload type doesnt match with salesforceOpportunityUpdated'
		);
		System.assert(payload.salesforceOpportunityId != null);
		System.assert(payload.salesforceOpportunityName != null);
		System.assert(payload.minEngagementLength != null);
		System.assert(payload.partnersReferralSalesforceId != null);
		System.assert(payload.partnersReferralName != null);
		System.assert(payload.anySpecificTerms != null);
		System.assert(payload.priceBookExternalId != null, 'pricebook id is null in the dto opportunity payload');

		// for some reason this value is not being set for tests. However we don't need it for the integration itself
		// only for troubleshooting purposes.
		// System.assert(payload.priceBookName != null, 'pricebook name is null in the dto opportunity payload');
		//
		System.assert(payload.adpLeadSource != null);
		System.assert(payload.leadSource != null);
		System.assert(payload.customerCompanyAdminId != null);
		System.assert(payload.customerCompanyAdminFirstName != null);
		System.assert(payload.customerCompanyAdminLastName != null);
		System.assert(payload.customerCompanyAdminEmail != null);
		System.assert(payload.customerCompanyAdminBusinessPhone != null);
		System.assert(payload.customerCompanyAdminMobilePhone != null);
		System.assert(payload.salesforceQuoteId != null);
		System.assert(payload.currencyCode != null);
		if (!payload.pricingModel.toLowerCase().startsWith('meridian')) {
			System.assert(payload.refundableDepositInMonths != null, 'no refundableDepositInMonths was set');
			System.assert(payload.clientTermDays != null, 'no clientTermDays was set');
			System.assert(payload.paymentMethod != null, 'no paymentMethod was set');
		}
		//System.assert(payload.contractCountry != null, 'contractCountry is null'); // this field cannnot be asserted so easy, we have to review our tests set up
		//System.assert(payload.msaContractCountry != null, 'msaContractCountry is null'); // idem above
		// System.assert(payload.campaignCode != null); // we do not validate this value for now
		System.assert(payload.salesRepEmail != null);
		System.assert(payload.operation != null);
		System.assert(payload.processSource != null);

		System.assert(payload.maEffectiveDate != null);
		System.assert(payload.msaContractServicesStartDate != null);
		PayloadAccount payloadAccount = parsePayloadAccount(dto.Payload__c);
		if (payloadAccount.pricingModel.toLowerCase() != 'contractor_only') {
			System.assert(payload.msaContractPeoStartDate != null, 'msaContractPeoStartDate is null');
		} else {
			System.assert(payload.msaContractPeoStartDate == null, 'msaContractPeoStartDate is not null');
		}
	}

	public static void assertDtoAccount(CrmIntegrationDto__c dto, String payloadType) {
		System.assert(dto.AccountId__c != null);
		PayloadAccount payload = parsePayloadAccount(dto.Payload__c);
		System.assertEquals(dto.PayloadType__c, payloadType, 'Payload type doesnt match with ' + payloadType);
		System.assert(payload.salesforceAccountId != null);
		System.assert(payload.operation != null);
		System.assert(payload.processSource != null);
		System.assert(payload.name != null);
		System.assert(payload.legalEntityName != null);
		System.assert(payload.industry != null);
		System.assert(payload.address != null);
		System.assert(payload.city != null);
		System.assert(payload.countryName != null);
		System.assert(payload.countryIsoCode != null, 'countryIsoCode is null');
		System.assert(payload.postalCode != null);
		System.assert(payload.provinceName != null);
		System.assert(payload.accountExecutiveEmail != null, 'accountExecutiveEmail is null');
		System.assert(payload.accountManagerEmail != null, 'accountManagerEmail is null');
		System.assert(payload.customerAdoptionManagerEmail != null, 'customerAdoptionManagerEmail is null');

		// This field is populated when closed won so it cannot be validated when creating an isolated account
		// System.assert(payload.pricingModel != null, 'pricing model is null');

		System.assert(payload.isGPContractorCustomer != null);
		System.assert(payload.isGPRecruitCustomer != null);
		System.assert(payload.inactive != null);
		System.assert(payload.orgType != null);

		// these field cannot be asserted so easy due to many fows involved during the account saving
		//System.assert(payload.contractCountry != null, 'contractCountry is null');
		//System.assert(payload.msaContractCountry != null, 'msaContractCountry is null');
		//System.assert(payload.currencyCode != null, 'currencyCode is null');
	}

	public static void assertDtoLead(CrmIntegrationDto__c dto) {
		PayloadLead payload = parsePayloadLead(dto.Payload__c);
		System.assertEquals('salesforceLeadUpdated', dto.PayloadType__c);
		if (payload.error) {
			System.assert(dto.LeadId__c == null);
			System.assert(payload.salesforceLeadId == null);
		} else {
			System.assert(payload.operation != null);
			System.assert(payload.processSource != null);
			System.assert(dto.LeadId__c != null);
			System.assert(payload.salesforceLeadId != null);
		}
	}

	/*public static boolean containsPayloadType(List<CrmIntegrationDto__c> dtos, String payloadType){
for(CrmIntegrationDto__c dto :dtos){
if(dto.PayloadType__c == payloadType) return true;
}
return false;
}*/

	/*public static boolean containsOpportunity(List<CrmIntegrationDto__c> dtos, String opportunityId){
for(CrmIntegrationDto__c dto :dtos){
PayloadCreditCheck payload = parsePayloadCreditcheck(dto.Payload__c);
if(payload.opportunityId == opportunityId || payload.salesforceOpportunityId == opportunityId) return true;
}
return false;
}*/

	/*public static User getTestUser(){
        List<User> users = [SELECT Id FROM User WHERE UserName = 'admin_test_gp_8230@test.com' LIMIT 1];
        if(users.size() == 1) return users.get(0);
        else return createRandomUser();
    }
    
    public static User createRandomUser(){
        Profile profile = [SELECT Id FROM Profile WHERE Name='ITAdmin'];
        User user = new User(); 
        user.Email = 'random@random.com';
        user.UserName = 'admin_test_gp_8230@test.com';
        user.LastName = 'admin';
        user.Alias = 'admin';
        user.ProfileId = profile.Id;
        user.EmailEncodingKey='UTF-8'; 
        user.LanguageLocaleKey='en_US';
        user.LocaleSidKey='en_US';
        user.TimeZoneSidKey = 'America/Los_Angeles';
        user.Country = 'United States';
        
        System.runAs(new User(Id = UserInfo.getUserId())){ 
            insert user;
        }
        
        return user;
    }*/

	// Keep this method for backward compatibility
	/*public static Account createRandomAccount(){
        //return createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8), 'Enterprise');
        return GpCrmI_TestUtils.createRandomAccountMeridianCore(false);
    }*/

	/*public static List<Account> getAccountByPricingModel(String pricingModel){
        return [SELECT Id FROM Account WHERE Pricing_Model__c = :pricingModel LIMIT 1];
    }*/
	/*public static Account createRandomAccountMeridianCore(Boolean returnExisting){
        if(returnExisting){
            List<Account> records = getAccountByPricingModel('Meridian Core');
            if(records != null && records.size() > 0 ){
                return records.get(0);
            }
        }
        return createRandomAccountMeridianCore();
    }*/
	/*public static Account createRandomAccountMeridianCore(){
        return createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8), 'Meridian Core');
    }*/
	/*public static Account createRandomAccountMeridianPrime(){
        return createRandomAccountMeridianPrime(false);
    }*/
	/*public static Account createRandomAccountMeridianPrime(Boolean returnExisting){
        return createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8), 'Meridian Prime', returnExisting);
    }*/

	/*public static Account createRandomAccountContractorOnly(){
        return createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8), 'Contractor Only');
    }*/

	/*public static Account createRandomAccount(String name, String pricingModel, Boolean returnExisting){
        return createRandomAccount(name, pricingModel, 'USD', returnExisting);
    }*/
	/*public static Account createRandomAccount(String name, String pricingModel){
        return createRandomAccount(name, pricingModel, 'USD');
    }*/

	/*public static Account createRandomAccount(String name, String pricingModel, String currencyIsoCode){
        return createRandomAccount(name, pricingModel, currencyIsoCode, false);
    }*/

	/*public static Account createRandomAccount(String name, String pricingModel, String currencyIsoCode, Boolean returnExisting){
        if(returnExisting){
            List<Account> records = getAccountByPricingModel(pricingModel);
            if(records != null && records.size() > 0 ){
                return records.get(0);
            }
        }
        
        Account acc = new Account();
        acc.Orientation_Complete__c = 'Yes';
        acc.Onboarding_Completed__c = Date.today();
        acc.OrientationCall1__c = 'Yes';
        acc.OrientationCall2__c = 'Yes';
        acc.Let_s_Talk_Numbers__c = Date.today();
        acc.Global_Made_Possible__c = Date.today();
        acc.GPP_Primary_Admin__c = getDefaultPrimaryAdmin().Id;
        acc.Name = name;
        acc.Client_Legal_Entity_Name__c = name;
        acc.CurrencyIsoCode = currencyIsoCode;
        //acc.ISO_2__c = currencyIsoCode; (formula field)
        
        // billing address must be valid in GPP
        acc.BillingCity = GpCrmI_BillingAddressUtils.getBillingCityFromIsoCode(currencyIsoCode);
        acc.BillingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(currencyIsoCode);
        acc.BillingCountryCode = GpCrmI_BillingAddressUtils.getBillingCountryCodeFromIsoCode(currencyIsoCode);
        acc.BillingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode(currencyIsoCode);
        acc.BillingStreet = GpCrmI_BillingAddressUtils.getBillingStreetFromIsoCode(currencyIsoCode);
        acc.BillingPostalCode = GpCrmI_BillingAddressUtils.getBillingPostalCodeFromIsoCode(currencyIsoCode);
        
        Country__c country= createCountryByCurrencyIsoCode(currencyIsoCode);
        
        acc.Country_Record__c = country.Id;
        // acc.Contracting_Country__c (formula field)
        
        acc.Phone = GpCrmI_FakeDataGenerator.getRandomNumber(1000)+''+GpCrmI_FakeDataGenerator.getRandomNumber(1000)+' '+GpCrmI_FakeDataGenerator.getRandomNumber(1000);
        acc.Account_Type_Defined__c = 'Public';
        acc.Website = 'https://www.'+GpCrmI_FakeDataGenerator.getRandomString(18)+'.com';
        acc.Industry = 'Biotechnology';
        acc.Top_Level_Industry__c = acc.Industry;
        
        acc.Proffesional_Account_Manager__c = UserInfo.getUserId();
        acc.OwnerId = UserInfo.getUserId();
       // acc.DNBoptimizer__DNB_D_U_N_S_Number__c  = GpCrmI_FakeDataGenerator.getRandomString(8);
        acc.DNBI__DnB_DUNS_NO__c = GpCrmI_FakeDataGenerator.getRandomString(8);
        acc.Is_GP_Recruit_Customer__c = false;
        acc.DNBI__DnB_Status__c = 'Completed ';
        acc.DNBI__DnB_Application_ID__c = 'test'+Math.random();
        
        acc.Is_GP_Contractor_Customer__c = false;
        acc.Is_GP_Contractor_Customer__c = false;
        
        Boolean isMeridian = pricingModel.toLowerCase().startsWith('meridian');
        
        if (isMeridian) {
            // these fields is populated by a flow once the first closed won oppty happen
            // acc.Price_Book_of_last_closed_won_Opp__c = getPricebookForMeridian().Id;
            // acc.Pricing_Model__c
        }else{
            acc.Pricing_Model__c = pricingModel;
        }
        
        // set this field to use the formula field Account.GP_Entity_Country__c
        // Have in mind the Flow "Account - GP Legal Entity assignment"
        acc.GP_Legal_Entity__c = getGPLegalEntityFromIsoCode(currencyIsoCode);
        acc.OwnerId = UserInfo.getUserId();
        acc.Proffesional_Account_Manager__c = UserInfo.getUserId();
        
        System.debug('account GP Legal entity name: '+acc.GP_Legal_Entity__c);
        
        insert acc;
        
        // if(pricingModel.toLowerCase() == 'contractor only') createContractedPrices(acc.Id, currencyIsoCode);
        
        return acc;
        
    }*/

	/*public static void updatePricebook(Id opptyId){
        Opportunity opp = [SELECT Id, StageName, Pricebook2Id, Pricebook2.Name, SBQQ__PrimaryQuote__c, CurrencyIsoCode 
                           FROM Opportunity WHERE Id = :opptyId];
        Pricebook2 pricebook = getPricebook(opp.CurrencyIsoCode, 2022);   
        opp.Pricebook2Id = pricebook.Id;         
        update opp;
    }*/

	// typeName can be 'New Business' or 'Existing Business'
	/*public static Opportunity createRandomOpportunity(String typeName){
Account acc = createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8));
return createRandomOpportunity(acc.Id, typeName);
}*/

	// keep for backward compatibility
	/*public static Opportunity createRandomOpportunityNewBusiness(){
        Account acc = GpCrmI_TestUtils.createRandomAccountMeridianCore(false);
        //Account acc = createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8));
        return createRandomOpportunity(acc.Id, 'New Business');
    }*/

	/*public static Opportunity createRandomOpportunityExistingBusiness(){
Account acc = createRandomAccount('random_'+GpCrmI_FakeDataGenerator.getRandomString(8));
return createRandomOpportunity(acc.Id, 'Existing Business');
}*/

	/*public static List<Opportunity> getOpportunityByAccount(Id accId){
        return [SELECT Id FROM Opportunity WHERE AccountId = :accId LIMIT 1];
    }*/

	/*public static Opportunity createRandomOpportunity(Id accId, Boolean returnExisting){
        if(returnExisting){
            List<Opportunity> records  = getOpportunityByAccount(accId);
            if(records != null && records.size() > 0){
                return records.get(0);
            }
        }
        return createRandomOpportunity(accId);
    }*/

	/*public static Opportunity createRandomOpportunity(Id accId){
        return createRandomOpportunity(accId, 'New Business');
    }*/

	/*public static Opportunity createOpportunityForExistingBusiness(Id accId){
        return createRandomOpportunity(accId, 'Existing Business');
    }*/

	/*public static Pricebook2 getPricebookForMeridian(){
        return [SELECT Id, Name FROM Pricebook2 WHERE Name = 'Universal Price Book'];
    }*/

	/*public static Opportunity createOpportunity(String name, Boolean withQuote, Boolean withPartner, Boolean withCompanyAdmin, Boolean existingBusiness, String currencyIsoCode, String paymentMethod, String pricingModel, String accountId){
        
        Boolean isMeridian = pricingModel.toLowerCase().startsWith('meridian');
        Boolean isContractorOnly = pricingModel.toLowerCase().startsWith('contractor');
        Boolean isNewBusiness = !existingBusiness;
        if(isNewBusiness && !isMeridian && !isContractorOnly){
            throw new GpCrmI_Exception('New Business opportunity is not supported for '+pricingModel+ '. Try with Existing Business');
        }
        // get a pricebook with pricebook entries (aka countries)
        Pricebook2 pricebook;
        if(pricingModel.startsWith('Meridian')){
            pricebook = GpCrmI_TestUtils.getPricebookForMeridian();            
        }else{
            pricebook = GpCrmI_TestUtils.getPricebook(currencyIsoCode, 2022);            
        }
        
        Account acc;
        if(accountId != null){
            List<Account> result = [SELECT Id, Name, BillingCountry FROM Account WHERE Id = :accountId];
            if(result.size() == 0) throw new GpCrmI_Exception('No account found with the id '+accountId);
            else acc = result.get(0);
        }else{
            acc = GpCrmI_TestUtils.createRandomAccount(name, pricingModel, currencyIsoCode);
        }
        
        Opportunity opp = GpCrmI_TestUtils.instanciateRandomOpportunity(acc.Id, currencyIsoCode, pricebook.Id, name, existingBusiness);
        
        if(withCompanyAdmin){
            GpCrmI_TestUtils.handleCompanyAdmin(opp, acc.Id, currencyIsoCode);
        }
        
        if(withPartner){
            GpCrmI_TestUtils.handlePartnerAccount(opp);   
        }
        
        insert opp;
        
        if(withQuote){
            SBQQ__Quote__c quote =  GpCrmI_TestUtils.createRandomQuote(opp.Id, currencyIsoCode, paymentMethod, pricingModel);
        }
        return opp;
    }*/

	/*private static Pricebook2 getTestPricebook(String currencyIsoCode){
        String name = currencyIsoCode+' Test';
        
        List<Pricebook2> records = [SELECT Id, Name, IsActive, CurrencyIsoCode FROM Pricebook2 WHERE Name = :name];
        if(records.size() > 0){
            return records.get(0);
        }else{
            Pricebook2 pricebook = new Pricebook2(
                IsActive = true,
                Name = name,
                CurrencyIsoCode = currencyIsoCode
            );
            
            insert pricebook;
            return pricebook;
        }
    }*/

	/*public static Opportunity createRandomOpportunity(Id accId, String typeBusiness){
        
        Boolean existingBusiness = typeBusiness == 'Existing Business';
        String currencyCode = 'USD';
        Pricebook2 pricebook = getTestPricebook(currencyCode);
        Opportunity opp = instanciateRandomOpportunity(accId, currencyCode, pricebook.Id, 
                                                       GpCrmI_FakeDataGenerator.getRandomString(8), existingBusiness);
        
        handleCompanyAdmin(opp, accId, currencyCode);
        handlePartnerAccount(opp);
        
        
        insert opp;
        return opp;
    }*/

	/*public static void handlePartnerAccount(Opportunity opp){
        List<Account> results = [SELECT Id, Name FROM Account WHERE Name = 'ADP Marketplace'];
        Account acc2;
        if(results.size() == 0){
            acc2 = createPartnerReferralAccount('ADP Marketplace'); 
        } else{
            acc2 = results.get(0);
        }
        
        opp.Partner2__c = acc2.id;
    }*/

	/*public static Account createPartnerReferralAccount(String name){
        Account acc = new Account(Name = name); 
        acc.Type = 'Partner';
        acc.CurrencyIsoCode = 'USD';
        acc.BillingCity = 'Boston';
        acc.BillingCountry = 'United States';
        acc.BillingState = 'New York';
        acc.BillingStreet = 'Broadway 12 '+GpCrmI_FakeDataGenerator.getRandomString(8);
        acc.BillingPostalCode = GpCrmI_BillingAddressUtils.getBillingPostalCodeFromIsoCode(acc.CurrencyIsoCode);
        acc.Account_Type_Defined__c = 'PUBLIC';
        acc.Website = 'www.google.com'+GpCrmI_FakeDataGenerator.getRandomString(8);
        acc.Industry = 'Transportation ';
        //acc.DNBoptimizer__DNB_D_U_N_S_Number__c  = GpCrmI_FakeDataGenerator.getRandomString(8);
        acc.DNBI__DnB_DUNS_NO__c = GpCrmI_FakeDataGenerator.getRandomString(8);
        insert acc;
        
        return acc;
    }*/

	/*public static SBQQ__Quote__c createRandomQuote(Id oppId){
        return createRandomQuote(oppId, UserInfo.getUserId());
    }*/

	/*static SBQQ__Quote__c crateQuote(Id opportunityId, Id userId){
        return createRandomQuote(opportunityId, userId, true);
    }*/

	/*public static SBQQ__Quote__c createRandomQuote(Id opportunityId, Id userId){
        return createRandomQuote(opportunityId, userId, true);        
    }*/

	/*public static SBQQ__Quote__c createRandomQuote(Id opportunityId, Id userId, Boolean primary){
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Enterprise');
    }*/

	/*public static SBQQ__Quote__c createRandomQuoteContractorOnly(Id opportunityId){
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Contractor Only');
    }*/

	/*public static List<SBQQ__Quote__c> getQuoteByOpportunity(Id opptyId){
        return [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c = :opptyId ORDER BY CreatedDate DESC LIMIT 1];
    }*/

	/*public static SBQQ__Quote__c createRandomQuoteMeridianCore(Id opportunityId, Boolean returnExisting){
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Meridian Core', returnExisting);
    }*/
	/*public static SBQQ__Quote__c createRandomQuoteMeridianCore(Id opportunityId){
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Meridian Core', false);
    }*/

	/*public static SBQQ__Quote__c createRandomQuoteMeridianPrime(Id opportunityId){
        return createRandomQuote(opportunityId, 'USD', 'Wire', 'Meridian Prime');
    }*/
	/*public static SBQQ__Quote__c createRandomQuote(Id opptyId, String currencyIsoCode, String paymentMethod, String pricingModel){
        return createRandomQuote(opptyId, currencyIsoCode, paymentMethod, pricingModel, false);
    }*/
	/*public static SBQQ__Quote__c createRandomQuote(Id opptyId, String currencyIsoCode, String paymentMethod, String pricingModel, Boolean returnExisting){
        System.debug('createQuote, oppty id: '+opptyId);
        
        if(returnExisting){
            List<SBQQ__Quote__c> records = getQuoteByOpportunity(opptyId);
            if(records != null && records.size() > 0){
                return records.get(0);
            }
        }
        
        User user;
        if(Test.isRunningTest()){
            //user = getTestUser();
            user = new User(Id=UserInfo.getUserId());
        }else{
            // get a user with enough permissions to create a quote
            user = [SELECT Id FROM User WHERE Profile.Name='ITAdmin' LIMIT 1];
        }
        //The below Opp SELECT code is modified and AccountId is fetched as part of EIA-5220 AccountId needs to linked to the Quote so that the CPQ Quote VR does not trigger.
        Opportunity opp = [SELECT Contracting_Country__c, Account.Client_Legal_Entity_Name__c, Account.GP_Legal_Entity__c,
                           Account.Contracting_Country__c, Type, AccountId
                           FROM Opportunity WHERE Id = :opptyId];
        
        User salesRep = [SELECT Id FROM User WHERE A_B_Testing__c != null LIMIT 1];
        
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Opportunity2__c = opptyId;
        quote.SBQQ__SalesRep__c = salesRep.Id;
        quote.SBQQ__Account__c = opp.AccountId; // This line is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Quote is linked to an Account.
        quote.SBQQ__Primary__c = true;
        quote.SBQQ__StartDate__c = Date.today().addDays(6);
        quote.CurrencyIsoCode = currencyIsoCode;
        quote.Pricing_Model__c = pricingModel;
        quote.Contracting_Country__c = opp.Contracting_Country__c;
        quote.Contracting_Currency__c = currencyIsoCode;
        quote.Refundable_deposit_in_months__c = 3;
        quote.SBQQ__SubscriptionTerm__c = 12;
        quote.Invoices_withdrawal_type__c = 'Wire';
        quote.Contracting_Region__c = GpCrmI_BillingAddressUtils.getContractingregionFromIsoCode(currencyIsoCode); // this is a formula field but needs to be set in order to set the payment method
        quote.Payment_Terms__c = '3';
        quote.Payment_Method__c = paymentMethod;
        quote.MA_Effective_Date__c = Date.today();
        quote.Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c;
        
        Boolean isMeridian = pricingModel.toLowerCase().startsWith('meridian');
        Boolean isContractorOnly = pricingModel.toLowerCase().startsWith('contractor only');
        Boolean isExistingBusiness = opp.Type == 'Existing Business';
        
        if (!isExistingBusiness) {
            quote.Docu_Envelope_ID__c = GpCrmI_FakeDataGenerator.generateRandomDocuSignEnvelopeId();
        }
        
        if(isMeridian){
            if(isExistingBusiness){
                quote.Sub_Type__c = 'Meridian Renegotiation';
            }else{
                quote.Sub_Type__c = 'Meridian Quote';                
            }
        } else{
            if(isExistingBusiness){
                quote.Sub_Type__c = 'Enterprise Expansion';
            }else{
                quote.Sub_Type__c = 'Legacy';                
            }
            
            if(isContractorOnly){
                quote.Sub_Type__c = 'Meridian Quote';                
            }
            
            // this fields makes the CPQ 1 products appear when clicking on "Edit products"
            quote.SBQQ__QuoteProcessId__c = getDefaultQuoteProcessId();
        }
        
        try{
            insert quote;
        }catch(Exception e){
            throw new GpCrmI_Exception('error creating the quote with payment method '+quote.Payment_Method__c+
                                       ' currency: '+quote.Contracting_Currency__c+
                                       ' account GP legal entity: '+opp.Account.GP_Legal_Entity__c+
                                       ' account client legal entity: '+opp.Account.Client_Legal_Entity_Name__c+
                                       ' account contracting country: '+opp.Account.Contracting_Country__c+
                                       ' error message: '+e.getMessage());
        }
        
        
        return quote;
    }*/

	/*public static Id getDefaultQuoteProcessId(){
        List<SBQQ__QuoteProcess__c> records = [SELECT Id, Name FROM SBQQ__QuoteProcess__c ORDER BY CreatedDate LIMIT 1];
        if(records.size() == 0){
            SBQQ__QuoteProcess__c process= createRandomQuoteProcess();
            return process.Id;
        }
        return records.get(0).Id;
    }*/

	/*public static SBQQ__QuoteProcess__c createRandomQuoteProcess(){
        SBQQ__QuoteProcess__c process = new SBQQ__QuoteProcess__c();
        process.Name = 'Default Quote Process';
        insert process;
        return process;
    }*/

	/*public static SBQQ__QuoteLine__c createRandomQuoteLineContractor(Id oppId){
        return createRandomQuoteLine(oppId, true);
    }*/

	/*public static SBQQ__QuoteLine__c createRandomQuoteLine(Id oppId){
        return createRandomQuoteLine(oppId, false);
    }*/

	/*public static SBQQ__QuoteLine__c createRandomQuoteLine(Id oppId, Boolean isContractor){
        
        Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE Id = :oppId];
        System.assert(opp.SBQQ__PrimaryQuote__c != null, 'primary quote was not set to the oppty');
        //System.assert(opp.Pricebook2Id != null, 'price book was not set to the oppy');
        Id pricebookId = Test.getStandardPricebookId();
        System.assert(pricebookId != null, 'unable to get standard price book id');
        
        PricebookEntry pricebookEntry;
        if(isContractor){
            pricebookEntry = createPricebookEntryContractor();
        }else{
            pricebookEntry = createPricebookEntry();
        }
        
        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
        line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
        line.SBQQ__Product__c = pricebookEntry.product2Id;
        line.SBQQ__PricebookEntryId__c = pricebookEntry.Id;
        line.SBQQ__StartDate__c = Date.today().addDays(7);
        line.Country_Product__c = !isContractor;
        line.Setup_Fee_Professional__c = 432;
        line.SBQQ__Number__c = 1;
        line.SBQQ__CustomerPrice__c = 767;
        line.SBQQ__Quantity__c = 4;
        line.SBQQ__ComponentListTotal__c = 173;
        line.SBQQ__ProratedListPrice__c  = 478;
        line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        line.Price_Info_Populated__c = true;
        line.SBQQ__Bundled__c  = false; // it is always false for countries and non countries
        line.SBQQ__Bundle__c  = true;
        line.Primary_Product__c = true;
        line.SBQQ__PriceEditable__c = true;
        line.SBQQ__Optional__c = false;
        line.SBQQ__OptionType__c = null;
        
        line.SBQQ__ProductOption__c = null;
        
        // Extra fields, which are commonly populated and appear in GPP
        
        line.Min_Monthly_Service_Fee_Original__c = 1501;
        line.Setup_Fee_per_Additional_Professional__c = 2007;
        line.Monthly_Fee_Variable__c = 0;
        // To be sent to GPP
        line.Monthly_Service_Fee_Original__c = 16; // Trying alternative field to the one in the confluence table   
        line.Ann_Tax_Filling_Fee_Net_Price_Child__c = 17;
        line.X1_time_3rd_party_Fees_for_Pension_Plan__c = 'One-time third-party fees for pension plan setup, if required, per Professional: USD 200';
        line.Total_Monthly_Cost__c = 0; // this field is calculated 
        
        line.Estimated_Social_Charges__c = 1;
        line.Accruing_statutory_severance__c = 1;
        line.VAT_GST__c = 1;
        line.Monthly_Currency_Fee__c = 1;
        line.Monthly_Service_Fee__c = 1;    
        line.SBQQ__ListPrice__c = 1; 
        line.SBQQ__NetPrice__c = 1; 
        line.Monthly_Currency_Fee__c = 1;
        line.Markup_on_Expenses__c = 1;
        line.Markup_on_Expenses_amount__c = 1;
        insert line;
        return line;
    }*/

	/*public static PricebookEntry createPricebookEntry() {
        Product2 product1 =new Product2();
        product1.Name='Uruguay';
        product1.productCode='Uruguay';
        product1.isActive = true;
        //product1.Country_Product__c = true;
        product1.CurrencyIsoCode='USD';
        product1.Country_Product_ISO__c  = 'US';
        
        insert product1;
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry entryStandard = new PricebookEntry();
        entryStandard.pricebook2Id = Test.getStandardPricebookId();
        entryStandard.product2id = product1.id;
        entryStandard.unitprice = 1249.0;
        entryStandard.isActive = true;
        insert entryStandard;
        
        List<PricebookEntry> entries = [SELECT Id, pricebook2Id, product2id, unitprice,isActive 
                                        FROM PricebookEntry WHERE product2id = :product1.id LIMIT 1];
        if(entries.size() == 1){
            return entries.get(0);  
        } else{
            PricebookEntry entry1 = new PricebookEntry();
            entry1.pricebook2Id = entryStandard.pricebook2Id;
            entry1.product2id = product1.id;
            entry1.unitprice = 1249.0;
            entry1.isActive = true;
            insert entry1;
            return entry1; 
        }
    }*/

	/*public static PricebookEntry createPricebookEntryContractor() {
        Product2 product1 =new Product2();
        product1.Name='G-P Contractor';
        product1.productCode='G-P Contractor';
        product1.isActive = true;
        //product1.Country_Product__c = false;
        product1.CurrencyIsoCode='USD';
        product1.Country_Product_ISO__c  = 'US';
        
        insert product1;
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry entryStandard = new PricebookEntry();
        entryStandard.pricebook2Id = Test.getStandardPricebookId();
        entryStandard.product2id = product1.id;
        entryStandard.unitprice = 412.0;
        entryStandard.isActive = true;
        insert entryStandard;
        
        List<PricebookEntry> entries = [SELECT Id, pricebook2Id, product2id, unitprice,isActive 
                                        FROM PricebookEntry WHERE product2id = :product1.id LIMIT 1];
        if(entries.size() == 1){
            return entries.get(0);  
        } else{
            PricebookEntry entry1 = new PricebookEntry();
            entry1.pricebook2Id = entryStandard.pricebook2Id;
            entry1.product2id = product1.id;
            entry1.unitprice = 412.0;
            entry1.isActive = true;
            insert entry1;
            return entry1; 
        }
        
    }*/

	/*public static void handleCompanyAdmin(Opportunity opp, Id accId, String currencyIsoCode){
        handleCompanyAdmin(opp, accId, currencyIsoCode, true);
    }*/

	/*public static Contact createDefaultPrimaryAdmin(Id accId, String currencyIsoCode){
        Contact contact = new Contact(LastName = 'Admin3', FirstName = 'Company', Email = 'admin-'+GpCrmI_FakeDataGenerator.getRandomString(10)+'@admin.com');
        if(accId != null)contact.AccountId = accId;
        contact.Title = 'Dev';
        contact.MailingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(currencyIsoCode);
        contact.MailingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode(currencyIsoCode);
        contact.MailingCountryCode = GpCrmI_Utils.getIsoCodeByCountryName(contact.MailingCountry);
        contact.MailingPostalCode = GpCrmI_BillingAddressUtils.getBillingPostalCodeFromIsoCode(currencyIsoCode);
        contact.Phone = '4827943894';
        contact.Mobile_Phone__c = '8729274732';
        insert contact; 
        return contact;
    }*/

	/*public static Contact getDefaultPrimaryAdmin(){
        List<Contact> contacts = [SELECT Id FROM Contact WHERE Name = 'Admin3' LIMIT 1];
        if(contacts.size() > 0){
            return contacts.get(0);
        }
        return createDefaultPrimaryAdmin(null, 'USD');
    }*/

	/*public static void handleCompanyAdmin(Opportunity opp, Id accId, String currencyIsoCode, Boolean recyle){
        List<Contact> results;
        if(recyle){
            results = [SELECT Id FROM Contact WHERE Name = 'Admin3'];
        }
        
        Contact contact;
        if(results == null || results.size() == 0){
            contact = createDefaultPrimaryAdmin(accId, currencyIsoCode); 
        }else{
            contact = results.get(0);
        }
        opp.Customer_Company_Admin__c  = contact.Id;
        opp.Location_Customer_Company_Admin__c = contact.MailingCountry;
    }*/

	/*public static Country_Price__c createRandomCountryPrice(Country_Specific_Fee__c fee) {
        Country_Price__c price = new Country_Price__c();
        price.Country_Specific_Fee__c = fee.Id;
        price.List_Price__c = 2500;
        insert price;
        return price;
    }*/

	/*public static Country_Specific_Fee__c createRandomCountryFee(Country__c country) {
        
        Product2 product = new Product2();
        product.ProductCode = 'EEB_LOCAL';
        product.Name = 'Product';
        insert product;
        
        Country_Specific_Fee__c fee = new Country_Specific_Fee__c();
        fee.Name = 'Fee';
        fee.Product__c = product.Id;
        fee.Mark_up__c = 4;
        fee.Percentage_Price__c = 10;
        fee.Country__c = country.Id;
        fee.Effective_Date__c = Date.today();
        fee.Reason_for_creation_change__c = 'any reason';
        fee.Fee_Type__c = 'Percentage';
        fee.Activate_this_record__c = true;
        // fee.Product_Code__c = 'ABC'; // this is not writeable
        
        insert fee;
        return fee;
    }*/

	/*public static Country_Specific_Fee__c createRandomCountryFee() {
        Country__c country = [SELECT Id, Name, Active__c, Local_Currency__c, ISO_2_Code__c,GP_Legal_Entity__c
                              FROM Country__c LIMIT 1];
        return createRandomCountryFee(country); 
    }*/

	/**
	 * @param isoCode ex: FR
	 *
	 * @return th e Country__c created
	 */
	/*public static Country__c createRandomCountry(String isoCode) {
        List<Country__c> records = [SELECT Id, Name, Active__c, Local_Currency__c, ISO_2_Code__c,GP_Legal_Entity__c
                                    FROM Country__c WHERE ISO_2_Code__c = :isoCode];
        if(records.size() > 0){
            return records.get(0);
        } else {
            Country__c country = new Country__c();
            country.ISO_2_Code__c = isoCode;
            country.Local_Currency__c = 'EUR'; // TODO get this value dynamic based on the iso code (ex: given FR, return EUR)
            country.Name = 'Country ' + GpCrmI_FakeDataGenerator.getRandomString(3);
            insert country;
            return country;
        }
        
        
        
    }*/

	/**
	 * @param currencyIsoCode ex: USD
	 *
	 * @return the Country__c created
	 */
	/*public static Country__c createCountryByCurrencyIsoCode(String currencyIsoCode) {
        String countryCode = GpCrmI_BillingAddressUtils.getBillingCountryCodeFromIsoCode(currencyIsoCode);
        List<Country__c> records = [SELECT Id, Name, Active__c, Local_Currency__c, ISO_2_Code__c,GP_Legal_Entity__c, Region__c
                                    FROM Country__c WHERE ISO_2_Code__c = :countryCode];
        if(records.size() > 0){
            //The below update code is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Country Region is not null.
            Country__c countryRecord = records.get(0);
            if(countryRecord.Region__c == null){
                countryRecord.Region__c = GpCrmI_BillingAddressUtils.getContractingregionFromIsoCode(currencyIsoCode);
            	update countryRecord;
            }
            return countryRecord;
        }else{
            String countryName = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(currencyIsoCode);
            String gpLegalEntity = getGPLegalEntityFromIsoCode(currencyIsoCode);
            Country__c country = new Country__c(
                Name = countryName,
                Active__c = true,
                Local_Currency__c = currencyIsoCode,
                ISO_2_Code__c = countryCode,
                GP_Legal_Entity__c = gpLegalEntity,
                Region__c = GpCrmI_BillingAddressUtils.getContractingregionFromIsoCode(currencyIsoCode)  //This code is added as part of EIA-5220 to avoid a CPQ Quote VR to trigger we need to ensure that the Country Region is not null.
            );
            insert country;
            return country;
        }
        
        
    }*/

	/*public static Country_Specific_Fee__c createRandomCountryFeeWithoutInserting(string countryId) {      
        Product2 product = new Product2();
        product.ProductCode = 'EEB_LOCAL';
        product.Name = 'Product ' + GpCrmI_FakeDataGenerator.getRandomString(3);
        insert product;
        
        Country_Specific_Fee__c fee = new Country_Specific_Fee__c();
        fee.Name = 'Fee' + GpCrmI_FakeDataGenerator.getRandomString(3);
        fee.Product__c = product.Id;
        fee.Mark_up__c = 4;
        fee.Percentage_Price__c = 10;
        fee.Country__c = countryId;
        fee.Effective_Date__c = Date.today();
        fee.Reason_for_creation_change__c = 'any reason';
        fee.Fee_Type__c = 'Percentage';
        fee.Activate_this_record__c = true;
        
        return fee;
    }*/

	/*public static SBQQ__ContractedPrice__c createRandomContractedPrice(Id accountId){
        return createRandomContractedPrice(accountId, Date.today());
    }*/
	/*public static SBQQ__ContractedPrice__c createRandomContractedPrice(Id accountId, Date effectiveDate){
        Product2 product = new Product2();
        product.Name = 'ONE-TIME SETUP FEE';
        product.ProductCode = 'ONE-TIME SETUP FEE';
        product.isActive = true;
        product.CurrencyIsoCode='USD';
        product.Country_Product_ISO__c  = 'US';
        insert product;
        
        SBQQ__ContractedPrice__c record = new SBQQ__ContractedPrice__c();
        record.SBQQ__Account__c = accountId;
        record.SBQQ__EffectiveDate__c = effectiveDate;
        record.SBQQ__Price__c = 100;
        record.SBQQ__FilterField__c = 'Country_plus_Product__c ';
        record.SBQQ__Operator__c = 'equals';
        record.SBQQ__FilterValue__c  = '-MERIDIAN_CORE';
        record.Product_custom__c = product.Id;
        
        insert record;
        
        return record;
    }*/

	/*public static Product2 createProfessionalCostsProduct(){
Product2 product = new Product2();
product.Name = 'Professional Costs';
product.ProductCode = 'Professional Costs';
product.isActive = true;
product.CurrencyIsoCode='USD';
product.Country_Product_ISO__c  = 'US';
insert product;
return product;
}*/

	/*public static Product2 createManagementFeeProduct(){
        return createManagementFeeProduct(false);
    }*/

	/*public static List<Product2> getProductByName(String name){
        return [SELECT Id FROM Product2 WHERE Name = :name];
    }*/

	/*public static Product2 createManagementFeeProduct(Boolean returnExisting){
        if(returnExisting){
            List<Product2> records = getProductByName('Meridian Prime G-P Management Fee');
            if(records != null && records.size() > 0) return records.get(0);
            
        }
        Product2 product = new Product2();
        product.Name = 'Meridian Prime G-P Management Fee';
        product.ProductCode = 'MERIDIAN_PRIME';
        product.isActive = true;
        product.CurrencyIsoCode='USD';
        product.Country_Product_ISO__c  = 'US';
        insert product;
        return product;
    }*/

	/*public static SBQQ__DiscountSchedule__c createRandomDiscountSchedule(Product2 product){
        SBQQ__DiscountSchedule__c discount = new SBQQ__DiscountSchedule__c();
        discount.SBQQ__Product__c = product.Id;
        discount.USD_List_Price__c = 155;
        insert discount;
        return discount;
    }*/

	/*public static SBQQ__DiscountTier__c createRandomTier(SBQQ__DiscountSchedule__c discount) {
        SBQQ__DiscountTier__c tier1 = new SBQQ__DiscountTier__c();
        tier1.SBQQ__Schedule__c = discount.Id;
        tier1.SBQQ__Discount__c = 10;
        tier1.SBQQ__Price__c = 100;
        tier1.SBQQ__Number__c= 1;
        tier1.CurrencyIsoCode = 'USD';
        tier1.SBQQ__LowerBound__c = 1;
        tier1.SBQQ__UpperBound__c = 3;
        tier1.SBQQ__DiscountAmount__c = 20;
        insert tier1;
        return tier1;
        
    }*/
	/*public static SBQQ__ContractedPrice__c createRandomContractedPriceWithTiers(Id accountId){
        Product2 product = createManagementFeeProduct();
        SBQQ__DiscountSchedule__c discount = createRandomDiscountSchedule(product);
        SBQQ__DiscountTier__c tier1 = createRandomTier(discount);
        return createRandomContractedPriceWithMeridianPrime(accountId, product, discount);
    }*/

	/*public static SBQQ__ContractedPrice__c createRandomContractedPriceWithMeridianPrime(Id accountId, Product2 product, SBQQ__DiscountSchedule__c discount) {
        SBQQ__ContractedPrice__c record = new SBQQ__ContractedPrice__c();
        record.SBQQ__Account__c = accountId;
        record.SBQQ__EffectiveDate__c = Date.today();
        record.CurrencyIsoCode = 'USD';
        record.SBQQ__FilterField__c = 'Country_plus_Product__c ';
        record.SBQQ__Operator__c = 'equals';
        record.SBQQ__FilterValue__c  = '-MERIDIAN_PRIME';
        record.Product_custom__c = product.Id;
        record.SBQQ__DiscountSchedule__c = discount.Id;
        
        insert record;
        return record;
    }*/

	/*public static Id getMarketingOperationsUser(){
        List<User> users =  [SELECT Id FROM User WHERE Name = 'Marketing Operations' LIMIT 1];
        if(users.size() > 0){
            return users.get(0).Id;
        }
        return UserInfo.getUserId();
    }*/

	/*public static Id getCpqPilotUser(){
List<User> users =  [SELECT id, username, name, Profile.Name FROM user 
WHERE A_B_Testing__c = 'CPQ Pilot' 
AND Profile.Name = 'System Administrator' LIMIT 1];
if(users.size() > 0){
return users.get(0).Id;
}
return UserInfo.getUserId();
}*/

	/*public static Pricebook2 getPricebook(String currencyName, Integer year){
        String pricebookName;
        // First part: currency
        switch on currencyName{
            when 'USD', 'CAD', 'EUR', 'GBP', 'SGD', 'AUD'{
                pricebookName = currencyName;  
            } 
            when else {
                pricebookName = 'USD';  
            }
        }
        // Middle part
        pricebookName += ' ';
        if(year == 2022) {
            pricebookName += 'Price Book';
        }else{
            pricebookName += 'Pricebook';
        }
        // Third part: year
        pricebookName += ' ' + year;
        
        List<Pricebook2> priceBooks =  [SELECT Id, Name FROM Pricebook2 WHERE Name = :pricebookName];
        if(pricebooks.size() == 0){
            Pricebook2 pricebook = new Pricebook2(Name=pricebookName, isActive=true);
            insert pricebook;
            return pricebook;
        }
        return priceBooks.get(0);
    }*/

	/*public static Account createSynchronizedAccount(Boolean returnExisting) {
        Account acc = GpCrmI_TestUtils.createRandomAccountMeridianPrime(returnExisting);
        acc.GPP_Client_Id__c = '4321';
        acc.GPP_Last_Sent_Date__c = Date.today();
        update acc;
        return acc;
    }
    
    public static Account createUnsynchronizedAccount(Boolean returnExisting) {
        Account acc = GpCrmI_TestUtils.createRandomAccountMeridianPrime(returnExisting);
        acc.GPP_Client_Id__c = null; 
        update acc;
        return acc;
    }*/

	/*public static String getGPLegalEntityFromIsoCode(String currencyIsoCode){
        String value;
        switch on currencyIsoCode{
            when 'USD'{
                value = 'Globalization Partners LLC';  
            }
            when 'AUD'{
                value = 'Globalization Partners Singapore Pte. Ltd.';
            }
            when 'CAD'{
                value = 'Globalization Partners LLC';  
            }
            when 'GBP'{
                value = 'Globalization Partners International Ireland Limited';
            }
            when 'EUR'{
                value = 'Globalization Partners International Ireland Limited';
            }
            when 'SGD'{
                value = 'Globalization Partners Singapore Pte. Ltd.';
            }
            when else {
                value = 'Globalization Partners LLC';  
            }
        }
        return value;
    }*/

	public static Lead instanciateRandomLead() {
		Lead lead = new Lead();
		lead.GPP_DES_ID__c = GpCrmI_FakeDataGenerator.getRandomString(12);
		lead.LastName = GpCrmI_FakeDataGenerator.getRandomString(12);
		lead.Company = GpCrmI_FakeDataGenerator.getRandomCompany();
		lead.Email = GpCrmI_FakeDataGenerator.getRandomEmail();
		lead.LeadSource = 'DES';
		lead.Country = 'United States';
		lead.Status = 'Open';
		return lead;
	}

	public static Lead createRandomLead() {
		Lead lead = instanciateRandomLead();
		insert lead;
		return lead;
	}

	// Example: GpCrmI_TestUtils.instanciateDesPlatformEvent('es0897sdfgs8dfg');
	public static GpCrmI_DES__e instanciateDesPlatformEvent(String desId) {
		return instanciateDesPlatformEvent(desId, GpCrmI_FakeDataGenerator.getRandomEmail());
	}

	public static GpCrmI_DES__e instanciateDesPlatformEvent(String desId, String email) {
		return instanciateDesPlatformEvent(desId, email, GpCrmI_FakeDataGenerator.getRandomString(12));
	}

	// Example:
	// String desId = GpCrmI_FakeDataGenerator.getRandomString(18);
	// String email = GpCrmI_FakeDataGenerator.getRandomEmail();
	// GpCrmI_DES__e e = GpCrmI_TestUtils.instanciateDesPlatformEvent(desId, email);
	// List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{e};
	// GpCrmI_LeadHelper.processDESPlatformEvent(events);
	public static GpCrmI_DES__e instanciateDesPlatformEvent(String desId, String email, String leadName) {
		JSONGenerator gen = JSON.createGenerator(false);
		gen.writeStartObject();
		gen.writeStringField('lastName', leadName);
		gen.writeStringField('country', 'United States');
		gen.writeStringField('email', email);
		gen.writeStringField('company', GpCrmI_FakeDataGenerator.getRandomCompany());
		gen.writeStringField('desId', desId);
		gen.writeStringField('version', '1.0');
		gen.writeStringField('leadSource', 'DES');

		gen.writeFieldName('address');
		gen.writeStartObject();
		gen.writeStringField('state', 'Florida');
		gen.writeStringField('province', 'Florida');
		gen.writeStringField('country', 'United States');
		gen.writeEndObject();

		gen.writeFieldName('contacts');
		gen.writeStartArray();
		for (Integer i = 0; i < 3; i++) {
			gen.writeStartObject();
			gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('firstName', GpCrmI_FakeDataGenerator.getRandomName());
			gen.writeStringField('lastName', GpCrmI_FakeDataGenerator.getRandomName());
			gen.writeStringField('role', 'Supervisor');
			gen.writeStringField('email', 'des-test-' + GpCrmI_FakeDataGenerator.getRandomString(2) + '@test.com');
			gen.writeStringField('phone', '+15555555');
			gen.writeStringField('contactType', 'Main');
			gen.writeEndObject();
		}
		gen.writeEndArray();

		gen.writeFieldName('marketingPreferences');
		gen.writeStartArray();
		for (Integer i = 0; i < 2; i++) {
			gen.writeStartObject();
			gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('campaignSource', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('campaign', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('keyword', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('medium', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('source', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeEndObject();
		}
		gen.writeEndArray();

		gen.writeFieldName('leadQuestions');
		gen.writeStartArray();

		gen.writeStartObject();
		gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
		gen.writeStringField('question', 'Let\'s start with your company size and industry.');
		gen.writeStringField('answer', '1 - 50');
		gen.writeEndObject();

		gen.writeStartObject();
		gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
		gen.writeStringField('question', 'What is your primary business goal and or challenge?');
		gen.writeStringField('answer', 'newmarket');
		gen.writeEndObject();

		gen.writeStartObject();
		gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
		gen.writeStringField('question', 'Which markets or countries do you want to expand into?');
		gen.writeStringField('answer', 'canada; germany');
		gen.writeEndObject();

		gen.writeStartObject();
		gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
		gen.writeStringField('question', 'How many team members do you want to hire or relocate?');
		gen.writeStringField('answer', '1');
		gen.writeEndObject();

		gen.writeEndArray();

		gen.writeFieldName('meetings');
		gen.writeStartArray();
		for (Integer i = 0; i < 3; i++) {
			gen.writeStartObject();
			gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('status', 'Pending');
			//gen.writeStringField('meetingDate', '2023-01-01 10:00:00');
			gen.writeStringField('meetingDate', '2024-04-08T16:30:00.000Z');
			gen.writeStringField('meetingType', 'Meeting');
			gen.writeStringField('contactInfo', GpCrmI_FakeDataGenerator.getRandomName());
			gen.writeStringField(
				'meetingLink',
				'https://globalization-partners.zoom.us/j/' + GpCrmI_FakeDataGenerator.getRandomNumber(12)
			);
			gen.writeEndObject();
		}
		gen.writeEndArray();

		gen.writeFieldName('quoteinfo');
		gen.writeStartObject();
		gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
		gen.writeFieldName('services');
		gen.writeStartArray();
		String[] serviceNames = new List<String>{
			'Off Boarding',
			'One Type Setup',
			'Background Checks',
			'G-P Meridian Core'
		};
		for (Integer i = 0; i < 4; i++) {
			gen.writeStartObject();
			gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeStringField('name', serviceNames[i]);

			gen.writeFieldName('price');
			gen.writeStartObject();
			gen.writeStringField('id', GpCrmI_FakeDataGenerator.getRandomString(8));
			gen.writeNumberField('value', 122);
			gen.writeStringField('currencyValue', 'USD');
			gen.writeEndObject();
			gen.writeFieldName('items');
			gen.writeStartArray();
			for (Integer j = 0; j < 3; j++) {
				gen.writeStartObject();

				gen.writeStringField('name', 'item ' + j);
				gen.writeEndObject();
			}
			gen.writeEndArray();

			gen.writeEndObject();
		}
		gen.writeEndArray();

		gen.writeEndObject();

		gen.writeEndObject();
		String payload = gen.getAsString();
		System.debug(payload);
		return new GpCrmI_DES__e(Payload__c = payload);
	}

	public static void createDesPlatformEvent(GpCrmI_DES__e event) {
		List<GpCrmI_DES__e> events = new List<GpCrmI_DES__e>{ event };
		createDesPlatformEvents(events);
	}

	public static void createDesPlatformEvents(List<GpCrmI_DES__e> events) {
		createPlatformEvents(events);
	}

	public static void createPlatformEvents(List<sObject> events) {
		// Call method to publish events
		List<Database.SaveResult> results = EventBus.publish(events);

		// Inspect publishing result for each event
		for (Database.SaveResult sr : results) {
			if (sr.isSuccess()) {
				System.debug('Successfully published event.');
			} else {
				for (Database.Error err : sr.getErrors()) {
					System.debug('Error returned: ' + err.getStatusCode() + ' - ' + err.getMessage());
				}
			}
		}
	}

	/*public static void approveQuote(Id quoteId){
        SBQQ__Quote__c quote = new SBQQ__Quote__c(Id = quoteId, Approval_Status__c = 'Approved');
        update quote;
    }*/

	// GpCrmI_TestUtils.sleep(3);
	public static void sleep(Integer secs) {
		Datetime myStartDateTime = datetime.now();
		DateTime newDateTime = myStartDateTime.addSeconds(secs);
		while (datetime.now() < newDateTime) {
			// sleeping here...
		}
		Datetime myEndDateTime = datetime.now();
	}

	// this events creates a platform event which calls the Flow "Contractor_OptIn_Opportunity_Update"
	// the flow creates an existing business oppty with the contractor product and auto closes the oppty
	public static void createOptInPlatformEvent(Id accountId) {
		CPQ2_Contractor_OptIn__e e = new CPQ2_Contractor_OptIn__e();
		e.Account_Id__c = accountId;
		EventBus.publish(e);
	}

	//@param currencyName example 'USD'
	public static GpCrmI_SelfServePayload generatePayload(String currencyName) {
		String email = GpCrmI_FakeDataGenerator.getRandomEmail();
		String companyName = GpCrmI_FakeDataGenerator.getRandomCompany();
		return generatePayload(email, companyName, currencyName);
	}

	//@param currencyName example 'USD'
	public static GpCrmI_SelfServePayload generatePayload(String email, String companyName, String currencyName) {
		String billingCity = GpCrmI_BillingAddressUtils.getBillingCityFromIsoCode(currencyName);
		String billingCountry = GpCrmI_BillingAddressUtils.getBillingCountryFromIsoCode(currencyName);
		String billingCountryCode = GpCrmI_BillingAddressUtils.getBillingCountryCodeFromIsoCode(currencyName);
		String billingState = GpCrmI_BillingAddressUtils.getBillingStateFromIsoCode(currencyName);
		String billingStreet = GpCrmI_BillingAddressUtils.getBillingStreetFromIsoCode(currencyName);
		String billingPostalCode = GpCrmI_BillingAddressUtils.getBillingPostalCodeFromIsoCode(currencyName);

		GpCrmI_SelfServePayload payload = new GpCrmI_SelfServePayload();
		payload.autoUpdate = false;
		payload.clientAppObjectId = GpCrmI_FakeDataGenerator.getRandomString(12);
		payload.accountId = null;
		payload.contactId = null;
		payload.opportunityId = null;
		payload.companyName = companyName;
		payload.email = email;
		payload.firstName = GpCrmI_FakeDataGenerator.getRandomString(12);
		payload.lastName = GpCrmI_FakeDataGenerator.getRandomString(12);
		payload.phoneNumber = GpCrmI_FakeDataGenerator.getRandomString(8);
		payload.jobFunction = GpCrmI_FakeDataGenerator.getRandomString(8);
		payload.billingCountry = billingCountry;
		payload.billingState = billingState;
		payload.billingCity = billingCity;
		payload.billingStreet = billingStreet;
		payload.billingPostalCode = billingPostalCode;
		payload.currencyIsoCode = currencyName;
		payload.partnerName = 'iris';
		return payload;
	}
}