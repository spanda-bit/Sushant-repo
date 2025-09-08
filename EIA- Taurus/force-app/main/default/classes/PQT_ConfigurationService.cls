public class PQT_ConfigurationService {
    public static Reseller_Partner_Configuration__mdt getPartnerConfig(Id customerAccountId) {
        if (Test.isRunningTest()) {
            
            Pricebook2 testPricebook = [SELECT Id FROM Pricebook2 WHERE Name = 'Universal Price Book' AND IsActive = true LIMIT 1];
            
            Reseller_Partner_Configuration__mdt fakeConfig = new Reseller_Partner_Configuration__mdt();
            fakeConfig.Pricebook_ID__c = testPricebook.Id;
            fakeConfig.Opportunity_Close_Date__c = 7;
            fakeConfig.Default_Subscription_Term__c = 12;
            //fakeConfig.Threshold_for_Batch_Processing__c = 2;
            
            return fakeConfig;
        }
        if (customerAccountId == null) {
            throw new AuraHandledException('Customer Account ID was not provided in the request.');
        }

        List<Reseller_Partner_Configuration__mdt> configs = [
            SELECT
                Min_Management_Fee_USD__c, Max_Management_Fee_USD__c, Min_Management_Fee_EUR__c, Max_Management_Fee_EUR__c,
                Min_Management_Fee_GBP__c, Max_Management_Fee_GBP__c, Min_Management_Fee_CAD__c, Max_Management_Fee_CAD__c,
                Min_Management_Fee_AUD__c, Max_Management_Fee_AUD__c, Min_Management_Fee_CNY__c, Max_Management_Fee_CNY__c,
                Min_Management_Fee_SGD__c, Max_Management_Fee_SGD__c,
                Min_One_Time_Setup_Fee_CAD__c, Min_One_Time_Setup_Fee_CNY__c, Min_One_Time_Setup_Fee_EUR__c,
                Min_One_Time_Setup_Fee_GBP__c, Min_One_Time_Setup_Fee_SGD__c, Min_One_Time_Setup_Fee_USD__c,
                Max_One_Time_Setup_Fee_AUD__c, Max_One_Time_Setup_Fee_CAD__c, Max_One_Time_Setup_Fee_CNY__c,
                Max_One_Time_Setup_Fee_EUR__c, Max_One_Time_Setup_Fee_GBP__c, Max_One_Time_Setup_Fee_SGD__c,
                Max_One_Time_Setup_Fee_USD__c,
                Min_Transition_Fee_AUD__c, Min_Transition_Fee_CAD__c, Min_Transition_Fee_CNY__c,
                Min_Transition_Fee_EUR__c, Min_Transition_Fee_GBP__c, Min_Transition_Fee_SGD__c,
                Min_Transition_Fee_USD__c, Max_Transition_Fee_AUD__c, Max_Transition_Fee_CAD__c,
                Max_Transition_Fee_CNY__c, Max_Transition_Fee_EUR__c, Max_Transition_Fee_GBP__c,
                Max_Transition_Fee_SGD__c, Max_Transition_Fee_USD__c,
				Default_Subscription_Term__c, Pricebook_ID__c, Opportunity_Close_Date__c
            FROM Reseller_Partner_Configuration__mdt
            WHERE Reseller_Partner_Account__c = :customerAccountId
            LIMIT 1
        ];

        if (configs.isEmpty()) {
            throw new AuraHandledException('No specific fee configuration found for this customer. Please contact support.');
        }
        return configs[0];
    }

    public static void validateFees(PQT_QuoteCalculationWrapper wrapper, Reseller_Partner_Configuration__mdt config) {
        String aCurrency = wrapper.billingCurrency.toUpperCase();
        validateSingleFee(
            'Management Fee', wrapper.managementFee, aCurrency,
            (Decimal)config.get('Min_Management_Fee_' + aCurrency + '__c'),
            (Decimal)config.get('Max_Management_Fee_' + aCurrency + '__c')
        );
        validateSingleFee(
            'One-Time Setup Fee', wrapper.oneTimeSetupFee, aCurrency,
            (Decimal)config.get('Min_One_Time_Setup_Fee_' + aCurrency + '__c'),
            (Decimal)config.get('Max_One_Time_Setup_Fee_' + aCurrency + '__c')
        );
        validateSingleFee(
            'Transition Fee', wrapper.transitionFee, aCurrency,
            (Decimal)config.get('Min_Transition_Fee_' + aCurrency + '__c'),
            (Decimal)config.get('Max_Transition_Fee_' + aCurrency + '__c')
        );
    }

    private static void validateSingleFee(String feeName, Decimal value, String aCurrency, Decimal min, Decimal max) {
        if (min != null && value < min) {
            throw new AuraHandledException(feeName + ' (' + value + ') cannot be less than the minimum of ' + min + ' ' + aCurrency);
        }
        if (max != null && value > max) {
            throw new AuraHandledException(feeName + ' (' + value + ') cannot be more than the maximum of ' + max + ' ' + aCurrency);
        }
    }
}