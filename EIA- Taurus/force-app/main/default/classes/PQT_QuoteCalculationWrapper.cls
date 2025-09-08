public class PQT_QuoteCalculationWrapper {
    @AuraEnabled public String state; // 'Before Calculation' or 'After Calculation'
    @AuraEnabled public String quoteNickname;
    @AuraEnabled public String customerName; 
    @AuraEnabled public String vforceId;
    @AuraEnabled public Decimal depositInMonths;
    @AuraEnabled public String billingCurrency;
    @AuraEnabled public String customerCountry; 
    @AuraEnabled public Decimal managementFee;
    @AuraEnabled public Decimal oneTimeSetupFee;
    @AuraEnabled public Decimal transitionFee;
	@AuraEnabled public List<ProfessionalDetail> quoteRows;

    public class ProfessionalDetail {
        @AuraEnabled public String countryCode; 
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public Decimal annualBaseSalary;
        @AuraEnabled public Decimal annualVariableSalary;
        @AuraEnabled public String residencyStatus; 
    }

    public static PQT_QuoteCalculationWrapper parse(String jsonString) {
        return (PQT_QuoteCalculationWrapper) JSON.deserialize(jsonString, PQT_QuoteCalculationWrapper.class);
    }
}