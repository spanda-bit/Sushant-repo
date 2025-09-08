public class GpCrmI_CountryFeeChangedBatchable implements Database.Batchable<sObject> {
    
    private List<Id> feeIds;
    
    public GpCrmI_CountryFeeChangedBatchable(List<Id> feeIds) {   
        this.feeIds = feeIds;
    }
    
    public static void run(List<Id> feeIds){
        GpCrmI_CountryFeeChangedBatchable batch = new GpCrmI_CountryFeeChangedBatchable(feeIds);
        Id batchId = Database.executebatch(batch, 50);
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('*** [COUNTRY FEE CREATE/UPDATE] STARTED: '+ feeIds);
        return Database.getQueryLocator([SELECT Id, Effective_Date__c, Product_Code__c, Expiry_Date__c, Fee_Type__c, Discontinued__c,
                                         Percentage_Price__c, Local_Currency_Amount__c, Iso_2_Code__c, Mark_up__c, CreatedDate,
                                         Activate_this_record__c, Country__c, Pricing_Engine_Expiry_Date__c
                                  FROM Country_Specific_Fee__c
                                  WHERE ID in :feeIds AND Activate_this_record__c = true
                                  ORDER BY Iso_2_Code__c]);          
    }
    
    public void execute(Database.BatchableContext bc, List<Country_Specific_Fee__c> countrySpecificFees) {
        List<CrmIntegrationDto__c> crmIntegrationDtos = new List<CrmIntegrationDto__c>();
        
        Map<string, List<Country_Specific_Fee__c>> feesPerCountryCode = groupByIso2Code(countrySpecificFees);
        
        for (List<Country_Specific_Fee__c> feesPerCountry : feesPerCountryCode.values()) {
            try {           
                CrmIntegrationDto__c dto = GpCrmI_CountryFeeBuilder.writeCountryFeesIntoCrmIntegrationDto(feesPerCountry, feesPerCountry.get(0).ISO_2_Code__c, feesPerCountry.get(0).Country__c, 'countryFeeChanged');
                crmIntegrationDtos.add(dto);
        	} catch(Exception e){
            	System.debug('[COUNTRY FEE CREATE/UPDATE] error processing the fee. ' + e.getMessage());
        	}
        }
        insert crmIntegrationDtos;
    }
    
    public void finish(Database.BatchableContext bc){
    	System.debug('*** [COUNTRY FEE CREATE/UPDATE] FINISHED: '+ feeIds);
    }  
    
    private static Map<string, List<Country_Specific_Fee__c>> groupByIso2Code(List<Country_Specific_Fee__c> countrySpecificFees) {
        Map<string, List<Country_Specific_Fee__c>> feesPerCountryCode = new Map<string, List<Country_Specific_Fee__c>>();
        for (Country_Specific_Fee__c countrySpecificFee : countrySpecificFees) {
            if (!feesPerCountryCode.containsKey(countrySpecificFee.ISO_2_Code__c)) {
                feesPerCountryCode.put(countrySpecificFee.ISO_2_Code__c, new List<Country_Specific_Fee__c>{countrySpecificFee});
            } else {
                feesPerCountryCode.get(countrySpecificFee.ISO_2_Code__c).add(countrySpecificFee);
            }
        }
        return feesPerCountryCode;
    }

}