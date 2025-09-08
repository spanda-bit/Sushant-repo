public class GpCrmI_ContractedPriceHelper {
    
    //public static String[] SUPPORTED_PRODUCTS = new String[]{'MERIDIAN_PRIME', 'MERIDIAN_CORE', 'GLOBAL_CURRENCY_TRANSACTION_FEE', 'PROFESSIONAL COSTS', 'ONE-TIME SETUP FEE', 'ONE_TIME_TRANSITION_ADMIN_FEE', 'CONTRACTOR_FEE', 'CONTRACTOR_TRANSACTION', 'VISA_NEW_HIRE', 'VISA_RENEWAL', 'VISA_DEPENDENT', 'VISA_DEPENDENT_RENEWAL'};
        
        public static void syncUpByIds(List<Id> ids){
            List<SBQQ__ContractedPrice__c> records = getContractedPrices(ids);
            List<CrmIntegrationDto__c> dtos = generateCrmDto(records);
            insert dtos;
        }
    
    private static List<SBQQ__ContractedPrice__c> getContractedPrices(List<Id> ids){
        return [SELECT Id, Name, SBQQ__Account__c,
                SBQQ__Account__r.Name, 
                CurrencyIsoCode, 
                SBQQ__EffectiveDate__c, 
                SBQQ__ExpirationDate__c, 
                Pricing_Engine_Expiry_Date__c,
                SBQQ__NonDiscountable__c, 
                SBQQ__Price__c, 
                Percentage_Price_operational__c,
                Product_custom__c,
                Product_custom__r.ProductCode,
                SBQQ__Description__c, 
                SBQQ__Discount__c, 
                SBQQ__Account__r.GPP_Client_Id__c,
                Discontinued__c,
                CreatedDate,
                SBQQ__DiscountSchedule__c,
                Product_Code__c,
                GP_Country__c,
                Markup__c
                FROM SBQQ__ContractedPrice__c  
                WHERE id IN :ids
                //AND Product_Code__c IN :SUPPORTED_PRODUCTS
                // We don't want to sync Country products. At least for now?
                AND SBQQ__Product__r.Country_Product__c = false
                AND SBQQ__Account__r.GPP_Client_Id__c != null];
    }
    
    public static List<CrmIntegrationDto__c> generateCrmDto(List<SBQQ__ContractedPrice__c> records){
        List<CrmIntegrationDto__c> dtos = new List<CrmIntegrationDto__c>();
        for(SBQQ__ContractedPrice__c record: records){
            dtos.add(generateCrmDto(record));                
        }
        return dtos;
    }
    
    public static CrmIntegrationDto__c generateCrmDto(SBQQ__ContractedPrice__c record){
        JSONGenerator gen = JSON.createGenerator(false);// pretty = true doesn't generate a valid json
        String accountId = record.SBQQ__Account__c;
        
        // In the crm-integration middleware we handle arrays of ContractedPrice, so here
        // we create a single entry array. 
        gen.writeStartArray();
        addContractedPriceToJSON(record, gen);
        gen.writeEndArray();
        return new CrmIntegrationDto__c(AccountId__c = accountId, Payload__c=gen.getAsString(), PayloadType__c='contractedPrice');
    }
    
    public static void addDiscountScheduleInfo(SBQQ__ContractedPrice__c cp, JSONGenerator gen){        
        List<SBQQ__DiscountTier__c> discountTiers =	[SELECT SBQQ__Number__c, Tier_Price__c, SBQQ__LowerBound__c, SBQQ__UpperBound__c, 
                                                     Pricing_Engine_Upper_Bound__c 
                                                     FROM 	SBQQ__DiscountTier__c
                                                     WHERE SBQQ__Schedule__c = :cp.SBQQ__DiscountSchedule__c 
                                                     AND SBQQ__DiscountTier__c.CurrencyIsoCode = :cp.CurrencyIsoCode];
        gen.writeFieldName('tiers');
        gen.writeStartArray();
        for (SBQQ__DiscountTier__c  dt : discountTiers) {
            addDiscountTierToJSON(dt, gen);
        }
        gen.writeEndArray();
    }
    
    public static void addDiscountTierToJSON(SBQQ__DiscountTier__c dt, JSONGenerator gen){
        gen.writeStartObject();
        if(dt.SBQQ__Number__c != null)						gen.writeNumberField('tier',dt.SBQQ__Number__c);
        if(dt.Tier_Price__c != null)						gen.writeNumberField('amount',Math.abs(dt.Tier_Price__c));
        if(dt.SBQQ__LowerBound__c != null)					gen.writeNumberField('lowerProfessionalCount',dt.SBQQ__LowerBound__c);
        if(dt.SBQQ__UpperBound__c != null)					gen.writeNumberField('upperProfessionalCount',dt.SBQQ__UpperBound__c);
        if(dt.Pricing_Engine_Upper_Bound__c != null)		gen.writeNumberField('upperProfessionalCountPricingEngine',dt.Pricing_Engine_Upper_Bound__c);
        gen.writeEndObject();
    }
    
    public static void addContractedPriceToJSON(SBQQ__ContractedPrice__c cp, JSONGenerator gen) {
        gen.writeStartObject();
        gen.writeStringField('id',cp.Id);
        if(cp.SBQQ__EffectiveDate__c == null){
            // TODO we need more work to uncomment the following line because the Contracted Price Listener is not async
            // so this message will be displayed in the record page as a Flow Error and an email will be triggered.
            // We don't want that behavior / UX
            // throw new GpCrmI_Exception('Empty effective date for the contracted price '+cp.Name);
        }else {
            gen.writeDateField('effectiveDate',cp.SBQQ__EffectiveDate__c);
            gen.writeStringField('effectiveDateSource', 'SBQQ__EffectiveDate__c field from the SBQQ__ContractedPrice__c object');
        }
        
        if(cp.CreatedDate != null) 							gen.writeDateTimeField('createdDate',cp.CreatedDate);
        if(cp.SBQQ__Account__c != null)						gen.writeStringField('accountId',cp.SBQQ__Account__c);
        if(cp.SBQQ__Account__r.GPP_Client_Id__c != null)   	gen.writeStringField('clientId',cp.SBQQ__Account__r.GPP_Client_Id__c);
        if(cp.Pricing_Engine_Expiry_Date__c != null)		gen.writeDateField('expirationDate',cp.Pricing_Engine_Expiry_Date__c);
        if(cp.Discontinued__c != null)						gen.writeBooleanField('discontinued', cp.Discontinued__c);
        if(cp.GP_Country__c != null) 						gen.writeStringField('country', cp.GP_Country__c);
        if(cp.Markup__c != null)                            gen.writeNumberField('markup', cp.Markup__c);
        
        // Contracted prices fields precedence: Percentage > Price > Discount Schedule.
        if(cp.Percentage_Price_operational__c != null)
            gen.writeNumberField('percentage',cp.Percentage_Price_operational__c);
        else 
            if(cp.SBQQ__Price__c != null) {
                gen.writeNumberField('price',cp.SBQQ__Price__c);
            }
        else 
            if(cp.SBQQ__DiscountSchedule__c != null) {
                addDiscountScheduleInfo(cp, gen);
            }
        
        if(cp.Product_custom__c != null)					gen.writeStringField('productId',cp.Product_custom__c);
        if(cp.Product_Code__c != null)		                gen.writeStringField('productCode',cp.Product_Code__c);
        gen.writeEndObject();
    }
    
    public static List<SBQQ__ContractedPrice__c> getContractedPricesByAccountId(Id accountId){
        List<SBQQ__ContractedPrice__c > records = [SELECT Id, Name, SBQQ__Account__c,
                                                   SBQQ__Account__r.Name, 
                                                   CurrencyIsoCode, 
                                                   SBQQ__EffectiveDate__c, 
                                                   SBQQ__ExpirationDate__c,
                                                   Pricing_Engine_Expiry_Date__c,
                                                   SBQQ__NonDiscountable__c, 
                                                   SBQQ__Price__c, 
                                                   Percentage_Price_operational__c,
                                                   Product_custom__c,
                                                   Product_custom__r.ProductCode,
                                                   SBQQ__Description__c, 
                                                   SBQQ__Discount__c, 
                                                   SBQQ__Account__r.GPP_Client_Id__c,
                                                   Discontinued__c,
                                                   GP_Country__c,
                                                   CreatedDate,
                                                   Product_Code__c,
                                                   SBQQ__DiscountSchedule__c,
                                                   Markup__c
                                                   FROM SBQQ__ContractedPrice__c 
                                                   WHERE SBQQ__Account__c = :accountId 
                                                   //AND Product_Code__c IN :SUPPORTED_PRODUCTS
                                                   // We don't want to sync Country products. At least for now?
                                                   AND SBQQ__Product__r.Country_Product__c = false
                                                   AND SBQQ__Account__r.GPP_Client_Id__c != null];
        
        return records;
    }
    
    public static void createContractedPriceDtoByAccountId(Id accountId) {
        JSONGenerator gen = JSON.createGenerator(false);
        List<SBQQ__ContractedPrice__c> contractedPrices = getContractedPricesByAccountId(accountId);
        
        // Do not generate empty CrmIntegrationDto.
        if (contractedPrices.size() > 0) { 
            gen.writeStartArray();
            for (SBQQ__ContractedPrice__c  cp : contractedPrices) {
                addContractedPriceToJSON(cp, gen);
            }
            gen.writeEndArray();
            CrmIntegrationDto__c dto = new CrmIntegrationDto__c(AccountId__c = accountId, 
                                                                Payload__c=gen.getAsString(), 
                                                                PayloadType__c='contractedPrice');
            insert dto;
        }	
    }
    
    /*public static void updatedNotSupportedRecords(List<Id> ids) {
        try{
            List<SBQQ__ContractedPrice__c > notSupportedRecords = getNotSupportedRecords(ids);
            for(SBQQ__ContractedPrice__c record :notSupportedRecords ){
                record.GPP_Last_Pricing_Sync_Up_Date__c = Date.today();
                record.GPP_Last_Pricing_Sync_Up_Error_Message__c = 'Not supported by pricing engine';
            }
            update notSupportedRecords;
        }catch(Exception e){
            // just log an error, we don't want to cut the process
            System.debug('Error processing not supported contraced prices');
        }
    }*/
    
    /*private static List<SBQQ__ContractedPrice__c > getNotSupportedRecords(List<Id> ids){
        return [SELECT Id, Name, GPP_Last_Pricing_Sync_Up_Date__c, GPP_Last_Pricing_Sync_Up_Error_Message__c,Product_Code__c
                FROM SBQQ__ContractedPrice__c  
                WHERE id IN :ids
                AND Product_Code__c NOT IN :GpCrmI_ContractedPriceHelper.SUPPORTED_PRODUCTS
                AND SBQQ__Account__r.GPP_Client_Id__c != null];
    }*/
    
}