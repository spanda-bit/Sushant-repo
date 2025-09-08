public class GpCrmI_CountryFeeScripts {
    
    // SET UP ALL COUNTRIES WITH ALL FEES 
    // How to run:
    // GpCrmI_CountryFeeScripts.setUpAllCountries();
    public static void setUpAllCountries() {
        GpCrmI_SetUpAllCountriesFeesBatchable.run();
    }
    
    // SET UP ONE COUNTRY WITH ALL FEES (by IsoCode)
    // How to run:
    // GpCrmI_CountryFeeScripts.setUpOneCountry('XX');
    public static void setUpOneCountry(String isoCode) {
        Country__c country = [SELECT Id, ISO_2_Code__C 
                              FROM Country__c
                              WHERE ISO_2_Code__c = :isoCode];
        insert setUpOneCountry(country.Id, isoCode);
    }
    
    // SYNC ONE FEE BY ID
    // How to run:
    // GpCrmI_CountryFeeScripts.setUpOneFee('id');
    public static void setUpOneFee(Id feeId) {
        GpCrmI_CountryFeeChangedBatchable.run(new List<Id>{feeId});
    }
    
    public static CrmIntegrationDto__c setUpOneCountry(Id countryId, String isoCode) {
        System.debug('*** [SET UP ONE COUNTRY PRICING] STARTED: ' + countryId + ' ' + isoCode);
        List<Country_Specific_Fee__c> countrySpecificFees = [SELECT Id, Effective_Date__c, Product_Code__c, Expiry_Date__c, Discontinued__c,
                                                             Percentage_Price__c, Local_Currency_Amount__c, Mark_up__c, Fee_Type__c, CreatedDate,
                                                             Activate_this_record__c, Pricing_Engine_Expiry_Date__c
                                                             FROM Country_Specific_Fee__c
                                                             WHERE ISO_2_Code__c != null AND Country__c = :countryId AND Activate_this_record__c = true
                                                             ORDER BY name];  
        
        CrmIntegrationDto__c dto = GpCrmI_CountryFeeBuilder.writeCountryFeesIntoCrmIntegrationDto(countrySpecificFees, isoCode, countryId, 'countryFeeChanged');
        System.debug('*** [SET UP ONE COUNTRY PRICING] FINISHED: ' + countryId + ' ' + isoCode);
        return dto;
    }
    
}