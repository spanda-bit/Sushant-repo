public class GpCrmI_QuoteHelper {
    
    
    public static SBQQ__Quote__c  getPrimaryQuote(Id opportunityId){
        // there shouldn't be more than one primary quote but just in case we take the most recent one
        List<SBQQ__Quote__c> quotes =  [SELECT Id, Name, Is_GP_Recruit_Customer__c, Pricing_Model__c, 
                                        Refundable_deposit_in_months__c, SBQQ__SalesRep__r.Name,  
                                        SBQQ__SalesRep__r.Email, CurrencyIsoCode, SBQQ__Primary__c,
                                        Is_GP_Contractor_Customer__c, MA_Contract_Country__c,
                                        Payment_Terms__c, Payment_Method__c, MA_Effective_Date__c,
                                        Client_Legal_Entity__c, Docu_Envelope_ID__c, Test_Group__c, Contracting_Region__c,
                                        SBQQ__Opportunity2__r.Type, SBQQ__Opportunity2__r.RecordType.DeveloperName
                                        FROM SBQQ__Quote__c 
                                        WHERE SBQQ__Opportunity2__c = :opportunityId
                                        AND SBQQ__Primary__c = true
                                        ORDER BY CreatedDate DESC
                                        LIMIT 1]; 
        if(quotes.size() == 1) return quotes.get(0);
        return null;
    }
    
    public static void appendJson(JSONGenerator gen, Id opportunityId, String pricingModel){
        
        SBQQ__Quote__c quote = getPrimaryQuote(opportunityId);
        if(quote == null) return;
        
        Boolean isNewBusiness = quote.SBQQ__Opportunity2__r.Type == 'New Business';
        Boolean isMainRecordType = quote.SBQQ__Opportunity2__r.RecordType.DeveloperName == 'Main_Record_Type';
        Boolean isMeridian = pricingModel != null && pricingModel.toLowerCase().startsWith('meridian');
        
        gen.writeStringField('salesforceQuoteId', quote.Id);
        
        appendSalesRep(gen, quote);
        
        appendEffectiveDate(gen, quote, pricingModel, isNewBusiness, isMainRecordType);
        
        String campaignCode = getCampaignCode(pricingModel, quote.Test_Group__c);
        if(campaignCode != null) gen.writeStringField('campaignCode', campaignCode);
        
        if(isMeridian){
        	GpCrmI_ClientCountriesHelper.appendCountriesForMeridianClients(gen, opportunityId);    
        }else{
            GpCrmI_ClientCountriesHelper.appendClientCountriesJson(gen, opportunityId);
            appendContractorJson(gen, opportunityId);
        }
        
        
        appendDocuSignEnvelopeId(gen, quote, isNewBusiness, isMainRecordType);
        
        // Enterprise, Standard and Contractor Only have these fields in the Quote. For Meridian we get them from the Account
        //if(!isMeridian) appendPaymentTerms(gen, quote);
        //if(!isMeridian) appendPaymentMethod(gen, quote);
        //if(!isMeridian) appendRefundableDeposit(gen, quote);
        //if(!isMeridian) appendContractCountry(gen, quote, isMainRecordType);
        
    }

    /*public static void appendPaymentTerms(JSONGenerator gen, SBQQ__Quote__c quote){
        if (quote.Payment_Terms__c != null){
            gen.writeStringField('clientTermDays', quote.Payment_Terms__c);  
            gen.writeStringField('clientTermDaysSource', 'GP Payment Terms field from the Quote');  
        }        
    }
    
    public static void appendPaymentMethod(JSONGenerator gen, SBQQ__Quote__c quote){
        if (quote.Payment_Method__c != null) {
            gen.writeStringField('paymentMethod', quote.Payment_Method__c);
            gen.writeStringField('paymentMethodSource', 'Payment Method field from the Quote');
        }        
    }
    
    public static void appendRefundableDeposit(JSONGenerator gen, SBQQ__Quote__c quote){
        if (quote.Refundable_deposit_in_months__c != null) {
            gen.writeNumberField('refundableDepositInMonths', quote.Refundable_deposit_in_months__c);
            gen.writeStringField('refundableDepositInMonthsSource', 'Refundable deposit (in months) field from the Quote');
        }
    }*/
    
    public static void appendSalesRep(JSONGenerator gen, SBQQ__Quote__c quote){
        if(quote.SBQQ__SalesRep__c != null && quote.SBQQ__SalesRep__r.Email != null){
            String salesRepEmail = quote.SBQQ__SalesRep__r.Email.toLowerCase();
            if(salesRepEmail.endsWith('.invalid')){
                // .invalid happens during salesforce refresh so we remove that part of the email in order to be mapped with GPP
                salesRepEmail =  salesRepEmail.split('.invalid').get(0);
            }
            gen.writeStringField('salesRepEmail', salesRepEmail);
            gen.writeStringField('salesRepEmailSource', 'SBQQ__SalesRep__r.Email field from the Quote');
        }
    }
    
    /*public static void appendContractCountry(JSONGenerator gen, SBQQ__Quote__c quote, Boolean isMainRecordType){
        if(quote.CurrencyIsoCode != null) {
            gen.writeStringField('currencyCode', quote.CurrencyIsoCode);
            gen.writeStringField('currencyCodeSource', 'CurrencyIsoCode field from the Quote');
        }
        if(isMainRecordType && quote.MA_Contract_Country__c == null){
            throw new GpCrmI_Exception('MA Contract Country is empty in the primary quote. '+
                                       'The Contracting Region for the primary quote is not supported by the integration: '+quote.Contracting_Region__c);
        }else{
            // MA_Contract_Country__c is a formula field that depends on the value from Contracting_Region__c
            gen.writeStringField('contractCountry', quote.MA_Contract_Country__c);
            gen.writeStringField('contractCountrySource', 'MA Contract Country from the primary the Quote');
            
            // sending twice with two differen attributes for backward compatibility
            gen.writeStringField('msaContractCountry', quote.MA_Contract_Country__c); 
            gen.writeStringField('msaContractCountrySource', 'MA Contract Country from the primary the Quote');
        }
        
        if(quote.Contracting_Region__c != null){
            // this is not used by the integration but we set it just for troubleshooting
            gen.writeStringField('contractingRegion', quote.Contracting_Region__c);
            gen.writeStringField('contractingRegionSource', 'MA Contract Region from the primary the Quote');
        }
        
    }*/
    
    public static void appendEffectiveDate(JSONGenerator gen, SBQQ__Quote__c quote, String pricingModel, Boolean isNewBusiness, Boolean isMainRecordType){
        Date effectiveDate = quote.MA_Effective_Date__c;
        if(isMainRecordType && isNewBusiness && effectiveDate == null){
            throw new GpCrmI_Exception('MA Effective Date in the Primary Quote cannot be empty for New Business Opportunity');
        }
        
        if(effectiveDate != null){
            gen.writeDateField('maEffectiveDate', effectiveDate); 
            gen.writeStringField('maEffectiveDateSource', 'MA_Effective_Date__c field from the Quote'); 
            
            gen.writeDateField('msaContractServicesStartDate', effectiveDate); 
            gen.writeStringField('msaContractServicesStartDateSource', 'MA_Effective_Date__c field from the Quote'); 
            
            if(pricingModel != null && pricingModel.toLowerCase() != 'contractor only'){
                gen.writeDateField('msaContractPeoStartDate', effectiveDate); 
                gen.writeStringField('msaContractPeoStartDateSource', 'MA_Effective_Date__c field from the Quote'); 
            }
        }
    }
    
    public static void appendDocuSignEnvelopeId(JSONGenerator gen, SBQQ__Quote__c quote, Boolean isNewBusiness, Boolean isMainRecordType){
        if(isMainRecordType && isNewBusiness && 
           (quote.Docu_Envelope_ID__c == null || quote.Docu_Envelope_ID__c.trim() == '' )){
               // this error won't be saved in the summary error message in the oppty because a VR won't allow it
               throw new GpCrmI_Exception('DocuSign Envelope ID in the Primary Quote cannot be empty for New Business Opportunity');
           }
        if (quote.Docu_Envelope_ID__c != null) {
            if(!GpCrmI_Utils.isValidDocuSignEnvelopeId(quote.Docu_Envelope_ID__c)){
                throw new GpCrmI_Exception('DocuSign Envelope ID '+quote.Docu_Envelope_ID__c+' in the Primary Quote it is not valid');
            }
            gen.writeStringField('docuSignEnvelopeId', quote.Docu_Envelope_ID__c.toLowerCase());
            gen.writeStringField('docuSignEnvelopeIdSource', 'Docu_Envelope_ID__c field from the primary Quote');
        }
    }
    
    public static void appendContractorJson(JSONGenerator gen, Id opportunityId){
        SBQQ__QuoteLine__c line = getContractorInfo(opportunityId);
        
        if(line != null && line.SBQQ__Quote__r.SBQQ__Account__r.GPP_Client_Id__c != null){
            gen.writeFieldName('contractor');
            gen.writeStartObject();
            
            if(line.SBQQ__Quote__r.SBQQ__Account__c != null ) gen.writeStringField('accountId', line.SBQQ__Quote__r.SBQQ__Account__c);
            if(line.SBQQ__Quote__r.SBQQ__Account__r.Name != null ) gen.writeStringField('accountName', line.SBQQ__Quote__r.SBQQ__Account__r.Name);
            if(line.SBQQ__Quote__r.SBQQ__Account__r.GPP_Client_Id__c != null ) gen.writeStringField('clientId', line.SBQQ__Quote__r.SBQQ__Account__r.GPP_Client_Id__c);
            
            // contractor transaction fee percentage
            if(line.Contractor__c != null ) gen.writeNumberField('transactionFeePercentage', line.Contractor__c / 100 );
            
            if(line.Min_Monthly_Service_Fee_Final__c != null ) gen.writeNumberField('monthlyFeeAmountFinal', line.Min_Monthly_Service_Fee_Final__c );
            if(line.Min_Monthly_Service_Fee_Original__c != null ) gen.writeNumberField('monthlyFeeAmountOriginal', line.Min_Monthly_Service_Fee_Original__c );
            
            if(line.Monthly_Service_Fee_Final__c != null ) gen.writeNumberField('monthlyFeePercentageFinal', line.Monthly_Service_Fee_Final__c / 100 );
            if(line.Monthly_Service_Fee_Original__c != null ) gen.writeNumberField('monthlyFeePercentageOriginal', line.Monthly_Service_Fee_Original__c / 100);
            
            
            String effectiveDateString = formatEffectiveDate(line.SBQQ__Quote__r.MA_Effective_Date__c);
            if(effectiveDateString != null){
                gen.writeStringField('effectiveDate', effectiveDateString);
                gen.writeStringField('effectiveDateSource', 'MA_Effective_Date__c field from the related Quote');
            }
            
            gen.writeEndObject();
        }
    }
    
    
    private static String formatEffectiveDate(Date effectiveDate){
        if(effectiveDate == null) return null;
        String effectiveDateString = String.valueOf(effectiveDate.year()) + '-';
        if (effectiveDate.month() < 10) {
            effectiveDateString += '0';
        }
        effectiveDateString += String.valueOf(effectiveDate.month());
        return effectiveDateString;
    }
    
    // This method is part of CPQ 1 an it is necessary for Self Serve
    public static SBQQ__QuoteLine__c getContractorInfo(Id opportunityId){
        System.debug('getting contractor info for the oppty '+opportunityId);
        
        // it should return only one line  
        // the product code for CPQ 1.0 is "G-P Contractor", for CPQ 2.0 the contractor fee will go through contracted prices
        // so we could have contractor only with a CPQ 2.0, in that case this query will return null
        List<SBQQ__QuoteLine__c> lines = [SELECT Contractor__c, 
                                          Min_Monthly_Service_Fee_Final__c,Min_Monthly_Service_Fee_Original__c,
                                          Monthly_Service_Fee_Final__c, Monthly_Service_Fee_Original__c,
                                          SBQQ__Quote__r.SBQQ__Account__c,
                                          SBQQ__Quote__r.SBQQ__Account__r.Name,
                                          SBQQ__Quote__r.SBQQ__Account__r.GPP_Client_Id__c,
                                          SBQQ__Quote__r.MA_Effective_Date__c
                                          FROM SBQQ__QuoteLine__c 
                                          WHERE SBQQ__Quote__r.SBQQ__Opportunity2__c = :opportunityId
                                          AND SBQQ__Quote__r.SBQQ__Primary__c = true
                                          AND Country_Product__c  = false
                                          AND SBQQ__ProductCode__c = 'G-P Contractor'
                                          ORDER BY CreatedDate DESC
                                          LIMIT 1];
        
        if(lines.size() > 0) return lines.get(0);
        else return null;
    }
    
    public static String getCampaignCode(String pricingModel, String testGroup){
        if(pricingModel == null || testGroup == null) return null;
        
        if(pricingModel.toLowerCase().trim() == 'enterprise'){
            if(testGroup.toLowerCase().trim() == 'group a'){
                return '2022Q4PriceTest-GroupA-%Enterprise';
            }
            if(testGroup.toLowerCase().trim() == 'group b'){
                return '2022Q4PriceTest-GroupB-FixedEnterprise';
            }
        } 
        
        if(pricingModel.toLowerCase().trim() == 'standard'){
            if(testGroup.toLowerCase().trim() == 'group a'){
                return '2022Q4PriceTest-GroupA-Standard';
            }
            if(testGroup.toLowerCase().trim() == 'group b'){
                return '2022Q4PriceTest-GroupB-Standard';
            }
        }
        
        if(pricingModel.toLowerCase().trim() == 'meridian prime' && testGroup.toLowerCase().trim() == 'group a'){
			return 'DEC2023-Prime599';
        } 
        return null;
    }
    
    public static Boolean hasOnlyGPContractorProducts(Id opportunityId){
        List<SBQQ__QuoteLine__c> lines = [SELECT SBQQ__ProductName__c
                    FROM SBQQ__QuoteLine__c 
                    WHERE SBQQ__Quote__r.SBQQ__Opportunity2__c = :opportunityId
                    AND SBQQ__Quote__r.SBQQ__Primary__c = true];
            
        return lines.size() == 1 && lines.get(0).SBQQ__ProductName__c == 'G-P Contractor';
    }
    
}