@IsTest(IsParallel=false)
private class ApprovalRequestForCPQQuoteControllerTest {
    
    @testSetup
    public static void setupMethod(){
        
        Account acc = TestDataFactory.createAccount('USD', 'Meridian Prime', true);
        
        Contact con = TestDataFactory.createContact(acc.Id, true);
        
        Product2 testMeridianCoreProduct = TestDataFactory.createProduct('Meridian Core G-P Management Fee','MERIDIAN_PRIME',acc.CurrencyIsoCode,true);
        
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testMeridianCoreProduct.Id,true);
        
        Pricebook2 testPricebook = TestDataFactory.createPriceBook('Universal Price Book',true);
        
        PricebookEntry testMeridianCorePricebookEntry = TestDataFactory.createPricebookEntry(testPricebook.id, testMeridianCoreProduct.Id, false);
        testMeridianCorePricebookEntry.UnitPrice = 100.00;
        insert testMeridianCorePricebookEntry;
        
        PricebookEntry testProfessionalPricebookEntry = createPricebookEntryForProfessional(testPricebook.Id);
        PricebookEntry testGlobalPricebookEntry = createPricebookEntryForGlobal(testPricebook.Id);
        PricebookEntry testProfessionalCostPricebookEntry = createPricebookEntryForProfessionalCosts(testPricebook.Id);
        PricebookEntry testContractorTransactionFeePricebookEntry = createPricebookEntryForContractorTransactionFee(testPricebook.Id);
        PricebookEntry testContractorFeePricebookEntry = createPricebookEntryForContractorFee(testPricebook.Id);
        
        Id mainRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Main Record Type').getRecordTypeId();
        Opportunity oppCreated = TestDataFactory.createOpportunity('Test Opportunity', mainRecordTypeId, acc.Id, testPricebook.Id, con, true);
        
        SBQQ__Quote__c quote = TestDataFactory.createRandomQuote(oppCreated.Id, acc.CurrencyIsoCode, acc.Payment_Method__c, acc.Pricing_Model__c, true);
        
        quote.Is_GP_Contractor_Customer__c = true;
        update quote;
        
