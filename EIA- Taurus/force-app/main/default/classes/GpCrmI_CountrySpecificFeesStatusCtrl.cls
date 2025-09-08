public class GpCrmI_CountrySpecificFeesStatusCtrl {
    
    @AuraEnabled
    public static List<Country_Specific_Fee__c> getCountrySpecificFees(String countryId){
        return [SELECT Id, GPP_Last_Pricing_Sync_Up_Date__c, GPP_Last_Pricing_Sync_Up_Error_Message__c, Country__c, CreatedDate,
                Name, Is_Active__c, Product__r.Name, Country__r.Name, Country__r.ISO_2_Code__c, Effective_Date__c, Expiry_Date__c,
                Product_Code__c, Activate_this_record__c
                FROM Country_Specific_Fee__c  
                WHERE Country__c = :countryId 
                ORDER BY CreatedDate ASC
                LIMIT 100];   
    }
    
    @AuraEnabled
    public static void doReSync(String countryIsoCode){
        GpCrmI_CountryFeeScripts.setUpOneCountry(countryIsoCode);
    }
    
    @AuraEnabled
    public static void doReSyncFee(String feeId){
        GpCrmI_CountryFeeScripts.setUpOneFee(feeId);
    }  
    
     @AuraEnabled
    public static void doReSyncAllCountries(){
        GpCrmI_CountryFeeScripts.setUpAllCountries();
    } 
}