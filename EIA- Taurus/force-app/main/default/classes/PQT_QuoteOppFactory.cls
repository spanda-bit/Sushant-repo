public class PQT_QuoteOppFactory {
    public static SBQQ__Quote__c createOppAndQuote(Id summaryId, PQT_QuoteCalculationWrapper wrapper, Reseller_Partner_Configuration__mdt config, id acc) {
        User u = [SELECT ContactId, AccountId, Name FROM User WHERE Id = :UserInfo.getUserId()];
        Id oppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Reseller_Portal_Opportunity').getRecordTypeId();
        system.debug('CHECK QUOTE AND OPP FACTORY: '+config);
        system.debug('DEBUG USER: '+u);
        Opportunity newOpp = new Opportunity(
            AccountId = acc,//wrapper.customerName,
            Contracting_Country__c = wrapper.customerCountry,
            ContactId = u.ContactId,
            Pricebook2Id = config.Pricebook_ID__c, //universal pricebook
            Name = u.Name + ' - ' + wrapper.quoteNickname,
            CurrencyIsoCode = wrapper.billingCurrency,
            RecordTypeId = oppRecordTypeId,
            Type = 'New Business',
            StageName = 'Discovery & Value Setting',
            CloseDate = Date.today().addDays(Integer.valueOf(config.Opportunity_Close_Date__c))
        );
        insert newOpp;
        return createQuoteOnly(newOpp.Id, summaryId, wrapper, config);
    }

    public static SBQQ__Quote__c createQuoteOnly(Id oppId, Id summaryId, PQT_QuoteCalculationWrapper wrapper, Reseller_Partner_Configuration__mdt config) {
         SBQQ__Quote__c newQuote = new SBQQ__Quote__c(
            Contracting_Region__c = 'EMEA',
            Payment_Method__c = 'Wire',
            Client_Legal_Entity__c= 'Globalization Partners International Ireland Limited',

             
            SBQQ__Opportunity2__c = oppId,
            SBQQ__PricebookId__c = config.Pricebook_ID__c,
            CurrencyIsoCode = wrapper.billingCurrency,
            Contracting_Country__c = wrapper.customerCountry, 
            Contracting_Currency__c = wrapper.billingCurrency,
            SBQQ__StartDate__c = Date.today().addDays(Integer.valueOf(config.Opportunity_Close_Date__c)),
            SBQQ__SubscriptionTerm__c = config.Default_Subscription_Term__c,
            Pricing_Model__c = 'Meridian Prime',
            Sub_Type__c = 'Reseller Quote'
         );

         if (summaryId != null) {
            newQuote.Quote_Summary__c = summaryId;
         }
        insert newQuote;
        return newQuote;
    }
}