        Test.startTest();
        PricebookEntry recruitingEntry = createPricebookEntry(oppCreated.Pricebook2Id);
        List<SBQQ__QuoteLine__c> quoteLineList = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c eorQL = createQuoteLine();
        eorQL.SBQQ__ListPrice__c = recruitingEntry.Setup_Fee_per_Additional_Professional__c;        
        eorQL.SBQQ__Quote__c = quote.Id;
        eorQL.SBQQ__Product__c = recruitingEntry.product2Id;
        quoteLineList.add(eorQL);
        SBQQ__QuoteLine__c professionalQL = createQuoteLine();
        professionalQL.SBQQ__ListPrice__c = testProfessionalPricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        professionalQL.SBQQ__Quote__c = quote.Id;
        professionalQL.SBQQ__Product__c = testProfessionalPricebookEntry.product2Id;
        quoteLineList.add(professionalQL);
        SBQQ__QuoteLine__c globalQL = createQuoteLine();
        globalQL.SBQQ__ListPrice__c = testGlobalPricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        globalQL.SBQQ__Quote__c = quote.Id;
        globalQL.SBQQ__Product__c = testGlobalPricebookEntry.product2Id;
        quoteLineList.add(globalQL);
        SBQQ__QuoteLine__c professionalCostsQL = createQuoteLine();
        professionalCostsQL.SBQQ__ListPrice__c = testProfessionalCostPricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        professionalCostsQL.SBQQ__Quote__c = quote.Id;
        professionalCostsQL.SBQQ__Product__c = testProfessionalCostPricebookEntry.product2Id;
        quoteLineList.add(professionalCostsQL);
        SBQQ__QuoteLine__c professionalCostsQL1 = createQuoteLine();
        professionalCostsQL1.SBQQ__ListPrice__c = testProfessionalCostPricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        professionalCostsQL1.SBQQ__Quote__c = quote.Id;
        professionalCostsQL1.SBQQ__Product__c = testProfessionalCostPricebookEntry.product2Id;
        quoteLineList.add(professionalCostsQL1);
        SBQQ__QuoteLine__c contractorTransactionFeeQL = createQuoteLine();
        contractorTransactionFeeQL.SBQQ__ListPrice__c = testContractorTransactionFeePricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        contractorTransactionFeeQL.SBQQ__Quote__c = quote.Id;
        contractorTransactionFeeQL.SBQQ__Product__c = testContractorTransactionFeePricebookEntry.product2Id;
        quoteLineList.add(contractorTransactionFeeQL);
        SBQQ__QuoteLine__c contractorFeeQL = createQuoteLine();
        contractorFeeQL.SBQQ__ListPrice__c = testContractorFeePricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        contractorFeeQL.SBQQ__Quote__c = quote.Id;
        contractorFeeQL.SBQQ__Product__c = testContractorFeePricebookEntry.product2Id;
        quoteLineList.add(contractorFeeQL);
        SBQQ__QuoteLine__c meridianCoreFeeQL = createQuoteLine();
        meridianCoreFeeQL.SBQQ__ListPrice__c = testMeridianCorePricebookEntry.Setup_Fee_per_Additional_Professional__c;        
        meridianCoreFeeQL.SBQQ__Quote__c = quote.Id;
        meridianCoreFeeQL.SBQQ__Product__c = testMeridianCorePricebookEntry.product2Id;
        quoteLineList.add(meridianCoreFeeQL);
        INSERT quoteLineList;
        SBQQ__ProductOption__c globalProductPOption = createProductOption(testGlobalPricebookEntry.product2Id,testProfessionalCostPricebookEntry.product2Id,10);
        INSERT globalProductPOption;
    }
    private static String getDefaultParams(String opptyName){
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeStringField('opptyName', opptyName);
        gen.writeStringField('pricingModel', 'STANDARD');
        gen.writeBooleanField('withQuote', true);
        gen.writeBooleanField('withMsa', true);
        gen.writeStringField('currencyName', 'USD');
        gen.writeStringField('paymentMethod', 'Wire');
        gen.writeStringField('msaType', 'MSA');
        gen.writeStringField('acountId', 'fgh123');
        gen.writeEndObject();
        return gen.getAsString();
    }
    
    public static PricebookEntry createPricebookEntry(Id pricebookId) {
        
        Product2 testEORProduct = TestDataFactory.createProduct('EOR Services', 'EOR_SERVICES', 'USD', true);
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testEORProduct.Id,true);
        
        PricebookEntry testEORPricebookEntry = TestDataFactory.createPricebookEntry(pricebookId, testEORProduct.Id, true);
        
        return testEORPricebookEntry; 
    }
    
    public static PricebookEntry createPricebookEntryForContractorFee(Id pricebookId) {
        
        Product2 testContractorFeeProduct = TestDataFactory.createProduct('Contractor Fee', 'CONTRACTOR_FEE', 'USD', true);
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testContractorFeeProduct.Id,true);
        
        PricebookEntry testContractorFeePricebookEntry = TestDataFactory.createPricebookEntry(pricebookId, testContractorFeeProduct.Id, true);
        
        return testContractorFeePricebookEntry;
    }
    
    public static PricebookEntry createPricebookEntryForContractorTransactionFee(Id pricebookId) {
        
        Product2 testCTFProduct = TestDataFactory.createProduct('Contractor Transaction Fee', 'CONTRACTOR_TRANSACTION', 'USD', true);
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testCTFProduct.Id,true);
        
        PricebookEntry testCTFPricebookEntry = TestDataFactory.createPricebookEntry(pricebookId, testCTFProduct.Id, true);
        
        return testCTFPricebookEntry;  
    }
    
    public static PricebookEntry createPricebookEntryForProfessionalCosts(Id pricebookId) {
        
        Product2 testPCProduct = TestDataFactory.createProduct('Professional Costs', 'PROFESSIONAL COSTS', 'USD', true);
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testPCProduct.Id,true);
        
        PricebookEntry testPCPricebookEntry = TestDataFactory.createPricebookEntry(pricebookId, testPCProduct.Id, true);
        
        return testPCPricebookEntry; 
    }
    
    public static PricebookEntry createPricebookEntryForProfessional(Id pricebookId) {
        
        Product2 testProfessionalProduct = TestDataFactory.createProduct('Professional', 'PROFESSIONAL', 'USD', true);
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testProfessionalProduct.Id,true);
        
        PricebookEntry testProfessionalPricebookEntry = TestDataFactory.createPricebookEntry(pricebookId, testProfessionalProduct.Id, true);
        
        return testProfessionalPricebookEntry; 
    }
    public static PricebookEntry createPricebookEntryForGlobal(Id pricebookId) {
        
        Product2 testGlobalProduct = TestDataFactory.createProduct('Global', 'GLOBAL', 'USD', true);
        
        // it is required to add the products also to the standard pricebook
        PricebookEntry standardPricebookEntry = TestDataFactory.createPricebookEntryStandard(testGlobalProduct.Id,true);
        
        PricebookEntry testGlobalPricebookEntry = TestDataFactory.createPricebookEntry(pricebookId, testGlobalProduct.Id, true);
        
        return testGlobalPricebookEntry;  
    }
    public static SBQQ__ProductOption__c createProductOption(String configuredSKUId,String optionalSKUId,Integer optionOrder){
        SBQQ__ProductOption__c productOption = new SBQQ__ProductOption__c(
            SBQQ__ConfiguredSKU__c = configuredSKUId,
            SBQQ__OptionalSKU__c = optionalSKUId,
            SBQQ__Number__c = optionOrder
        );        
        return productOption;
    }
    public static SBQQ__QuoteLine__c createQuoteLine(){
        
        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
        line.Country_Product__c = false;
        line.Monthly_Currency_Fee__c = 4;
        line.SBQQ__Quantity__c = 3;
        line.Monthly_Fee_Total__c = 27;
        line.Accruing_statutory_severance__c = 6;
        line.VAT_GST__c = 3;
        line.Setup_Fee_Professional__c = 4320;
        line.SBQQ__NetPrice__c  = 9370;
        line.SBQQ__Number__c = 2;
        line.SBQQ__CustomerPrice__c = 7770;
        line.SBQQ__ComponentListTotal__c = 1730;
        line.SBQQ__ProratedListPrice__c  = 4780;
        line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        line.GP_Professional_Total_Revenue__c = 2929;
        line.GP_Contribution_to_Revenue__c = 2929;
        line.LSP_Cost__c = 10;
        line.Cost_to_Serve__c = 20;
        return line;
        
    }
    public static SBQQ__QuoteLine__c createQuoteLines(String opptyName){
        Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE name = :opptyName];
        
        List<PricebookEntry> recruitingEntry = [SELECT id, product2.Name , product2Id, Setup_Fee_per_Additional_Professional__c
                                                FROM PricebookEntry 
                                                WHERE Pricebook2Id = :opp.Pricebook2Id
                                                AND product2.Name = 'EOR Services'];
        
        if(recruitingEntry.size() >0){
            PricebookEntry entry = recruitingEntry.get(0);
            
            SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
            line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
            line.SBQQ__Product__c = entry.product2Id;
            line.Country_Product__c = false;
            line.Monthly_Currency_Fee__c = 4;
            line.SBQQ__Quantity__c = 3;
            line.Monthly_Fee_Total__c = 27;
            line.Accruing_statutory_severance__c = 6;
            line.VAT_GST__c = 3;
            line.Setup_Fee_Professional__c = 4320;
            line.SBQQ__ListPrice__c = entry.Setup_Fee_per_Additional_Professional__c;
            line.SBQQ__NetPrice__c  = 9370;
            line.SBQQ__Number__c = 2;
            line.SBQQ__CustomerPrice__c = 7770;
            line.SBQQ__ComponentListTotal__c = 1730;
            line.SBQQ__ProratedListPrice__c  = 4780;
            line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
            insert line;  
            return line;
        }
        return null;
    }
    
    /**
* Creates quote lines for professional costs based on the given opportunity name.
* @param opptyName The name of the opportunity.
* @return The created SBQQ__QuoteLine__c object if successful, null otherwise.
*/
    public static SBQQ__QuoteLine__c createQuoteLinesForProfessionalCosts(String opptyName){
        try{
            Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE name = :opptyName];
            
            List<PricebookEntry> recruitingEntry = [SELECT id, product2.Name , product2Id, Setup_Fee_per_Additional_Professional__c
                                                    FROM PricebookEntry 
                                                    WHERE Pricebook2Id = :opp.Pricebook2Id
                                                    AND product2.Name = 'Professional Costs'];
            
            if(recruitingEntry.size() >0){
                PricebookEntry entry = recruitingEntry.get(0);
                
                SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
                line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
                line.SBQQ__Product__c = entry.product2Id;
                line.Country_Product__c = false;
                line.Monthly_Currency_Fee__c = 4;
                line.SBQQ__Quantity__c = 3;
                line.Monthly_Fee_Total__c = 27;
                line.Accruing_statutory_severance__c = 6;
                line.VAT_GST__c = 3;
                line.Setup_Fee_Professional__c = 4320;
                line.SBQQ__ListPrice__c = entry.Setup_Fee_per_Additional_Professional__c;
                line.SBQQ__NetPrice__c  = 9370;
                line.SBQQ__Number__c = 2;
                line.SBQQ__CustomerPrice__c = 7770;
                line.SBQQ__ComponentListTotal__c = 1730;
                line.SBQQ__ProratedListPrice__c  = 4780;
                line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
                insert line;  
                return line;
            }
            return null;
            
        }catch(Exception e){
            throw new AuraException('error creating the recruiting '+e.getMessage());
        }
    }
    
    /**
* Creates quote lines for professional based on the given opportunity name.
* @param opptyName The name of the opportunity.
* @return The created SBQQ__QuoteLine__c object if successful, null otherwise.
*/
    public static SBQQ__QuoteLine__c createQuoteLinesForProfessional(String opptyName){
        try{
            Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE name = :opptyName];
            
            List<PricebookEntry> recruitingEntry = [SELECT id, product2.Name , product2Id, Setup_Fee_per_Additional_Professional__c
                                                    FROM PricebookEntry 
                                                    WHERE Pricebook2Id = :opp.Pricebook2Id
                                                    AND product2.Name = 'Professional'];
            
            if(recruitingEntry.size() >0){
                PricebookEntry entry = recruitingEntry.get(0);
                
                SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
                line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
                line.SBQQ__Product__c = entry.product2Id;
                line.Country_Product__c = false;
                line.Monthly_Currency_Fee__c = 4;
                line.SBQQ__Quantity__c = 3;
                line.Monthly_Fee_Total__c = 27;
                line.Accruing_statutory_severance__c = 6;
                line.VAT_GST__c = 3;
                line.Setup_Fee_Professional__c = 4320;
                line.SBQQ__ListPrice__c = entry.Setup_Fee_per_Additional_Professional__c;
                line.SBQQ__NetPrice__c  = 9370;
                line.SBQQ__Number__c = 2;
                line.SBQQ__CustomerPrice__c = 7770;
                line.SBQQ__ComponentListTotal__c = 1730;
                line.SBQQ__ProratedListPrice__c  = 4780;
                line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
                insert line;  
                return line;
            }
            return null;
            
        }catch(Exception e){
            throw new AuraException('error creating the recruiting '+e.getMessage());
        }
    }
    
    /*Global line item*/
    public static SBQQ__QuoteLine__c createQuoteLinesForGlobal(String opptyName){
        try{
            Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE name = :opptyName];
            
            List<PricebookEntry> recruitingEntry = [SELECT id, product2.Name , product2Id, Setup_Fee_per_Additional_Professional__c
                                                    FROM PricebookEntry 
                                                    WHERE Pricebook2Id = :opp.Pricebook2Id
                                                    AND product2.Name = 'Global'];
            
            if(recruitingEntry.size() >0){
                PricebookEntry entry = recruitingEntry.get(0);
                
                SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
                line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
                line.SBQQ__Product__c = entry.product2Id;
                line.Country_Product__c = false;
                line.Monthly_Currency_Fee__c = 4;
                line.SBQQ__Quantity__c = 3;
                line.Monthly_Fee_Total__c = 27;
                line.Accruing_statutory_severance__c = 6;
                line.VAT_GST__c = 3;
                line.Setup_Fee_Professional__c = 4320;
                line.SBQQ__ListPrice__c = entry.Setup_Fee_per_Additional_Professional__c;
                line.SBQQ__NetPrice__c  = 9370;
                line.SBQQ__Number__c = 2;
                line.SBQQ__CustomerPrice__c = 7770;
                line.SBQQ__ComponentListTotal__c = 1730;
                line.SBQQ__ProratedListPrice__c  = 4780;
                line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
                insert line;  
                return line;
            }
            return null;
            
        }catch(Exception e){
            throw new AuraException('error creating the recruiting '+e.getMessage());
        }
    }
    
    /**
* Creates quote lines for professional contractor fees based on the given opportunity name.
* @param opptyName The name of the opportunity.
* @return The created SBQQ__QuoteLine__c object if successful, null otherwise.
*/
    public static SBQQ__QuoteLine__c createQuoteLinesForProfessionalForContractorFee(String opptyName){
        try{
            Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE name = :opptyName];
            
            List<PricebookEntry> recruitingEntry = [SELECT id, product2.Name , product2Id, Setup_Fee_per_Additional_Professional__c
                                                    FROM PricebookEntry 
                                                    WHERE Pricebook2Id = :opp.Pricebook2Id
                                                    AND product2.Name = 'Contractor Fee'];
            
            if(recruitingEntry.size() >0){
                PricebookEntry entry = recruitingEntry.get(0);
                
                SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
                line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
                line.SBQQ__Product__c = entry.product2Id;
                line.Country_Product__c = false;
                line.Monthly_Currency_Fee__c = 4;
                line.SBQQ__Quantity__c = 3;
                line.Monthly_Fee_Total__c = 27;
                line.Accruing_statutory_severance__c = 6;
                line.VAT_GST__c = 3;
                line.Setup_Fee_Professional__c = 4320;
                line.SBQQ__ListPrice__c = entry.Setup_Fee_per_Additional_Professional__c;
                line.SBQQ__NetPrice__c  = 9370;
                line.SBQQ__Number__c = 2;
                line.SBQQ__CustomerPrice__c = 7770;
                line.SBQQ__ComponentListTotal__c = 1730;
                line.SBQQ__ProratedListPrice__c  = 4780;
                line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
                insert line;  
                return line;
            }
            return null;
            
        }catch(Exception e){
            throw new AuraException('error creating the recruiting '+e.getMessage());
        }
    }
    
    public static SBQQ__QuoteLine__c createQuoteLinesForProfessionalForContractorTransactionFee(String opptyName){
        try{
            Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c, Pricebook2Id FROM Opportunity WHERE name = :opptyName];
            
            List<PricebookEntry> recruitingEntry = [SELECT id, product2.Name , product2Id, Setup_Fee_per_Additional_Professional__c
                                                    FROM PricebookEntry 
                                                    WHERE Pricebook2Id = :opp.Pricebook2Id
                                                    AND product2.Name = 'Contractor Transaction Fee'];
            
            if(recruitingEntry.size() >0){
                PricebookEntry entry = recruitingEntry.get(0);
                
                SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c();
                line.SBQQ__Quote__c = opp.SBQQ__PrimaryQuote__c;
                line.SBQQ__Product__c = entry.product2Id;
                line.Country_Product__c = false;
                line.Monthly_Currency_Fee__c = 4;
                line.SBQQ__Quantity__c = 3;
                line.Monthly_Fee_Total__c = 27;
                line.Accruing_statutory_severance__c = 6;
                line.VAT_GST__c = 3;
                line.Setup_Fee_Professional__c = 4320;
                line.SBQQ__ListPrice__c = entry.Setup_Fee_per_Additional_Professional__c;
                line.SBQQ__NetPrice__c  = 9370;
                line.SBQQ__Number__c = 2;
                line.SBQQ__CustomerPrice__c = 7770;
                line.SBQQ__ComponentListTotal__c = 1730;
                line.SBQQ__ProratedListPrice__c  = 4780;
                line.SBQQ__SubscriptionPricing__c = 'Fixed Price';
                insert line;  
                return line;
            }
            return null;
            
        }catch(Exception e){
            throw new AuraException('error creating the recruiting '+e.getMessage());
        }
    }
    
    
    /**
* Tests the 'getQuoteLineItems' method in the ApprovalRequestForCPQQuoteController class.
* Verifies the retrieval of quote line items.
*/
    @IsTest
    static void testGetQuoteLineItems(){
        Test.startTest();
        SBQQ__Quote__c quote = [Select Id, Name,Is_GP_Contractor_Customer__c,Discount_Justification__c,Pricing_Model__c,RSM_Approver__c,Manager_Approver__c,VP_Approver__c,CurrencyIsoCode,SBQQ__Opportunity2__r.Name,Opportunity_Type__c, SBQQ__Account__r.Name,Master_Aproval_Level_Required__c from SBQQ__Quote__c limit 1];
        List<SBQQ__QuoteLine__c> quoteLine = [SELECT GP_Contribution_to_Revenue__c,SBQQ__ProductCode__c, GP_Percentage_Price__c, SBQQ__NetPrice__c,  GP_Professional_Total_Revenue__c,SBQQ__ProductName__c,GP_Country__r.Name,GP_Expiry_Date__c,GP_Price_after_Expiry_Date__c,SBQQ__Quantity__c,Base__c,Variable__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quote.id ];
        ApprovalRequestForCPQQuoteController apx = new ApprovalRequestForCPQQuoteController();
        apx.recId = quote.Id;
        apx.haveGlobalQuoteLineRecord = true;
        apx.numberOfProfessioals = 1;
        apx.getQuoteLineItems();
        ApprovalRequestForCPQQuoteController.EORRecurringRevenueWrapper EORRecurringRevenueWrap = new ApprovalRequestForCPQQuoteController.EORRecurringRevenueWrapper();
        EORRecurringRevenueWrap.productName = 'Test';
        EORRecurringRevenueWrap.totalEORRecurringRevenue = 10;
        EORRecurringRevenueWrap.totalEORRecurringRevenuePerProfessional = 10;
        Test.stopTest();
    }
    /**
* Tests the 'getQuoteLineItems' method in the ApprovalRequestForCPQQuoteController class for professional costs.
* Verifies the retrieval of quote line items and the number of countries.
*/
    @IsTest
    static void testGetQuoteLineItems_ProfessionalCosts() {
        String opptyName = GpCrmI_FakeDataGenerator.getRandomCompany();
        String params = getDefaultParams(opptyName);
        
        Account acc = new Account(Name = 'Acc1',
                                  Top_Level_Industry__c = 'Consumer Products', 
                                  Industry = 'Administration of Human Resource Programs',
                                  BillingCity = 'New York',
                                  BillingState = 'New York',
                                  BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                                  BillingCountry = 'United States',
                                  Other_Competitor__c = 'Another competitor',
                                  CurrencyIsoCode = 'USD');
        insert acc;
        
        Contact con = new Contact(LastName = 'Test Contact ',
                                  Email = 'test@test.com',
                                  MailingCountry = 'United States',
                                  MailingState = 'California',
                                  AccountId = acc.Id);
        insert con;
        
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        Product2 testProfessionalProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'Professional',
            IsActive = true
        );
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        PricebookEntry testProfessionalPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProfessionalProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        Opportunity oppCreated = new Opportunity(Name = 'Test Opportunity', AccountId = acc.Id, Type = 'New Business', 
                                                 Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
                                                 Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
                                                 CurrencyIsoCode = 'USD',
                                                 CloseDate = Date.today(), StageName = 'Proposal', 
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
        
        //insert oppCreated;
        Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c,Account.Client_Legal_Entity_Name__c, Pricebook2Id FROM Opportunity limit 1];
        
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        for (Integer i = 0; i < 1; i++) {
            SBQQ__Quote__c quote = new SBQQ__Quote__c();
            quote.SBQQ__Opportunity2__c = opp.Id;
            quote.SBQQ__SalesRep__c = Userinfo.getUserId();
            quote.SBQQ__Primary__c = true;
            quote.Pricing_Model__c = 'Meridian Prime';
            quote.Contracting_Country__c = 'United States';
            quote.CurrencyIsoCode = 'USD';
            quote.Contracting_Currency__c = 'USD';
            quote.SBQQ__StartDate__c = Date.today().addDays(6);
            quote.Refundable_deposit_in_months__c = 100;
            quote.SBQQ__SubscriptionTerm__c = 12;
            quote.Is_GP_Contractor_Customer__c = true;
            quote.Invoices_withdrawal_type__c = 'Wire';
            quote.Contracting_Region__c = 'Americas ';
            quote.Payment_Terms__c = '3';
            quote.Payment_Method__c = 'Wire';
            quote.MA_Effective_Date__c = Date.today();
            quote.Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c;
            quote.Docu_Envelope_ID__c = GpCrmI_FakeDataGenerator.getRandomString(24);
            
            quote.Sub_Type__c = 'Meridian Quote';
            quote.Months_Until_Grace_Period_Ends__c = '';
            quotes.add(quote);
        }
        
        insert quotes;
        
        opp.SBQQ__PrimaryQuote__c = quotes[0].id; 
        update opp;
        
        
        System.assert(opp.Pricebook2Id != null);
        system.debug([Select Id,Name from SBQQ__Quote__c where Id =: opp.SBQQ__PrimaryQuote__c]);
        Id pricebookId = Test.getStandardPricebookId();
        System.assert(pricebookId != null);
        
        
        PricebookEntry recruitingEntry = createPricebookEntryForProfessionalCosts(opp.Pricebook2Id);
        SBQQ__QuoteLine__c line = createQuoteLinesForProfessionalCosts('Test Opportunity');
        line.GP_Professional_Total_Revenue__c = 2929;
        update line;
        
        // when
        Test.startTest();
        ApprovalRequestForCPQQuoteController apx = new ApprovalRequestForCPQQuoteController();
        apx.recId = opp.SBQQ__PrimaryQuote__c;
        List<String> quoteLineItems = apx.getQuoteLineItems();
        Integer numberofCountries = apx.numberOfCountries;
        Test.stopTest();
        system.assertNotEquals(null, quoteLineItems, 'quoteLineItems must not be null');
    }
    
    
    @isTest
    public static void testCurrencyList() {
        
        Test.startTest();
        // Call the getter method
        List<CurrencyType> result = getCurrencyList();        
        Test.stopTest();
        // Verify the result
        System.assertNotEquals(null, result, 'currencyList should not be null');
    }
    
    /**
* Retrieves the list of currency types from the ApprovalRequestForCPQQuoteController.
* @return The list of currency types.
*/
    public static List<CurrencyType> getCurrencyList() {
        List<CurrencyType> currencyList = new List<CurrencyType>();
        currencyList = new ApprovalRequestForCPQQuoteController().currencyList;
        return currencyList;
    }
    
    /**
* Tests the 'getCountriesNames' method in the ApprovalRequestForCPQQuoteController class.
* Verifies the retrieval of country names.
*/
    @isTest
    public static void testGetCountriesName() {
        
        String opptyName = GpCrmI_FakeDataGenerator.getRandomCompany();
        String params = getDefaultParams(opptyName);
        
        Account acc = new Account(Name = 'Acc1',
                                  Top_Level_Industry__c = 'Consumer Products', 
                                  Industry = 'Administration of Human Resource Programs',
                                  BillingCity = 'New York',
                                  BillingState = 'New York',
                                  BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                                  BillingCountry = 'United States',
                                  Other_Competitor__c = 'Another competitor',
                                  CurrencyIsoCode = 'USD',
                                  Client_Legal_Entity_Name__c = GpCrmI_FakeDataGenerator.getRandomCompany()+' '+GpCrmI_FakeDataGenerator.getRandomString(8));
        insert acc;
        
        Contact con = new Contact(LastName = 'Test Contact ',
                                  Email = 'test@test.com',
                                  MailingCountry = 'United States',
                                  MailingState = 'California',
                                  AccountId = acc.Id);
        insert con;
        
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        
        Opportunity oppCreated = new Opportunity(Name = 'Test Opportunity', AccountId = acc.Id, Type = 'New Business', 
                                                 Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
                                                 Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
                                                 CurrencyIsoCode = 'USD',
                                                 CloseDate = Date.today(), StageName = 'Proposal', 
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
        
        // insert oppCreated;
        
        Opportunity opp = [SELECT Id, SBQQ__PrimaryQuote__c,Account.Client_Legal_Entity_Name__c, Pricebook2Id FROM Opportunity LIMIT 1];
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        for (Integer i = 0; i < 1; i++) {
            SBQQ__Quote__c quote = new SBQQ__Quote__c();
            quote.SBQQ__Opportunity2__c = opp.Id;
            quote.SBQQ__SalesRep__c = Userinfo.getUserId();
            quote.SBQQ__Primary__c = true;
            quote.Pricing_Model__c = 'Enterprise';
            quote.Contracting_Country__c = 'United States';
            quote.CurrencyIsoCode = 'USD';
            quote.Contracting_Currency__c = 'USD';
            quote.SBQQ__StartDate__c = Date.today().addDays(6);
            quote.Refundable_deposit_in_months__c = 100;
            quote.SBQQ__SubscriptionTerm__c = 12;
            quote.Is_GP_Contractor_Customer__c = true;
            quote.Invoices_withdrawal_type__c = 'Wire';
            quote.Contracting_Region__c = 'Americas ';
            quote.Payment_Terms__c = '3';
            quote.Payment_Method__c = 'Wire';
            quote.MA_Effective_Date__c = Date.today();
            quote.Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c;
            quote.Docu_Envelope_ID__c = GpCrmI_FakeDataGenerator.getRandomString(24);
            
            quote.Sub_Type__c = 'Meridian Quote';
            quote.Pricing_Model_Subtype__c = 'Month to Month' ;
            quote.Months_Until_Grace_Period_Ends__c = '';

            quotes.add(quote);
        }
        
        insert quotes;
        
        opp.SBQQ__PrimaryQuote__c = quotes[0].id; 
        update opp;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        
        PricebookEntry recruitingEntry = createPricebookEntryForProfessional(opp.Pricebook2Id);
        SBQQ__QuoteLine__c line = createQuoteLinesForProfessional('Test Opportunity');
        
        Test.startTest();
        ApprovalRequestForCPQQuoteController apx = new ApprovalRequestForCPQQuoteController();
        apx.recId = opp.SBQQ__PrimaryQuote__c;
        
        set<String> countriesName = apx.getCountriesNames();
        // Verify the result
        System.assertNotEquals(null, countriesName, 'countries should not be null');
        
        Test.stopTest();
    }
    
    /**
* Tests the 'getConvertedCurrency' method in the ApprovalRequestForCPQQuoteController class.
* Verifies the conversion of currency.
*/
    @isTest
    public static void testGetConvertedCurrency() {
        
        Test.startTest();
        ApprovalRequestForCPQQuoteController apx = new ApprovalRequestForCPQQuoteController();
        Decimal convertedCurrency = apx.getConvertedCurrency('USD', 12);
        // Verify the result
        System.assertNotEquals(null, convertedCurrency, 'convertedCurrency should not be null');
        
        Test.stopTest();
    }
    
    /**
* Tests the 'getQuoteContratorValues' method in the ApprovalRequestForCPQQuoteController class.
* Verifies the retrieval of quote contractor values.
*/
    @isTest
    public static void testGetQuoteContratorValues() {
        
        String opptyName = GpCrmI_FakeDataGenerator.getRandomCompany();
        String params = getDefaultParams(opptyName);
        
        Account acc = new Account(Name = 'Acc1',
                                  Top_Level_Industry__c = 'Consumer Products', 
                                  Industry = 'Administration of Human Resource Programs',
                                  BillingCity = 'New York',
                                  BillingState = 'New York',
                                  BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                                  BillingCountry = 'United States',
                                  Other_Competitor__c = 'Another competitor',
                                  CurrencyIsoCode = 'USD');
        insert acc;
        
        Contact con = new Contact(LastName = 'Test Contact ',
                                  Email = 'test@test.com',
                                  MailingCountry = 'United States',
                                  MailingState = 'California',
                                  AccountId = acc.Id);
        insert con;
        
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        
        Opportunity oppCreated = new Opportunity(Name = opptyName, AccountId = acc.Id, Type = 'New Business', 
                                                 Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
                                                 Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
                                                 CurrencyIsoCode = 'USD',
                                                 CloseDate = Date.today(), StageName = 'Proposal', 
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
        
        //insert oppCreated;
        
        Opportunity opp = [SELECT Id,Name, SBQQ__PrimaryQuote__c,Account.Client_Legal_Entity_Name__c, Pricebook2Id FROM Opportunity LIMIT 1];
        
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        for (Integer i = 0; i < 1; i++) {
            SBQQ__Quote__c quote = new SBQQ__Quote__c();
            quote.SBQQ__Opportunity2__c = opp.Id;
            quote.SBQQ__SalesRep__c = Userinfo.getUserId();
            quote.SBQQ__Primary__c = true;
            quote.Pricing_Model__c = 'Enterprise';
            quote.Contracting_Country__c = 'United States';
            quote.CurrencyIsoCode = 'USD';
            quote.Contracting_Currency__c = 'USD';
            quote.SBQQ__StartDate__c = Date.today().addDays(6);
            quote.Refundable_deposit_in_months__c = 100;
            quote.SBQQ__SubscriptionTerm__c = 12;
            quote.Is_GP_Contractor_Customer__c = true;
            quote.Invoices_withdrawal_type__c = 'Wire';
            quote.Contracting_Region__c = 'Americas ';
            quote.Payment_Terms__c = '3';
            quote.Payment_Method__c = 'Wire';
            quote.MA_Effective_Date__c = Date.today();
            quote.Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c;
            quote.Docu_Envelope_ID__c = GpCrmI_FakeDataGenerator.getRandomString(24);
            
            quote.Sub_Type__c = 'Meridian Quote';
            quote.Pricing_Model_Subtype__c = 'Month to Month' ;
            quote.Months_Until_Grace_Period_Ends__c = '';

            quotes.add(quote);
        }
        
        insert quotes;
        
        opp.SBQQ__PrimaryQuote__c = quotes[0].id; 
        update opp;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        
        PricebookEntry recruitingEntry = createPricebookEntryForContractorFee(opp.Pricebook2Id);
        PricebookEntry recruitingEntryContractorTransactionFee = createPricebookEntryForContractorTransactionFee(opp.Pricebook2Id);
        SBQQ__QuoteLine__c line = createQuoteLinesForProfessionalForContractorFee(opp.Name);
        SBQQ__Quote__c quote = [Select Id,Name,Is_GP_Contractor_Customer__c from SBQQ__Quote__c where Id =: opp.SBQQ__PrimaryQuote__c];
        quote.Is_GP_Contractor_Customer__c = true;
        update quote;
        Test.startTest();
        ApprovalRequestForCPQQuoteController apx = new ApprovalRequestForCPQQuoteController();
        apx.recId = opp.SBQQ__PrimaryQuote__c;
        List<String> quoteContratorValues = apx.getQuoteContratorValues();
        // Verify the result
        System.assertNotEquals(null, quoteContratorValues, 'convertedCurrency should not be null');
        Test.stopTest();
    }
    
    /**
* Tests the 'getApproverName' method in the ApprovalRequestForCPQQuoteController class.
* Verifies the retrieval of the approver name and comments.
*/
    @isTest
    public static void testGetApproverName() {
        
        String opptyName = GpCrmI_FakeDataGenerator.getRandomCompany();
        String params = getDefaultParams(opptyName);
        
        Account acc = new Account(Name = 'Acc1',
                                  Top_Level_Industry__c = 'Consumer Products', 
                                  Industry = 'Administration of Human Resource Programs',
                                  BillingCity = 'New York',
                                  BillingState = 'New York',
                                  BillingStreet = '145 Pine Haven Shores Rd Ste 1000d',
                                  BillingCountry = 'United States',
                                  Other_Competitor__c = 'Another competitor',
                                  CurrencyIsoCode = 'USD',
                                  Client_Legal_Entity_Name__c = GpCrmI_FakeDataGenerator.getRandomCompany()+' '+GpCrmI_FakeDataGenerator.getRandomString(8)
                                 );
        insert acc;
        
        Contact con = new Contact(LastName = 'Test Contact ',
                                  Email = 'test@test.com',
                                  MailingCountry = 'United States',
                                  MailingState = 'California',
                                  AccountId = acc.Id);
        insert con;
        
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            ProductCode = 'SERVICE_FEE_BASE',
            IsActive = true
        );
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'Universal Price Book');
        insert testPricebook;
        
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        
        Opportunity oppCreated = new Opportunity(Name = opptyName, AccountId = acc.Id, Type = 'New Business', 
                                                 Pricebook2Id = testPricebook.Id, SBQQ__QuotePricebookId__c = testPricebook.Id,
                                                 Contracting_Country__c = 'United States', Contracting_Currency__c = 'USD', 
                                                 CurrencyIsoCode = 'USD',
                                                 CloseDate = Date.today(), StageName = 'Proposal', 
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
        
        //insert oppCreated;
        Opportunity opp = [SELECT Id,Name, SBQQ__PrimaryQuote__c,Account.Client_Legal_Entity_Name__c, Pricebook2Id FROM Opportunity LIMIT 1];
        
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        for (Integer i = 0; i < 1; i++) {
            SBQQ__Quote__c quote = new SBQQ__Quote__c();
            quote.SBQQ__Opportunity2__c = opp.Id;
            quote.SBQQ__SalesRep__c = Userinfo.getUserId();
            quote.SBQQ__Primary__c = true;
            quote.Pricing_Model__c = 'Enterprise';
            quote.Contracting_Country__c = 'United States';
            quote.CurrencyIsoCode = 'USD';
            quote.Contracting_Currency__c = 'USD';
            quote.SBQQ__StartDate__c = Date.today().addDays(6);
            quote.Refundable_deposit_in_months__c = 100;
            quote.SBQQ__SubscriptionTerm__c = 12;
            quote.Is_GP_Contractor_Customer__c = true;
            quote.Invoices_withdrawal_type__c = 'Wire';
            quote.Contracting_Region__c = 'Americas ';
            quote.Payment_Terms__c = '3';
            quote.Payment_Method__c = 'Wire';
            quote.MA_Effective_Date__c = Date.today();
            quote.Client_Legal_Entity__c = opp.Account.Client_Legal_Entity_Name__c;
            quote.Docu_Envelope_ID__c = GpCrmI_FakeDataGenerator.getRandomString(24);
            
            quote.Sub_Type__c = 'Meridian Quote';
            quote.Pricing_Model_Subtype__c = 'Month to Month' ;
            quote.Months_Until_Grace_Period_Ends__c = '';

            quotes.add(quote);
        }
        
        insert quotes;
        
        opp.SBQQ__PrimaryQuote__c = quotes[0].id; 
        update opp;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        
        PricebookEntry recruitingEntry = createPricebookEntryForContractorFee(opp.Pricebook2Id);
        
        SBQQ__QuoteLine__c line = createQuoteLinesForProfessionalForContractorFee(opp.Name);
        SBQQ__Quote__c quote = [Select Id,Name,Is_GP_Contractor_Customer__c from SBQQ__Quote__c where Id =: opp.SBQQ__PrimaryQuote__c];
        quote.Is_GP_Contractor_Customer__c = true;
        update quote;
        
        User testUser = [SELECT Id, Name, Alias, profile.name FROM User where profile.name = 'Standard User' limit 1];
        /*ProcessDefinition pd = [SELECT Name,DeveloperName, Id, Type, CreatedDate, State, LockType FROM ProcessDefinition WHERE Type = 'Approval' and State = 'Active' limit 1];
Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
req.setComments('Approve.');

req.setProcessDefinitionNameOrId(pd.DeveloperName);
req.setSkipEntryCriteria(true);

req.setSubmitterId(UserInfo.getUserId()); 
req.setNextApproverIds(new Id[] {testUser.id});
req.setObjectId(quote.Id);

Approval.ProcessResult result = Approval.process(req);*/
        
        Test.startTest();
        ApprovalRequestForCPQQuoteController apx = new ApprovalRequestForCPQQuoteController();
        String approverName = apx.approverName ;
        String comments = apx.comments;
        // Verify the result
        
        Test.stopTest();
        System.assertNotEquals(null, approverName, 'approverName should not be null');
        System.assertNotEquals(null, comments, 'Comments should not be null');
    }
    
    @isTest
    public static void testgetSaleforceBaseUrl() {
        
        Test.startTest();
        // Call the getter method
        String result = getSaleforceBaseUrl();        
        Test.stopTest();
        // Verify the result
        System.assertEquals(Url.getSalesforceBaseUrl().toExternalForm() , result, 'SaleforceBaseUrl should not be null');
    }
    
    /**
* Retrieves the SaleforceBaseUrl from the ApprovalRequestForCPQQuoteController.
* @return The SaleforceBaseUrl
*/
    public static String getSaleforceBaseUrl() {
        String orgBaseUrl = '';
        orgBaseUrl = new ApprovalRequestForCPQQuoteController().saleforceBaseUrl;
        return orgBaseUrl;
    }
    
}