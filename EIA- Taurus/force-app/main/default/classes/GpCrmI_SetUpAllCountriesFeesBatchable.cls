public class GpCrmI_SetUpAllCountriesFeesBatchable implements Database.Batchable<sObject> {
    
    public GpCrmI_SetUpAllCountriesFeesBatchable() {   
    }
    
    public static void run() {
        GpCrmI_SetUpAllCountriesFeesBatchable batch = new GpCrmI_SetUpAllCountriesFeesBatchable();
        Id batchId = Database.executebatch(batch, 25);
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('*** [SET UP ALL COUNTRIES PRICING] STARTED ***');
        return Database.getQueryLocator([SELECT Id, ISO_2_Code__c, Name
                                         FROM Country__c
                                         WHERE ISO_2_Code__c != null
                                         ORDER BY name]);
    }
    
    public void execute(Database.BatchableContext bc, List<Country__c> countries) {
        List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
        for (Country__c country : countries) {
            try {
                dtos.add(GpCrmI_CountryFeeScripts.setUpOneCountry(country.Id, country.ISO_2_Code__c));    
            } catch (Exception e){
                System.debug('[SET UP ALL COUNTRIES PRICING] error processing the country ' + country.ISO_2_Code__c + '. ' + e.getMessage());
            }
        }
        insert dtos;
        System.debug('[SET UP ALL COUNTRIES PRICING] Countries count to send in this batch: ' + dtos.size());
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('*** [SET UP ALL COUNTRIES PRICING] FINISHED ***');
    }    
}