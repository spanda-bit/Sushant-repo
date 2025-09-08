public class PQT_QuoteSummaryFactory {
    public static Quote_Summary__c createSummary(PQT_QuoteCalculationWrapper wrapper, String rawJson) {

        Id countryId = getCountryId(wrapper.customerCountry);
        //String accountName = getAccountName(wrapper.customerName);


        Quote_Summary__c summary = new Quote_Summary__c(
            Name = wrapper.quoteNickname,
            Customer_Name__c = wrapper.customerName, 
            Deposit_Months__c = wrapper.depositInMonths,
            Billing_Currency__c = wrapper.billingCurrency,
            Customer_Country__c = countryId,
            Management_Fee__c = wrapper.managementFee,
            One_Time_Setup_Fee__c = wrapper.oneTimeSetupFee,
            Transition_Fee__c = wrapper.transitionFee,
            VForce_Id__c = wrapper.vforceId,
            Input_Professional_Details_JSON__c = rawJson,
            Status__c = 'Draft'
        );

        
        insert summary;
		system.debug('Check Summary: '+summary);

        return summary;
    }

    private static String getAccountName(Id accountId) {
        if (accountId == null) return null;
        Account acc = [SELECT Name FROM Account WHERE Id = :accountId LIMIT 1];
        return acc != null ? acc.Name : null;
    }

    public static Id getCountryId(String countryName) {
        if (String.isBlank(countryName)) return null;
        List<Country__c> countries = [SELECT Id FROM Country__c WHERE Name = :countryName LIMIT 1];
        return !countries.isEmpty() ? countries.get(0).Id : null;
    }
}