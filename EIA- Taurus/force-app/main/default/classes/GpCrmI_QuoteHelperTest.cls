@isTest(IsParallel=false)
public class GpCrmI_QuoteHelperTest {

    @TestSetup
    static void setUp() {

    }

    @isTest 
    static void shouldGetNullQuote() {
        // given
        String opptyId = '006Dy00000BeTUtIBN';
        //when
        SBQQ__Quote__c quote = GpCrmI_QuoteHelper.getPrimaryQuote(opptyId);
        // then
        System.assert(quote == null);
    }
    
    
    @isTest 
    static void shouldAppendFullJsonForMeridianCore() {
        // given
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Core',True);
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuoteMeridianCore(opp.Id, true);
        JSONGenerator gen = JSON.createGenerator(false);
        
        //when
        gen.writeStartObject();
        GpCrmI_QuoteHelper.appendJson(gen, opp.Id, 'Meridian Core');
        gen.writeEndObject();
        
        // then
        System.assert(gen.getAsString() != null);
    }
    
    @isTest 
    static void shouldAppendFullJsonForContractorOnly() {
        // given
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Core',True);
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuoteMeridianCore(opp.Id, true);
        JSONGenerator gen = JSON.createGenerator(false);
        
        //when
        gen.writeStartObject();
        GpCrmI_QuoteHelper.appendJson(gen, opp.Id, 'Contractor only');
        gen.writeEndObject();
        
        // then
        System.assert(gen.getAsString() != null);
    }
    
    @isTest 
    static void shouldThrowErrorOnEmptyMAEffectiveDateForNewBusiness() {
        // given
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.MA_Effective_Date__c = null;
        JSONGenerator gen = JSON.createGenerator(false);
        Boolean isNewBusiness = true;
        
        try{
            //when
            GpCrmI_QuoteHelper.appendEffectiveDate(gen, quote, 'Contractor only', true, true);
            System.assert(false, 'no error thrown');
        }catch(Exception e){			
            // then          
            System.assertEquals('MA Effective Date in the Primary Quote cannot be empty for New Business Opportunity', 
                                e.getMessage());
        }
    }
    
    @isTest 
    static void shouldNotThrowErrorOnEmptyMAEffectiveDateForExistingBusiness() {
        // given
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.MA_Effective_Date__c = null;
        JSONGenerator gen = JSON.createGenerator(false);
        Boolean isNewBusiness = false;
        
        //when
        GpCrmI_QuoteHelper.appendEffectiveDate(gen, quote, 'Contractor only', isNewBusiness, true);
        
        // then
        System.assert(gen.getAsString() != null);
    }
    
    @isTest 
    static void shouldSetMAEffectiveDate() {
        // given
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.MA_Effective_Date__c = Date.today();
        JSONGenerator gen = JSON.createGenerator(false);
        Boolean isNewBusiness = true;
        
        //when
        gen.writeStartObject();
        GpCrmI_QuoteHelper.appendEffectiveDate(gen, quote, 'Contractor only', isNewBusiness, true);
        gen.writeEndObject();
        
        // then
        System.assert(gen.getAsString() != null);
    }
    
    @isTest static void testGetCampaignCode() {
        // nulls
        System.assertEquals(null, GpCrmI_QuoteHelper.getCampaignCode(null, null));
        System.assertEquals(null, GpCrmI_QuoteHelper.getCampaignCode('Enterprise', null));
        System.assertEquals(null, GpCrmI_QuoteHelper.getCampaignCode(null, 'Group A'));
        
        // the expected values
        System.assertEquals('2022Q4PriceTest-GroupA-%Enterprise', GpCrmI_QuoteHelper.getCampaignCode('Enterprise', 'Group A'));
        System.assertEquals('2022Q4PriceTest-GroupB-FixedEnterprise', GpCrmI_QuoteHelper.getCampaignCode('Enterprise', 'Group B'));
        System.assertEquals('2022Q4PriceTest-GroupA-Standard', GpCrmI_QuoteHelper.getCampaignCode('Standard', 'Group A'));
        System.assertEquals('2022Q4PriceTest-GroupB-Standard', GpCrmI_QuoteHelper.getCampaignCode('Standard', 'Group B'));
        System.assertEquals('DEC2023-Prime599', GpCrmI_QuoteHelper.getCampaignCode('Meridian Prime', 'Group A'));
        
        // unexpected values
        System.assertEquals(null, GpCrmI_QuoteHelper.getCampaignCode('Any', 'Group A'));
        System.assertEquals(null, GpCrmI_QuoteHelper.getCampaignCode('Enterprise', 'any'));
        System.assertEquals(null, GpCrmI_QuoteHelper.getCampaignCode('any', 'any'));
        
        // case insensitve / spaces
        System.assertEquals('2022Q4PriceTest-GroupA-%Enterprise', GpCrmI_QuoteHelper.getCampaignCode('enterprise', ' group a '));
        System.assertEquals('2022Q4PriceTest-GroupB-Standard', GpCrmI_QuoteHelper.getCampaignCode(' standard ', 'group b'));
    }
    
    @isTest 
    static void shouldNotAppendLegacyContractorPayloadForMeridianQuote() {
        // given
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Core',True);
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuoteMeridianCore(opp.Id, true);

        
        JSONGenerator gen = JSON.createGenerator(false);
        
        //when
        gen.writeStartObject();
        GpCrmI_QuoteHelper.appendJson(gen, opp.Id, 'Meridian Core');
        gen.writeEndObject();
        
        // then
        System.assert(!gen.getAsString().contains('contractor'));
    }
    
    @isTest 
    static void shouldAppendContractorPayloadForContractorOnlyQuote() {
        // given
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Core',True);
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuoteMeridianCore(opp.Id, true);
        TestDataFactory.createRandomQuoteLineContractor(opp.id);
       
        JSONGenerator gen = JSON.createGenerator(false);
        
        //when
        gen.writeStartObject();
        GpCrmI_QuoteHelper.appendJson(gen, opp.Id, 'Contractor only');
        gen.writeEndObject();
        
        // then
        System.assert(gen.getAsString().contains('contractor'));
    }
    
    @IsTest
    static void shouldAppendContractorPayloadForEnterpriseQuote() {
        // given
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Core',True);
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, true);
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuoteMeridianCore(opp.Id, true);
        TestDataFactory.createRandomQuoteLineContractor(opp.id);
       
        JSONGenerator gen = JSON.createGenerator(false);
        
        //when
        gen.writeStartObject();
        GpCrmI_QuoteHelper.appendJson(gen, opp.Id, 'Enterprise');
        gen.writeEndObject();
        
        // then
        System.assert(gen.getAsString().contains('contractor'));
    }
     
}