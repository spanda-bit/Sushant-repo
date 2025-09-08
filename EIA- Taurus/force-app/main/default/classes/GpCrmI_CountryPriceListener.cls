public class GpCrmI_CountryPriceListener {
    
    //If a Country Price changes, we need to send a whole fee object anyway. Send one object per Country_Specific_Fee__c id.
    @InvocableMethod(label='GpCrmI_CountryPriceListener'
                     description='GpCrmI_CountryPriceListener'
                     category='Country Price')
    public static void send(List<Id> countryPricesIds) {
        System.debug('*** [COUNTRY PRICE CREATE/UPDATE] STARTED: ' + countryPricesIds);
        //Is there a better way to get all Country_Specific_Fee__c ids at once from countryPrices ids?
        List<Country_Price__c> countryPrices = [SELECT Id, Country_Specific_Fee__c 
                                                FROM Country_Price__c
                                                WHERE ID IN :countryPricesIds];
        
        Set<Id> countrySpecificFeesIds = new Set<Id>();
        for (Country_Price__c countryPrice : countryPrices) {
            countrySpecificFeesIds.add(countryPrice.Country_Specific_Fee__c);
        }
        System.debug('[COUNTRY PRICE CREATE/UPDATE] Country Specific Fees of changed Country Prices: ' + countrySpecificFeesIds);
        GpCrmI_CountryFeeChangedBatchable.run(new List<Id>(countrySpecificFeesIds));
        System.debug('*** [COUNTRY PRICE CREATE/UPDATE] STARTED: ' + countryPricesIds);
    }
}