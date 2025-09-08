@IsTest(IsParallel=false)
public with sharing class UpdatePriceOnVCMAndPBEOnCSFUpdateTest {
    @testSetup
    public static void setupMethod(){
        
        //create Test country
        Country__c testCountry = new Country__c(
        	Name = 'Poland',
            Active__c = true,
            Local_Currency__c = 'USD',
            ISO_2_Code__c = 'Us'
        );
        INSERT testCountry;
         Pricebook2 testPricebook = new Pricebook2(
             Name = 'Universal Price Book',
             CurrencyIsoCode = 'USD'
         );
        INSERT testPricebook;
        List<Product2> productList = new List<Product2>();
        Product2 testProductVisaRenewal = createProduct('VISA_RENEWAL',testCountry);
        productList.add(testProductVisaRenewal);
        Product2 testProductVisaNewHire = createProduct('VISA_NEW_HIRE',testCountry);
        productList.add(testProductVisaNewHire);
        Product2 testProductVisaDependent = createProduct('VISA_DEPENDENT',testCountry);
        productList.add(testProductVisaDependent);
        Product2 testProductVisaDependenRenewal = createProduct('VISA_DEPENDENT_RENEWAL',testCountry);
        productList.add(testProductVisaDependenRenewal);
        INSERT productList;
        List<PricebookEntry> priceBookEntryList = new List<PricebookEntry>();
        List<Country_Specific_Fee__c> countrySpecificFeeList = new List<Country_Specific_Fee__c>();
        List<Visa_pricing_matrix__c> visaPricingMatrixList = new List<Visa_pricing_matrix__c>();
        List<String> currencies = new List<String>{'USD','AUD','CAD','EUR','GBP','SGD'};
        for(Product2 product: productList){
            //insert PBE Records
            priceBookEntryList.add(createPricebookEntry(testPricebook.Id,product));
            //insert CSF Records
            countrySpecificFeeList.add(createCountrySpecificFee(product,testCountry));
            //insert VCM Records
            visaPricingMatrixList.addAll(createVisaPricingMatrix(product,testCountry,currencies));
        }
        INSERT priceBookEntryList;
        INSERT countrySpecificFeeList;
        INSERT visaPricingMatrixList;
        //insert Country Price Records
        List<Country_Price__c> countryPriceList = new List<Country_Price__c>();
        for(Country_Specific_Fee__c csf: countrySpecificFeeList){
            countryPriceList.addAll(createCountryPrice(currencies,csf));
        }
        INSERT countryPriceList;
        
    }
    public static Country_Specific_Fee__c createCountrySpecificFee(Product2 product,Country__c country){
        Country_Specific_Fee__c testCountrySpecificFee = new Country_Specific_Fee__c(
        	Name = product.Name,
            Country__c = country.Id,
            Product__c = product.Id,
            Activate_this_record__c = true,
            CurrencyIsoCode = 'USD',
            Fee_Type__c = 'Fixed',
            Mark_up__c = 0,
            Reason_for_creation_change__c = 'Test Reason',
            Effective_Date__c = Date.Today()-1
        );
        return testCountrySpecificFee;
    }
    public static Product2 createProduct(String productCode,Country__c country){
        Product2 testProduct = new Product2(
        	Name = productCode,
            Country__c = country.Id,
            ProductCode = productCode,
            isActive = true,
            CurrencyIsoCode = 'USD',
            Country_Product_ISO__c = 'US'
        );
        return testProduct;
    }
    public static PricebookEntry createPricebookEntry(Id pricebookId,Product2 product) { 
        
         // it is required to add the products also to the standard pricebook
        PricebookEntry entryStandard = new PricebookEntry();
        entryStandard.pricebook2Id = Test.getStandardPricebookId();
        entryStandard.product2id = product.id;
        entryStandard.unitprice = 1249.0;
        entryStandard.isactive = true;
        insert entryStandard;
        
        PricebookEntry entry = new PricebookEntry();
        entry.Pricebook2Id = pricebookId;
        entry.Product2Id = product.id;
        entry.UnitPrice = 1249.0;
        entry.isActive = true;
        return entry; 
    }
    public static List<Visa_pricing_matrix__c> createVisaPricingMatrix(Product2 product,Country__c country,List<String> currencies) {        
        List<Visa_pricing_matrix__c> visaPricingMatrixList = new List<Visa_pricing_matrix__c>();
        for(String currencyCode : currencies){
            Visa_pricing_matrix__c visaPricingMatrix = new Visa_pricing_matrix__c();
            visaPricingMatrix.CurrencyIsoCode = currencyCode;
            visaPricingMatrix.Product__c = product.id;
            visaPricingMatrix.Price__c = 124.0;
            visaPricingMatrix.Country__c = country.Name;
            visaPricingMatrixList.add(visaPricingMatrix);
        }
        return visaPricingMatrixList; 
    }
    public static List<Country_Price__c> createCountryPrice(List<String> currencies, Country_Specific_Fee__c countrySpecificFee){
        List<Country_Price__c> countryPriceList = new List<Country_Price__c>();
        for(String currencyCode : currencies){
            Country_Price__c countryPrice = new Country_Price__c(
            	CurrencyIsoCode = currencyCode,
                List_Price__c = 10,
                Country_Specific_Fee__c = countrySpecificFee.Id
            );
            countryPriceList.add(countryPrice);
        }
        return countryPriceList;
    }
    
    @IsTest
    static void testGetQuoteLineItems(){
        Test.startTest();
        List<Country_Specific_Fee__c> countrySpecificFeeList = [Select Id,Apply_these_prices_to_CPQ_1_0__c from Country_Specific_Fee__c];
        UpdatePriceOnVCMAndPBEOnCSFUpdate.updateVCMAndPBEOnCSFChange(countrySpecificFeeList);
        List<Country_Specific_Fee__c> countrySpecificFeeUpdatedList = [Select Id,Apply_these_prices_to_CPQ_1_0__c from Country_Specific_Fee__c where Id IN :countrySpecificFeeList];
        
        Test.stopTest();
    }
}