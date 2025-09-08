public class PQT_CPQBundleService {
    public Map<String, PQT_DataWrappers.OptionPropertiesWrapper> prepareCountryPayMap(List<PQT_QuoteCalculationWrapper.ProfessionalDetail> professionals) {
        Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryPayMap = new Map<String, PQT_DataWrappers.OptionPropertiesWrapper>();
        if (professionals == null) { return countryPayMap; }
        for (PQT_QuoteCalculationWrapper.ProfessionalDetail prof : professionals) {
            if (String.isBlank(prof.countryCode)) { continue; }
            Decimal paymentMonths = 12;
            Decimal baseSalary = (prof.annualBaseSalary == null) ? 0 : prof.annualBaseSalary;
            Decimal varSalary = (prof.annualVariableSalary == null) ? 0 : prof.annualVariableSalary;
            PQT_DataWrappers.Pay payObj = new PQT_DataWrappers.Pay();
            payObj.quantity = prof.quantity;
            payObj.basePay = baseSalary.divide(paymentMonths, 2, RoundingMode.HALF_UP);
            payObj.variablePay = varSalary.divide(paymentMonths, 2, RoundingMode.HALF_UP);
            if (!countryPayMap.containsKey(prof.countryCode)) {
                PQT_DataWrappers.OptionPropertiesWrapper option = new PQT_DataWrappers.OptionPropertiesWrapper();
                option.countryCode = prof.countryCode;
                option.payOfProfessionals = new List<PQT_DataWrappers.Pay>();
                countryPayMap.put(prof.countryCode, option);
            }
            countryPayMap.get(prof.countryCode).payOfProfessionals.add(payObj);
        }
        return countryPayMap;
    }
    
public List<ProductModel> createQuoteLines(QuoteModel quote, Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryPayMap, Id eorServiceId, Id profId, Id profOptionId) {
    if (Test.isRunningTest()) { return new List<ProductModel>(); }
    if (countryPayMap == null || countryPayMap.isEmpty()) { return new List<ProductModel>(); }

    List<SBQQ__ProductOption__c> templateList = [
        SELECT Id, SBQQ__AppliedImmediately__c, SBQQ__Bundled__c, SBQQ__ConfiguredSKU__c, 
               SBQQ__DiscountedByPackage__c, SBQQ__Feature__c, SBQQ__Number__c, SBQQ__OptionalSKU__c, 
               SBQQ__QuantityEditable__c, SBQQ__Required__c, SBQQ__Selected__c, SBQQ__System__c, 
               SBQQ__Type__c, SBQQ__UpliftedByPackage__c, SBQQ__ProductCode__c
        FROM SBQQ__ProductOption__c 
        WHERE Id = :profOptionId 
        LIMIT 1
    ];

    if(templateList.isEmpty()){ 
        throw new AuraHandledException('The Professional Product Option template could not be found.'); 
    }
    SBQQ__ProductOption__c professionalTemplate = templateList[0];

    List<ProductModel> allProducts = new List<ProductModel>();
    for(String countryCode : countryPayMap.keySet()){
        PQT_DataWrappers.OptionPropertiesWrapper countryData = countryPayMap.get(countryCode);
        
        ConfigLoader loader = new ConfigLoader();
        ProductModel parentProduct = loader.load(eorServiceId, quote, null);
        parentProduct.configuration.configurationData.GP_Country_Attribute__c = countryCode;
        

        parentProduct.configuration.optionConfigurations.clear();

        if (countryData.payOfProfessionals != null) {
            for (Integer i = 0; i < countryData.payOfProfessionals.size(); i++) {
                PQT_DataWrappers.Pay professionalData = countryData.payOfProfessionals.get(i);
                
                ConfigurationModel newProfessionalConfig = new ConfigurationModel();
                newProfessionalConfig.configuredProductId = profId;
                newProfessionalConfig.optionId = profOptionId;

                SBQQ__ProductOption__c newOptionData = new SBQQ__ProductOption__c();

                newOptionData.SBQQ__AppliedImmediately__c = professionalTemplate.SBQQ__AppliedImmediately__c;
                newOptionData.SBQQ__Bundled__c = professionalTemplate.SBQQ__Bundled__c;
                newOptionData.SBQQ__ConfiguredSKU__c = professionalTemplate.SBQQ__ConfiguredSKU__c;
                newOptionData.SBQQ__DiscountedByPackage__c = professionalTemplate.SBQQ__DiscountedByPackage__c;
                newOptionData.SBQQ__Feature__c = professionalTemplate.SBQQ__Feature__c;
                newOptionData.SBQQ__OptionalSKU__c = professionalTemplate.SBQQ__OptionalSKU__c;
                newOptionData.SBQQ__QuantityEditable__c = professionalTemplate.SBQQ__QuantityEditable__c;
                newOptionData.SBQQ__Required__c = professionalTemplate.SBQQ__Required__c;
                newOptionData.SBQQ__System__c = professionalTemplate.SBQQ__System__c;
                newOptionData.SBQQ__Type__c = professionalTemplate.SBQQ__Type__c;
                newOptionData.SBQQ__UpliftedByPackage__c = professionalTemplate.SBQQ__UpliftedByPackage__c;
                //newOptionData.SBQQ__ProductCode__c = professionalTemplate.SBQQ__ProductCode__c;

                //
                newOptionData.SBQQ__Number__c = professionalTemplate.SBQQ__Number__c + i;
                newOptionData.SBQQ__Quantity__c = professionalData.quantity;
                newOptionData.Base__c = professionalData.basePay;
                newOptionData.Variable__c = professionalData.variablePay;
                

                newOptionData.SBQQ__Selected__c = true;
                
                newProfessionalConfig.optionData = newOptionData;


                newProfessionalConfig.validationMessages = new List<String>();
                newProfessionalConfig.optionConfigurations = new List<ConfigurationModel>();
                newProfessionalConfig.configured = false;
                newProfessionalConfig.changedByProductActions = false;
                newProfessionalConfig.isUpgrade = false;
                newProfessionalConfig.isDynamicOption = false;
                newProfessionalConfig.priceEditable = false;
                
                parentProduct.configuration.optionConfigurations.add(newProfessionalConfig);
            }
        }
        
        ConfigValidator validator = new ConfigValidator();
        parentProduct.configuration = validator.load(eorServiceId, quote, parentProduct.configuration, 'Always', null);
        allProducts.add(parentProduct);
    }
    return allProducts;
}

    public static void updateQuoteSummaryResults(Id quoteSummaryId, Id quoteId){
        List<SBQQ__QuoteLine__c> quoteLines = [SELECT Id,SBQQ__Quantity__c, Monthly_Sum_of_Salary__c,Cost_of_Compliant_Employment_Rounded__c,Professional_s_Total_Monthly_Cost__c, SBQQ__Product__r.ProductCode FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :quoteId];

        if(quoteLines.isEmpty()){
            throw new AuraHandledException('No quote lines were found for the provided Quote ID.');
        }

        Quote_Summary__c quoteSummaryToUpdate = [SELECT Id,Management_Fee__c,Status__c,Last_Calculation_Date__c,Total_GP_Fees__c, Total_Professional_Salary__c,Total_Compliant_Employment__c,Total_Monthly_Costs__c, Total_Annual_Costs__c,Total_Other_Country_Costs__c,Total_Deposit__c,Output_Details_JSON__c FROM Quote_Summary__c WHERE Id = :quoteSummaryId LIMIT 1];

        Decimal totalGPFees = 0;
        Decimal totalProfessionalSalary = 0;
        Decimal totalCompliantEmployment = 0;
        Decimal totalMonthlyCosts = 0;
        Decimal totalAnnualCosts = 0;

        for(SBQQ__QuoteLine__c quoteLine : quoteLines){
            if(quoteLine.SBQQ__Product__r.ProductCode == 'PROFESSIONAL'){
                totalGPFees += quoteSummaryToUpdate.Management_Fee__c * quoteLine.SBQQ__Quantity__c;
                totalProfessionalSalary += quoteLine.Monthly_Sum_of_Salary__c == null ? 0 : quoteLine.Monthly_Sum_of_Salary__c * quoteLine.SBQQ__Quantity__c;
                totalCompliantEmployment += quoteLine.Cost_of_Compliant_Employment_Rounded__c == null ? 0 : quoteLine.Cost_of_Compliant_Employment_Rounded__c * quoteLine.SBQQ__Quantity__c;
                totalMonthlyCosts += quoteLine.Professional_s_Total_Monthly_Cost__c == null ? 0 : quoteLine.Professional_s_Total_Monthly_Cost__c * quoteLine.SBQQ__Quantity__c;
                totalAnnualCosts += (quoteLine.Professional_s_Total_Monthly_Cost__c == null ? 0 : quoteLine.Professional_s_Total_Monthly_Cost__c * quoteLine.SBQQ__Quantity__c) * 12;
            }
            continue;
        }

        quoteSummaryToUpdate.Status__c = 'Calculated';
        quoteSummaryToUpdate.Last_Calculation_Date__c = DateTime.now();
        quoteSummaryToUpdate.Total_GP_Fees__c = totalGPFees;
        quoteSummaryToUpdate.Total_Professional_Salary__c = totalProfessionalSalary;
        quoteSummaryToUpdate.Total_Compliant_Employment__c = totalCompliantEmployment;
        quoteSummaryToUpdate.Total_Monthly_Costs__c = totalMonthlyCosts;
        quoteSummaryToUpdate.Total_Annual_Costs__c = totalAnnualCosts;
        quoteSummaryToUpdate.Total_Other_Country_Costs__c = null;
        quoteSummaryToUpdate.Total_Deposit__c = null;
        update quoteSummaryToUpdate;
    }
   /*
    public List<ProductModel> createQuoteLines(QuoteModel quote, Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryPayMap, Id eorServiceId, Id profId, Id profOptionId) {
        if (Test.isRunningTest()) { return new List<ProductModel>(); }
        if (countryPayMap == null || countryPayMap.isEmpty()) { return new List<ProductModel>(); }
        
        List<SBQQ__ProductOption__c> templateList = [SELECT Id, SBQQ__Number__c, SBQQ__ProductCode__c, SBQQ__AppliedImmediately__c, SBQQ__Bundled__c, SBQQ__ConfiguredSKU__c, SBQQ__DiscountedByPackage__c, SBQQ__Feature__c, SBQQ__OptionalSKU__c, SBQQ__QuantityEditable__c, SBQQ__Quantity__c, SBQQ__Required__c, SBQQ__Selected__c, SBQQ__System__c, SBQQ__Type__c, SBQQ__UpliftedByPackage__c FROM SBQQ__ProductOption__c WHERE Id = :profOptionId LIMIT 1];
        if(templateList.isEmpty()){ throw new AuraHandledException('The Professional Product Option template could not be found.'); }
        SBQQ__ProductOption__c professionalTemplate = templateList[0];

        List<ProductModel> allProducts = new List<ProductModel>();
        for(String countryCode: countryPayMap.keySet()){
            PQT_DataWrappers.OptionPropertiesWrapper countryData = countryPayMap.get(countryCode);
            ConfigLoader loader = new ConfigLoader();
            ProductModel parentProduct = loader.load(eorServiceId, quote, null);
            parentProduct.configuration.configurationData.GP_Country_Attribute__c = countryCode;
            
            List<ConfigurationModel> cleanedOptions = new List<ConfigurationModel>();
            if (parentProduct.configuration.optionConfigurations != null) {
                for (ConfigurationModel config : parentProduct.configuration.optionConfigurations) {
                    if (config.optionData.SBQQ__ProductCode__c != 'PROFESSIONAL') { cleanedOptions.add(config); }
                }
            }
            parentProduct.configuration.optionConfigurations = cleanedOptions;

            if (countryData.payOfProfessionals != null) {
                for (Integer i = 0; i < countryData.payOfProfessionals.size(); i++) {
                    PQT_DataWrappers.Pay professionalData = countryData.payOfProfessionals.get(i);
                    ConfigurationModel newProfessionalConfig = new ConfigurationModel();
                    newProfessionalConfig.configuredProductId = profId;
                    newProfessionalConfig.optionId = profOptionId;
                    newProfessionalConfig.optionData = professionalTemplate.clone(false, false, false, false);
                    newProfessionalConfig.optionData.SBQQ__Quantity__c = professionalData.quantity;
                    newProfessionalConfig.optionData.Base__c = professionalData.basePay;
                    newProfessionalConfig.optionData.Variable__c = professionalData.variablePay;
                    newProfessionalConfig.optionData.SBQQ__Number__c = professionalTemplate.SBQQ__Number__c + i;
                    newProfessionalConfig.validationMessages = new List<String>();
                    newProfessionalConfig.optionConfigurations = new List<ConfigurationModel>();
                    newProfessionalConfig.configured = false;
                    newProfessionalConfig.changedByProductActions = false;
                    newProfessionalConfig.isUpgrade = false;
                    newProfessionalConfig.isDynamicOption = false;
                    newProfessionalConfig.priceEditable = false;
                    parentProduct.configuration.optionConfigurations.add(newProfessionalConfig);
                }
            }
            
            ConfigValidator validator = new ConfigValidator();
            parentProduct.configuration = validator.load(eorServiceId, quote, parentProduct.configuration, 'Always', null);
            allProducts.add(parentProduct);
        }
        return allProducts;
    }
	*/
}