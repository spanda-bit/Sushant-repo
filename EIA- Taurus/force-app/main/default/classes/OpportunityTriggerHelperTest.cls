@isTest(IsParallel=false)
public with sharing class OpportunityTriggerHelperTest {
    
    @isTest 
    public static void testcreateMissingContractedPrices (){
        TestDataFactory.createCountryByCurrencyIsoCode('United States','USD');
        Id standardPricebookId = Test.getStandardPricebookId();
        
        Product2 testProduct = TestDataFactory.createProduct('Test Product','SERVICE_FEE_BASE','USD',true);
        Product2 testProduct2 = TestDataFactory.createProduct('Test Product','TO001','USD',true);
        Product2 testProduct3 = TestDataFactory.createProduct('Test Product','TO002','USD',true);
        
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testProduct.Id,true);
        PricebookEntry standardPricebookEntry2 = TestDataFactory.createPricebookEntryStandard(testProduct2.Id,true);
        PricebookEntry standardPricebookEntry3 = TestDataFactory.createPricebookEntryStandard(testProduct3.Id,true);
        
        Pricebook2 testPricebook = TestDataFactory.createPriceBook('Universal Price Book',true);
        
        PricebookEntry testPricebookEntry =TestDataFactory.createPricebookEntry(testPricebook.Id,testProduct.Id,true);
        PricebookEntry testPricebookEntry2 =TestDataFactory.createPricebookEntry(testPricebook.Id,testProduct2.Id,true);
        PricebookEntry testPricebookEntry3 =TestDataFactory.createPricebookEntry(testPricebook.Id,testProduct3.Id,true);
        
        SBQQ__DiscountSchedule__c testDiscountSchedule = TestDataFactory.createDiscountSchedule('Test Discount Schedule',true);
        
        /*Account acc1 = new Account(Name = 'Acc1', BillingCountry = 'United States', BillingStreet = '44st', BillingCity = 'New York', BillingState = 'New York',
Top_Level_Industry__c = 'Consumer Products', 
Industry = 'Administration of Human Resource Programs');
Account acc2 = new Account(Name = 'Acc2', BillingCountry = 'United States', BillingStreet = '44st', BillingCity = 'New York', BillingState = 'New York',
Top_Level_Industry__c = 'Consumer Products', 
Industry = 'Administration of Human Resource Programs');
insert new List<Account>{acc1, acc2};
*/
        String pricingModel = 'Meridian Prime';
        Account acc1 = TestDataFactory.createAccount('Acc1'+GpCrmI_FakeDataGenerator.getRandomString(8), 'USD', pricingModel,True);
        Account acc2 = TestDataFactory.createAccount('Acc2'+GpCrmI_FakeDataGenerator.getRandomString(8), 'USD', pricingModel,True);
        
        Contact cont1 = TestDataFactory.createContact(acc1.Id,true); 
        Contact cont2 = TestDataFactory.createContact(acc2.Id,true);
        
        String mainRecordTypeId = ''+Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
        
        Opportunity opp1 = TestDataFactory.createOpportunity('Opp1'+GpCrmI_FakeDataGenerator.getRandomString(8),mainRecordTypeId,acc1.Id,testPricebook.Id,cont1,True);
        Opportunity opp2 = TestDataFactory.createOpportunity('Opp2'+GpCrmI_FakeDataGenerator.getRandomString(8),mainRecordTypeId,acc2.Id,testPricebook.Id,cont2,True);
        
        /* Opportunity opp2 = new Opportunity(Name = 'Opp1', AccountId = acc2.Id, Type = 'New Business',
Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
CloseDate = Date.today(), StageName = 'Negotiations L1', 
Immediate_Headcount__c = '1', Headcount__c = '4 - 9 Professionals',
M_A__c = 'Yes',Provide_Supplemental_benefits__c = 'No', 
NCA_Has_new_hire_candidate_been_selected__c = 'No',                                
NCANeed_to_onboard_for_less_than_10_day__c = 'No',
NCA_Strategic_account__c = 'No',Any_specific_discounts__c = 'No', 
NCA_Notes__c = 'test', Competitors_Involved__c = 'No',
Any_specific_terms__c = 'No',Are_we_recognizing_seniority__c = 'No',
Are_visas_sponsorship_required__c = 'No', 
NCA_Is_customer_ready_to_send_an_offer__c = 'No', 
NCA_Is_new_hire_a_current_contractor__c = 'No',
NCA_Is_new_hire_working_with_customer__c = 'No',
Location_Customer_Company_Admin__c = 'Albania');
insert new List<Opportunity>{opp2};*/
        
        /*
SBQQ__Quote__c qt1 = new SBQQ__Quote__c(SBQQ__Account__c = acc1.Id, SBQQ__Opportunity2__c = opp1.Id,
SBQQ__Primary__c = true, Pricing_Model__c = 'Meridian Prime', 
SBQQ__PriceBook__c = testPricebook.Id, Sub_Type__c = 'Meridian Quote', 
MA_Effective_Date__c = Date.today().addDays(-30),SBQQ__StartDate__c = Date.today().addDays(30), 
SBQQ__SubscriptionTerm__c = 12, Client_Legal_Entity__c = 'Acc1', 
Docu_Envelope_ID__c = 'jkwfh7yihk', Contracting_Country__c = 'United States',
Contracting_Currency__c = 'USD');
SBQQ__Quote__c qt2 = new SBQQ__Quote__c(SBQQ__Account__c = acc2.Id, SBQQ__Opportunity2__c = opp2.Id,
SBQQ__Primary__c = true, Pricing_Model__c = 'Meridian Prime', 
SBQQ__PriceBook__c = testPricebook.Id, Sub_Type__c = 'Meridian Quote', 
MA_Effective_Date__c = Date.today().addDays(-30),SBQQ__StartDate__c =  Date.today().addDays(30), 
SBQQ__SubscriptionTerm__c = 12, Client_Legal_Entity__c = 'Acc2', 
Docu_Envelope_ID__c = 'jkwfh7yihk', Contracting_Country__c = 'United States',
Contracting_Currency__c = 'USD');
insert  new List<SBQQ__Quote__c>{qt1, qt2};
*/
        
        SBQQ__Quote__c qt1 = TestDataFactory.createRandomQuote(opp1.Id,  'USD',  'Wire', pricingModel, True);
        SBQQ__Quote__c qt2 = TestDataFactory.createRandomQuote(opp2.Id,  'USD',  'Wire', pricingModel, True);
        
        
        SBQQ__ContractedPrice__c testContractedPrice = TestDataFactory.createRandomContractedPrice(acc1.Id,Date.today(),True);
        
        SBQQ__QuoteLine__c ql1 = TestDataFactory.createRandomQuoteLine(opp1.Id,testPricebookEntry.Id,False,True);
        SBQQ__QuoteLine__c ql3 = TestDataFactory.createRandomQuoteLine(opp1.Id,testPricebookEntry.Id,False,True);
        SBQQ__QuoteLine__c ql2 = TestDataFactory.createRandomQuoteLine(opp2.Id,testPricebookEntry.Id,False,True);
        SBQQ__QuoteLine__c ql5 = TestDataFactory.createRandomQuoteLine(opp2.Id,testPricebookEntry.Id,False,True);
        SBQQ__QuoteLine__c ql4 = TestDataFactory.createRandomQuoteLine(opp2.Id,testPricebookEntry.Id,False,True);
        
        /*SBQQ__ContractedPrice__c testContractedPrice = new SBQQ__ContractedPrice__c(
SBQQ__Account__c = acc1.Id,
SBQQ__FilterField__c = 'Country_plus_Product__c',
SBQQ__Operator__c = 'equals',
SBQQ__FilterValue__c = '-SERVICE_FEE_BASE',
SBQQ__EffectiveDate__c = Date.today(),
SBQQ__OriginalQuoteLine__c = ql1.Id,
SBQQ__Price__c = 120.00,
CurrencyIsoCode = 'USD'
);
insert testContractedPrice;*/
        
        List<String> accIds = new List<String>{acc1.Id, acc2.Id};
        List<String> quoteIds = new List<String>{qt1.Id, qt2.Id};
        test.startTest();
        
        OpportunityTriggerHelper.createMissingContractedPrices(accIds,quoteIds,'new');
        SBQQ__ContractedPrice__c contractedPrice = OpportunityTriggerHelper.getContractedPrice(ql1,'Percentage Price');
        SBQQ__ContractedPrice__c contractedPrice2 = OpportunityTriggerHelper.getContractedPrice(ql1,'Discount Schedule');
        OpportunityTriggerHelper.sendErrroMail('Error Occured');
        
        test.stopTest(); 
    }
}