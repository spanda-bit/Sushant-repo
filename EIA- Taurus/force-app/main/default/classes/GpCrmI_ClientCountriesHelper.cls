public class GpCrmI_ClientCountriesHelper { 
    
    public static void appendCountriesForMeridianClients(JSONGenerator gen, Id opportunityId) {
            gen.writeFieldName('clientCountries');
            gen.writeStartArray();

        List<AggregateResult> countries = [SELECT GP_Country__r.Name country_name, SBQQ__Quote__r.MA_Effective_Date__c effective_date, GP_Country__r.GP_unique_ISO_code__c country_iso_code
                                              FROM SBQQ__QuoteLine__c
                                              WHERE SBQQ__Quote__r.SBQQ__Opportunity2__c = :opportunityId
                                              AND SBQQ__Quote__r.SBQQ__Primary__c = true
                                              AND GP_Country__c != null
                                              GROUP BY GP_Country__r.Name, SBQQ__Quote__r.MA_Effective_Date__c, GP_Country__r.GP_unique_ISO_code__c];

        for (AggregateResult ar : countries) {
            gen.writeStartObject();
            if(ar.get('effective_date') != null) {
                gen.writeDateField('addendumEnrollmentDate', (Date)ar.get('effective_date'));
                gen.writeStringField('addendumEnrollmentDateSource', 'MA_Effective_Date__c field from the related Quote');
            }
            if(ar.get('country_name') != null) {
                String countryName = (String)ar.get('country_name');
                String countryNameGPP = GpCrmI_BillingAddressUtils.getCountryNameForGPP(countryName);
                if(countryNameGPP != null){
                    gen.writeStringField('country', countryNameGPP);
                    gen.writeStringField('countrySource', 'GP_Country__r.Name field from the SBQQ__QuoteLine__c object (converted to GPP name)');
                }else{
                    gen.writeStringField('country', countryName);
                    gen.writeStringField('countrySource', 'GP_Country__r.Name field from the SBQQ__QuoteLine__c object (not converted to GPP name)');    
                }
                
            }
            if(ar.get('country_iso_code') != null) {
                gen.writeStringField('countryIsoCode', (String)ar.get('country_iso_code'));
                gen.writeStringField('countryIsoCodeSource', 'GP_Country__r.GP_unique_ISO_code__c field from the SBQQ__QuoteLine__c object');
            }
            gen.writeEndObject();
        }

        gen.writeEndArray();
    }
    
    // CPQ 1.0 (non Meridian customers)
    public static void appendClientCountriesJson(JSONGenerator gen, Id opportunityId){
        
        // SBQQ__ListPrice__c contains the price without discounts
        // SBQQ__NetPrice__c contains the price with discunts after calculations
        
        // aka country products
        List<SBQQ__QuoteLine__c> countries = [SELECT Id, SBQQ__ProductName__c, SBQQ__Product__r.Country_Product_ISO__c, Country_Product_ISO__c, SBQQ__EffectiveStartDate__c, SBQQ__StartDate__c,
                                              Monthly_Currency_Fee__c, Total_Monthly_Cost__c, Monthly_Fee_Total__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c,
                                              Ann_Tax_Filling_Fee_Net_Price_Child__c , Estimated_Social_Charges__c, Accruing_statutory_severance__c,
                                              VAT_GST__c, X1_time_3rd_party_Fees_for_Pension_Plan__c, 
                                              Monthly_Fee_Variable_Original__c, Monthly_Fee_Variable_Final__c,
                                              Markup_on_Expenses__c, Markup_on_Expenses_amount__c,
                                              Minimum_Monthly_Service_Fee__c, Min_Monthly_Service_Fee_Original__c, Monthly_Service_Fee_Final__c, 
                                              Monthly_Service_Fee_Original__c, Monthly_Service_Fee_Total_Disc__c, Min_Monthly_Service_Fee_Final__c,
                                              Setup_Fee_per_Additional_Professional__c, SBQQ__Quote__c, 
                                              SBQQ__Quote__r.MA_Effective_Date__c, SBQQ__Quote__r.SBQQ__Account__r.Pricing_Model__c
                                              FROM SBQQ__QuoteLine__c 
                                              WHERE SBQQ__Quote__r.SBQQ__Opportunity2__c = :opportunityId
                                              AND SBQQ__Quote__r.SBQQ__Primary__c = true
                                              AND Country_Product__c  = true
                                              ORDER BY CreatedDate ASC];
        
        
        // aka non country products
        List<SBQQ__QuoteLine__c> extraFees = [SELECT SBQQ__ProductCode__c, SBQQ__RequiredBy__c, SBQQ__NetPrice__c, 
                                              SBQQ__ListPrice__c, Contractor__c, Total_Monthly_Cost__c, Original_Monthly_Total_Fee__c,
                                              Country_Product__c, Min_Monthly_Service_Fee_Final__c,Min_Monthly_Service_Fee_Discount__c, 
                                              Min_Monthly_Service_Fee_Original__c, SBQQ__Quote__r.MA_Effective_Date__c, 
                                              SBQQ__Quote__r.SBQQ__Account__r.Pricing_Model__c 
                                              FROM SBQQ__QuoteLine__c 
                                              WHERE SBQQ__Quote__r.SBQQ__Opportunity2__c = :opportunityId
                                              AND SBQQ__Quote__r.SBQQ__Primary__c = true
                                              AND Country_Product__c  = false
                                              ORDER BY CreatedDate ASC];
        
        Map<Id,List<SBQQ__QuoteLine__c>> extraFeesPerCountry = new Map<Id,List<SBQQ__QuoteLine__c>>();
        for(Integer i = 0; i < extraFees.size(); i++){
            SBQQ__QuoteLine__c fee = extraFees[i];
            if(!extraFeesPerCountry.containsKey(fee.SBQQ__RequiredBy__c)){
                extraFeesPerCountry.put(fee.SBQQ__RequiredBy__c, new List<SBQQ__QuoteLine__c>{fee});
            }else {
                extraFeesPerCountry.get(fee.SBQQ__RequiredBy__c).add(fee);        
            }
        }
        gen.writeFieldName('clientCountries');
        gen.writeStartArray();
        if(countries.size() > 0){
            // iterate the countries and build a json to be sent to GPP
            List<String> uniqueCountries = new List<String>();
            for(Integer i = 0; i < countries.size() ; i++){
                // do not send repeated countries because GPP doesn't support it
                // so take the oldest country added to the quote if it is repeated
                // the list of countries is sorted by created date asc
                SBQQ__QuoteLine__c countryQuoteLine = countries[i];
                String countryIsoCode = countryQuoteLine.SBQQ__Product__r.Country_Product_ISO__c;
                if(!uniqueCountries.contains(countryIsoCode)){
                    uniqueCountries.add(countryIsoCode);
                    gen.writeStartObject();
                    writeSetUpFeePerProfessional(gen, countryQuoteLine);
                    writeEffectiveStartDate(gen, countryQuoteLine);
                    writeCountryNameAndCode(gen,countryQuoteLine);
                    writeMonthlyServiceFee(gen,countryQuoteLine);
                    writeCurrencyTransactionFeeForCountry(gen,countryQuoteLine); 
                    writeOneTimeFee(gen,countryQuoteLine);
                    writeEstimatedSocialCharges(gen,countryQuoteLine);
                    writeAccruingStatutorySeverance(gen,countryQuoteLine);
                    writeIndirectTax(gen,countryQuoteLine);
                    writeMarkupOnExpenses(gen,countryQuoteLine);
                    writeOriginalMSAFlag(gen);
                    String countryName = GpCrmI_BillingAddressUtils.getCountryNameByIsoCode(countryQuoteLine.Country_Product_ISO__c);
                    writeStandardFees(gen, extraFeesPerCountry.get(countryQuoteLine.Id), countryName);
                    gen.writeEndObject();
                }
            }
        }
        gen.writeEndArray();
    }
    
    
    public static void writeOriginalMSAFlag(JSONGenerator gen){ 
        // for now we assume this is a new client so the pricing sync up comes from a brand new MSA Contract
        gen.writeBooleanField('originalMsa', true);
        gen.writeStringField('originalMsaSource', 'Hard-coded as true');
    }
    
    public static void writeSetUpFeePerProfessional(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){ 
        // NG-24533 any value greater or queals than 0 should make flat fee No and create the two tiers in GPP
        if(countryQuoteLine.Setup_Fee_per_Additional_Professional__c != null){
            if(countryQuoteLine.Setup_Fee_per_Additional_Professional__c < 0) throw new GpCrmI_Exception('Set up fee per professional cannot be less than 0. Current value: '+countryQuoteLine.Setup_Fee_per_Additional_Professional__c+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('setUpFeePerProfessional', countryQuoteLine.Setup_Fee_per_Additional_Professional__c );  
        }
    }
    
    // Addendum Signed Date
    public static void writeEffectiveStartDate(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){ 
        // the effective date can be empty in some situations. We delegate that validaiton to GPP
        if(countryQuoteLine.SBQQ__Quote__r.MA_Effective_Date__c != null){
            gen.writeDateField('addendumEnrollmentDate', countryQuoteLine.SBQQ__Quote__r.MA_Effective_Date__c);     
            gen.writeStringField('addendumEnrollmentDateSource', 'SBQQ__Quote__r.MA_Effective_Date__c field from the SBQQ__QuoteLine__c object');     
        } 
    }
    
    public static void writeCountryNameAndCode(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        String country =  GpCrmI_BillingAddressUtils.getCountryNameByIsoCode(countryQuoteLine.SBQQ__Product__r.Country_Product_ISO__c);
        if(country == null) {
            String message = 'Error processing the product "'+countryQuoteLine.SBQQ__ProductName__c+'" from the primary quote. ';
            message += 'The country by the ISO code "'+countryQuoteLine.SBQQ__Product__r.Country_Product_ISO__c+'" was not found. ';
            message += 'Contact a Salesforce Administrator to review the "State and Country/territory picklists"';
            throw new GpCrmI_Exception(message);
        }
        gen.writeStringField('country', country);
        gen.writeStringField('countryIsoCode', countryQuoteLine.SBQQ__Product__r.Country_Product_ISO__c);
    }
    
    // Monthly Service fee aka Management Fee       
    public static void writeMonthlyServiceFee(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        
        // In the Addendum appears as "Minimum Monthly Services Fee per Professional"
        Double managementFeeOriginal = countryQuoteLine.Min_Monthly_Service_Fee_Original__c; // the original cost
        if(managementFeeOriginal != null){
            gen.writeNumberField('managementFeeOriginal', managementFeeOriginal );
            // NG-35656 - gen.writeNumberField('flatManagementFeeOriginal', managementFeeOriginal ); // compatibility, it will be deleted
        }
        
        Double managementFee = countryQuoteLine.Min_Monthly_Service_Fee_Final__c; // what the client pays 
        if(managementFee != null){
            if(managementFee < 0) throw new GpCrmI_Exception('Management fee amount cannot be less than 0. Current value: '+managementFee+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('managementFee', managementFee ); 
            // NG-35656 - gen.writeNumberField('flatManagementFee', managementFee ); // compatibility, it will be deleted
        }
        
        if(countryQuoteLine.Monthly_Service_Fee_Original__c != null 
           && countryQuoteLine.Monthly_Service_Fee_Final__c != null
           && countryQuoteLine.Monthly_Fee_Variable_Final__c != null){
               
               Double managementFeePercentageOriginal = countryQuoteLine.Monthly_Service_Fee_Original__c;
               
               gen.writeNumberField('managementFeePercentageOriginal', managementFeePercentageOriginal ); // the original cost %
               // NG-35656 - gen.writeNumberField('flatManagementFeePercentageOriginal', managementFeePercentageOriginal ); // compatibility, it will be deleted
               
               Double managementFeePercentage = countryQuoteLine.Monthly_Fee_Variable_Final__c;
               if(countryQuoteLine.Monthly_Service_Fee_Final__c != managementFeePercentageOriginal){
                   managementFeePercentage = countryQuoteLine.Monthly_Service_Fee_Final__c;   
               }
               
               if(managementFeePercentage < 0) throw new GpCrmI_Exception('Management fee percentage cannot be less than 0. Current value: '+managementFeePercentage+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
               
               // In the addendum appears as "Monthly Services Fee"
               gen.writeNumberField('managementFeePercentage', managementFeePercentage ); // what the client pays %
               // NG-35656 - gen.writeNumberField('flatManagementFeePercentage', managementFeePercentage ); // compatibility, it will be deleted
           }
    }
    
    // One Time Fee, aka Set Up fee.
    // Set up fee for Standard pricing model is always 0
    public static void writeOneTimeFee(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        String pricingModel = countryQuoteLine.SBQQ__Quote__r.SBQQ__Account__r.Pricing_Model__c;
        Double finalprice = pricingModel != null && pricingModel.toLowerCase() == 'standard' ? 0 : countryQuoteLine.SBQQ__NetPrice__c;
        if(finalprice != null){
            // In the Addendum appears as "Set up Fee per Professional"
            if(finalprice < 0) throw new GpCrmI_Exception('One Time Fee cannot be less than 0. Current value: '+finalprice+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('setUpFee', finalprice); // value after discounts
        }
        Double originalPrice = pricingModel != null && pricingModel.toLowerCase() == 'standard' ? 0 : countryQuoteLine.SBQQ__ListPrice__c;
        if(originalPrice != null){
            // In the addendum it appears as: USD $4,007.00 (SBQQ__ListPrice__c) discounted to USD $3,339.17 (SBQQ__NetPrice__c)
            gen.writeNumberField('setUpFeeOriginal', originalPrice);
        }
    }
    
    // Estimated Social Charges aka Estimated Social Cost % 
    public static void writeEstimatedSocialCharges(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        if(countryQuoteLine.Estimated_Social_Charges__c != null){
            // percentage
            if(countryQuoteLine.Estimated_Social_Charges__c < 0) throw new GpCrmI_Exception('Estimated Social Charges cannot be less than 0. Current value: '+countryQuoteLine.Estimated_Social_Charges__c+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('estimatedSocialCostPct', countryQuoteLine.Estimated_Social_Charges__c);
        }
    }
    
    // Accruing Statutory Severance aka Severance Accrual %
    public static void writeAccruingStatutorySeverance(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        if(countryQuoteLine.Accruing_statutory_severance__c != null){
            // it's a percentage
            // in the addendum appears as "Severance Accrual, billed monthly"
            if(countryQuoteLine.Accruing_statutory_severance__c < 0) throw new GpCrmI_Exception('Severance Accrual cannot be less than 0. Current value: '+countryQuoteLine.Accruing_statutory_severance__c+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('severanceAccrualPct', countryQuoteLine.Accruing_statutory_severance__c);
        }
    }
    
    // Indirect Tax % --> Indirect Tax %
    public static void writeIndirectTax(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        if(countryQuoteLine.VAT_GST__c != null){
            // it's a percentage
            // in the addendum appears as "Indirect Tax applied to Invoice"
            if(countryQuoteLine.VAT_GST__c < 0) throw new GpCrmI_Exception('Local Levy cannot be less than 0. Current value: '+countryQuoteLine.VAT_GST__c+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('indirectTaxPct', countryQuoteLine.VAT_GST__c);
        }
    }
    
    // Markup on Expenses (GPP -> EXPENSES MARKUP )
    public static void writeMarkupOnExpenses(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        //NG-26891 
        //if comes with both values (amount and percentage), we should take the precedence for the percentage
        boolean isFlatFee = countryQuoteLine.Markup_on_Expenses__c == 0 || countryQuoteLine.Markup_on_Expenses__c == null;
        
        // NG-25888
        // some countries come with a percentage %0.00 as default value instead of null 
        // so we assign both fields and check if the amount (Markup_on_Expenses_amount__c) is greater than 0:
        if(countryQuoteLine.Markup_on_Expenses__c  != null){
            // it's a percentage
            // in the addendum appears as "TBD"
            if(countryQuoteLine.Markup_on_Expenses__c < 0) throw new GpCrmI_Exception('Expenses markup percentage cannot be less than 0. Current value: '+countryQuoteLine.Markup_on_Expenses__c+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
            gen.writeNumberField('expensesMarkup', countryQuoteLine.Markup_on_Expenses__c);
            gen.writeBooleanField('isFlatExpensesMarkup', false);
        }
        
        if(countryQuoteLine.Markup_on_Expenses_amount__c   != null 
           && countryQuoteLine.Markup_on_Expenses_amount__c > 0 
           && isFlatFee){
               // it's a value that represents money
               // in the addendum appears as "TBD"
               if(countryQuoteLine.Markup_on_Expenses_amount__c < 0) throw new GpCrmI_Exception('Expenses markup amount cannot be less than 0. Current value: '+countryQuoteLine.Markup_on_Expenses_amount__c+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
               gen.writeNumberField('expensesMarkup', countryQuoteLine.Markup_on_Expenses_amount__c);
               gen.writeBooleanField('isFlatExpensesMarkup', true);
           }
        
    }
    
    public static void writeStandardFees(JSONGenerator gen, List<SBQQ__QuoteLine__c> standardFeesPerCountry, String countryName){
        gen.writeFieldName('standardFeesPerProfessional');
        gen.writeStartArray();
        if(standardFeesPerCountry != null) {
            for(Integer i = 0; i < standardFeesPerCountry.size() ; i++){
                SBQQ__QuoteLine__c fee = standardFeesPerCountry[i];
                gen.writeStartObject();
                if(fee.SBQQ__ProductCode__c != null){
                    gen.writeStringField('feeName', fee.SBQQ__ProductCode__c);
                    if(fee.SBQQ__ProductCode__c == 'Professional Costs'){
                        // what client pays: Min_Monthly_Service_Fee_Final__c (we used to use Total_Monthly_Cost__c)
                        // the orginal price: Min_Monthly_Service_Fee_Discount__c (we do not use it but in case we need it)
                        // the discount made: Min_Monthly_Service_Fee_Original__c (we used to use Original_Monthly_Total_Fee__c)
                        if(fee.Min_Monthly_Service_Fee_Final__c !=null){
                            if(fee.Min_Monthly_Service_Fee_Final__c < 0) {
                                throw new GpCrmI_Exception('Fee '+fee.SBQQ__ProductCode__c+' cannot be less than 0 (final price). Current value: '+fee.Min_Monthly_Service_Fee_Final__c+' Country: '+countryName);
                            }
                            gen.writeNumberField('feeAmount', fee.Min_Monthly_Service_Fee_Final__c);
                        } 
                        if(fee.Min_Monthly_Service_Fee_Original__c  !=null){
                            if(fee.Min_Monthly_Service_Fee_Original__c < 0) {
                                throw new GpCrmI_Exception('Fee '+fee.SBQQ__ProductCode__c+' cannot be less than 0 (original price). Current value: '+fee.Min_Monthly_Service_Fee_Original__c+' Country: '+countryName);
                            }
                            gen.writeNumberField('feeAmountOriginal', fee.Min_Monthly_Service_Fee_Original__c);
                        } 
                    }else{
                        if(fee.SBQQ__NetPrice__c !=null){
                            if(fee.SBQQ__NetPrice__c < 0) {
                                throw new GpCrmI_Exception('Fee '+fee.SBQQ__ProductCode__c+' cannot be less than 0 (final price). Current value: '+fee.SBQQ__NetPrice__c+' Country: '+countryName);
                            }
                            gen.writeNumberField('feeAmount', fee.SBQQ__NetPrice__c);  
                        } 
                        if(fee.SBQQ__ListPrice__c !=null){
                            if(fee.SBQQ__ListPrice__c < 0) {
                                throw new GpCrmI_Exception('Fee '+fee.SBQQ__ProductCode__c+' cannot be less than 0 (original price). Current value: '+fee.SBQQ__ListPrice__c+' Country: '+countryName);
                            }
                            gen.writeNumberField('feeAmountOriginal', fee.SBQQ__ListPrice__c);  
                        }
                    }
                }
                
                gen.writeEndObject();
            }
        }
        gen.writeEndArray();
    }
    
    // for country-level pricing
    public static void writeCurrencyTransactionFeeForCountry(JSONGenerator gen, SBQQ__QuoteLine__c countryQuoteLine){
        Double percentage = countryQuoteLine.Monthly_Currency_Fee__c;
        if(percentage != null && percentage < 0) throw new GpCrmI_Exception('Monthly Currency Fee cannot be less than 0. Current value: '+percentage+' Product: '+countryQuoteLine.SBQQ__ProductName__c);
        if(percentage != null) gen.writeNumberField('currencyTransactionFeePct', percentage);
        
    }
}