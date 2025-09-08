public class GpCrmI_CountryFeeBuilder { 
    
    public static CrmIntegrationDto__c writeCountryFeesIntoCrmIntegrationDto(List<Country_Specific_Fee__c> countrySpecificFees, String isoCode, Id countryId, String payloadType) {
        JSONGenerator countryGenerator = JSON.createGenerator(false);// pretty = true doesn't generate a valid json
        countryGenerator.writeStartObject();
        countryGenerator.writeStringField('countryIsoCode', isoCode);
        countryGenerator.writeFieldName('countrySpecificFees'); 
        countryGenerator.writeStartArray();
        
        for (Country_Specific_Fee__c countrySpecificFee : countrySpecificFees) {
            countryGenerator.writeStartObject();
            countryGenerator.writeStringField('id', countrySpecificFee.Id);
            if (countrySpecificFee.Product_Code__c != null) countryGenerator.writeStringField('productCode', countrySpecificFee.Product_Code__c);
            if (countrySpecificFee.CreatedDate != null) {
                countryGenerator.writeDateTimeField('createdDate', countrySpecificFee.CreatedDate);
            }
            if (countrySpecificFee.Effective_Date__c != null) {
                countryGenerator.writeDateField('effectiveDate', countrySpecificFee.Effective_Date__c);    
            }
            if (countrySpecificFee.Pricing_Engine_Expiry_Date__c  != null) {
                countryGenerator.writeDateField('expiryDate', countrySpecificFee.Pricing_Engine_Expiry_Date__c);    
            }
            if (countrySpecificFee.Percentage_Price__c != null) {
                countryGenerator.writeNumberField('percentage', countrySpecificFee.Percentage_Price__c);    
            }
            if (countrySpecificFee.Mark_up__c  != null) {
                countryGenerator.writeNumberField('markupPercentage', countrySpecificFee.Mark_up__c);    
            }
            if (countrySpecificFee.Local_Currency_Amount__c != null) {
                countryGenerator.writeNumberField('localCurrencyAmount', countrySpecificFee.Local_Currency_Amount__c);    
            }
            if (countrySpecificFee.Fee_Type__c != null) {
                countryGenerator.writeStringField('feeType', countrySpecificFee.Fee_Type__c);    
            }
            if (countrySpecificFee.Discontinued__c != null) {
                countryGenerator.writeBooleanField('discontinued', countrySpecificFee.Discontinued__c);
            }
            
            //TODO: This nested query can cause issues in the future. Is there a better way to do it without querying here?
            List<Country_Price__c> countryPrices = [SELECT Id, CurrencyIsoCode, List_Price__c 
                                                    FROM Country_Price__c
                                                    WHERE Country_Specific_Fee__c = :countrySpecificFee.Id
                                                    ORDER BY name];
            if (!countryPrices.isEmpty()) {
                countryGenerator.writeFieldName('countryPrices');
                countryGenerator.writeStartArray();
                for (Country_Price__c countryPrice : countryPrices) {
                    // only sync up fees with non empty values
                    if(countryPrice.List_Price__c != null && countryPrice.CurrencyIsoCode != null){
                        countryGenerator.writeStartObject();
                        countryGenerator.writeStringField('currency', countryPrice.CurrencyIsoCode);
                        countryGenerator.writeNumberField('amount', countryPrice.List_Price__c);    
                        //one country price 
                        countryGenerator.writeEndObject();
                    }
                }    
                
                //countryPrices
                countryGenerator.writeEndArray();             
            }
            
            //one country specific fee
            countryGenerator.writeEndObject();   
        }
        
        //end countrySpecificFees
        countryGenerator.writeEndArray();
        countryGenerator.writeEndObject();
        CrmIntegrationDto__c dto = new CrmIntegrationDto__c(Payload__c=countryGenerator.getAsString(), PayloadType__c=payloadType, CountryId__c=countryId);
        System.debug('[CRM INTEGRATION DTO] Country Pricing: ' + dto);
        return dto;
    }
}