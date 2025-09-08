public with sharing class PQT_QuoteCalculatorController {

    @AuraEnabled(cacheable=true)
    public static List<Country__c> getActiveCountries() {
        return [
            SELECT Id, Name, ISO_2_Code__c, Region__c 
            FROM Country__c 
            WHERE GP_Active_in_CPQ__c = 'Yes' 
            AND ISO_2_Code__c != null
            ORDER BY Name
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Map<String, FeeConfiguration>> getPartnerConfiguration(Id customerAccountId) {
        Map<String, Map<String, FeeConfiguration>> configMap = new Map<String, Map<String, FeeConfiguration>>();
        if (customerAccountId == null) {
            return configMap;
        }

        try {
            Reseller_Partner_Configuration__mdt mdt = PQT_ConfigurationService.getPartnerConfig(customerAccountId);
            
            List<String> currencyList = new List<String>{'AUD', 'CAD', 'CNY', 'EUR', 'GBP', 'SGD', 'USD'};
            
            for (String currencyCode : currencyList) {
                Map<String, FeeConfiguration> currencyConfig = new Map<String, FeeConfiguration>();
                
                currencyConfig.put('managementFee', new FeeConfiguration(
                    (Decimal) mdt.get('Min_Management_Fee_' + currencyCode + '__c'),
                    (Decimal) mdt.get('Max_Management_Fee_' + currencyCode + '__c')
                ));
                currencyConfig.put('oneTimeSetupFee', new FeeConfiguration(
                    (Decimal) mdt.get('Min_OTS_Fee_' + currencyCode + '__c'),
                    (Decimal) mdt.get('Max_OTS_Fee_' + currencyCode + '__c')
                ));
                currencyConfig.put('transitionFee', new FeeConfiguration(
                    (Decimal) mdt.get('Min_Transition_Fee_' + currencyCode + '__c'),
                    (Decimal) mdt.get('Max_Transition_Fee_' + currencyCode + '__c')
                ));
                
                configMap.put(currencyCode, currencyConfig);
            }
        } catch (AuraHandledException e) {
            System.debug('No configuration found for customer ' + customerAccountId + '. Returning empty map.');
        }

        return configMap;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Quote_Summary__c> getRecentCalculations() {
        return [
            SELECT Id, Name, Last_Calculation_Date__c, Customer_Name__c, Status__c
            FROM Quote_Summary__c
            WHERE Status__c != 'Archived'
            AND Last_Calculation_Date__c != null
            ORDER BY Last_Calculation_Date__c DESC
            LIMIT 10
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static Quote_Summary__c getQuoteSummary(Id quoteSummaryId) {
        return [
            SELECT Id, Name, VForce_Id__c, Customer_Name__c, 
                   Deposit_Months__c, Customer_Country__c, Customer_Country__r.Name,Customer_Country__r.ISO_2_Code__c,
                   Billing_Currency__c, Management_Fee__c, One_Time_Setup_Fee__c, 
                   Transition_Fee__c, Input_Professional_Details_JSON__c, 
                   Output_Details_JSON__c, CPQ_Quote__c, CPQ_Quote__r.Name, 
                   Opportunity__c, Status__c, Last_Calculation_Date__c,
                   Total_GP_Fees__c, Total_Professional_Salary__c,
                   Total_Compliant_Employment__c, Total_Monthly_Costs__c,
                   Total_Annual_Costs__c, Total_Other_Country_Costs__c,
                   Total_Deposit__c, Error_Message__c
            FROM Quote_Summary__c
            WHERE Id = :quoteSummaryId
            LIMIT 1
        ];
    }
    
    public class FeeConfiguration {
        @AuraEnabled public Decimal min;
        @AuraEnabled public Decimal max;
        public FeeConfiguration(Decimal min, Decimal max) {
            this.min = min;
            this.max = max;
        }
    }
    
    private static Map<String, Id> getProductIds() {
        Map<String, Id> idMap = new Map<String, Id>();
        for (Product2 prod : [SELECT Id, ProductCode FROM Product2 WHERE ProductCode IN ('EOR_SERVICES', 'PROFESSIONAL')]) {
            if (prod.ProductCode == 'EOR_SERVICES') {
                idMap.put('EOR_SERVICES', prod.Id);
            } else if (prod.ProductCode == 'PROFESSIONAL') {
                idMap.put('PROFESSIONAL_PRODUCT', prod.Id);
            }
        }
        List<SBQQ__ProductOption__c> profOptions = [SELECT Id FROM SBQQ__ProductOption__c WHERE SBQQ__ProductCode__c = 'PROFESSIONAL' LIMIT 1];
        if (!profOptions.isEmpty()) {
            idMap.put('PROFESSIONAL_OPTION', profOptions[0].Id);
        }
        return idMap;
    }
    
    private static Id getCustomerIdByName(String accountName) {
        if (String.isBlank(accountName)) {
            throw new AuraHandledException('The customer name cannot be empty..');
        }

        List<Account> accounts = [SELECT Id, Name FROM Account WHERE Name = :accountName];

        if (accounts.isEmpty()) {
            throw new AuraHandledException('No account found with the name:' + accountName);
        }

        if (accounts.size() > 1) {
            List<String> accountNames = new List<String>();
            for (Account acc : accounts) {
                accountNames.add(acc.Name);
            }
            
            String foundNames = String.join(accountNames, ', ');
            throw new AuraHandledException(
                'We found ' + accounts.size() + ' accounts with that name: ' + foundNames);
        }

        return accounts[0].Id;
    }
    
    @AuraEnabled(cacheable=false)
    public static ProcessResponse processQuoteRequest(String quoteSummaryId, String jsonInput) {
        Id summaryIdForErrorHandling = (String.isNotBlank(quoteSummaryId)) ? Id.valueOf(quoteSummaryId) : null;
        Id jobId = null;
        try {
            PQT_QuoteCalculationWrapper wrapper = PQT_QuoteCalculationWrapper.parse(jsonInput);
			//Once portal users are enabled, these lines must be activated and the line with the # must be deleted.
			//Id contactUserId = [Select ContactId from User where id =: UserInfo.getUserId() LIMIT 1].ContactId;
        	//List<Contact> userContacts = [SELECT Id FROM Contact WHERE id = :contactUserId LIMIT 1];
        	//Id contactId = (userContacts.isEmpty()) ? null : userContacts[0].Id;
            
            //if (contactId == null) {
            //    throw new AuraHandledException('This tool can only be used by a portal user with an associated contact.');
            //}
            //Id customerAccountId = [SELECT AccountId FROM Contact WHERE Id = :contactId LIMIT 1].AccountId;
            //if (customerAccountId == null) {
            //    throw new AuraHandledException('The portal user\'s contact is not associated with an Account.');
            //}

            Id customerAccountId = getCustomerIdByName(wrapper.customerName);//# 
            Reseller_Partner_Configuration__mdt config = PQT_ConfigurationService.getPartnerConfig(customerAccountId);
            PQT_ConfigurationService.validateFees(wrapper, config);
            
            Map<String, Id> productIds = getProductIds();
            Id eorServiceId = productIds.get('EOR_SERVICES');
            Id profId = productIds.get('PROFESSIONAL_PRODUCT');
            Id profOptionId = productIds.get('PROFESSIONAL_OPTION');
    
            Quote_Summary__c summary;
            SBQQ__Quote__c newQuote;
            
            if (wrapper.state == 'Before Calculation') {
                summary = PQT_QuoteSummaryFactory.createSummary(wrapper, JSON.serialize(wrapper.quoteRows));
                newQuote = PQT_QuoteOppFactory.createOppAndQuote(summary.Id, wrapper, config, customerAccountId);
                summary.Opportunity__c = newQuote.SBQQ__Opportunity2__c;
                summary.CPQ_Quote__c = newQuote.Id;
                update summary;
            } else {
                summary = [SELECT Id, Opportunity__c FROM Quote_Summary__c WHERE Id = :quoteSummaryId LIMIT 1];
                newQuote = PQT_QuoteOppFactory.createQuoteOnly(summary.Opportunity__c, summary.Id, wrapper, config);
                summary.CPQ_Quote__c = newQuote.Id;
                update summary;
            }
            
            PQT_CPQBundleService bundleService = new PQT_CPQBundleService();
            Map<String, PQT_DataWrappers.OptionPropertiesWrapper> pqtMap = bundleService.prepareCountryPayMap(wrapper.quoteRows);
            
            Map<String, OptionPropertiesWrapper> referenceMap = translateToRefWrapper(pqtMap);
            
            CPQBundleCreationBatch batch = new CPQBundleCreationBatch(
                newQuote.Id, 
                referenceMap, 
                eorServiceId, 
                profId, 
                profOptionId
            );
            jobId = Database.executeBatch(batch, 5);
            //PQT_NotificationService.publishSuccessEvent(newQuote.Id, summary.Id);
            ProcessResponse response = new ProcessResponse();
            response.jobId = jobId;
            response.summaryId = summary.Id;
            return response;
        } catch (AuraHandledException ahe) {
            throw ahe;
        }catch (Exception e) {
            PQT_NotificationService.publishFailureEvent(summaryIdForErrorHandling, e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public class ProcessResponse {
        @AuraEnabled public Id jobId;
        @AuraEnabled public Id summaryId;
    }
    
    @AuraEnabled(cacheable=true)
    public static String checkStatusAndPublishEvent(Id jobId, Id quoteSummaryId) {
        if (jobId == null) return 'Error';
    
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, ExtendedStatus
                            FROM AsyncApexJob
                            WHERE Id = :jobId
                            LIMIT 1];
        String currentStatus = job.Status;
    
        // Solo publicar el evento si el trabajo ha terminado
        if (currentStatus == 'Completed' || currentStatus == 'Failed' || currentStatus == 'Aborted') {
            // En este punto, el trabajo ha finalizado.
            
            // Determina si hubo errores en el Batch
            Boolean hasErrors = (job.NumberOfErrors > 0 || currentStatus == 'Failed' || currentStatus == 'Aborted');
    
            Quote_Calculation_Complete__e event = new Quote_Calculation_Complete__e(
                Quote_Summary_Id__c = quoteSummaryId,
                User_Id__c = UserInfo.getUserId(),
                // El éxito se basa en si el trabajo se completó sin errores
                Success__c = !hasErrors
            );
            
            // Si hay un error, agrega el mensaje
            if (hasErrors) {
                // El ExtendedStatus contiene el mensaje del error
                event.Error_Message__c = job.ExtendedStatus;
            }
    
            EventBus.publish(event);
        }
    
        return currentStatus;
    }
    
    private static QuoteModel enrichQuoteModel(QuoteModel quoteModel) {
        if (quoteModel == null || quoteModel.record == null || quoteModel.record.Id == null) {
            return quoteModel;
        }
        Id quoteId = quoteModel.record.Id;
        List<SBQQ__Quote__c> fullQuoteList = [
            SELECT Id, SBQQ__Account__r.Id, SBQQ__Account__r.Name, 
                   SBQQ__Opportunity2__r.Id, SBQQ__Opportunity2__r.Name, 
                   SBQQ__Pricebook__r.Id, SBQQ__Pricebook__r.Name 
            FROM SBQQ__Quote__c 
            WHERE Id = :quoteId 
            LIMIT 1
        ];
        if (!fullQuoteList.isEmpty()) {
            SBQQ__Quote__c fullQuoteSObject = fullQuoteList[0];
            quoteModel.record.putSObject('SBQQ__Account__r', fullQuoteSObject.SBQQ__Account__r);
            quoteModel.record.putSObject('SBQQ__Opportunity2__r', fullQuoteSObject.SBQQ__Opportunity2__r);
            quoteModel.record.putSObject('SBQQ__Pricebook__r', fullQuoteSObject.SBQQ__Pricebook__r);
        }
        return quoteModel;
    }
    
    private class AddProductsContext {
        private QuoteModel quote;
        private List<ProductModel> products;
        private final Boolean ignoreCalculate = true;
    
        private AddProductsContext(QuoteModel quote, List<ProductModel> products) {
            this.quote = quote;
            this.products = products;
        }
    }
    
    private static Map<String, OptionPropertiesWrapper> translateToRefWrapper(Map<String, PQT_DataWrappers.OptionPropertiesWrapper> pqtMap) {
        Map<String, OptionPropertiesWrapper> refMap = new Map<String, OptionPropertiesWrapper>();
        
        for (String countryCode : pqtMap.keySet()) {
            PQT_DataWrappers.OptionPropertiesWrapper pqtWrapper = pqtMap.get(countryCode);
            
            OptionPropertiesWrapper refWrapper = new OptionPropertiesWrapper();
            refWrapper.countryCode = pqtWrapper.countryCode;
            refWrapper.payOfProfessionals = new List<OptionPropertiesWrapper.Pay>();
    
            for (PQT_DataWrappers.Pay pqtPay : pqtWrapper.payOfProfessionals) {
                OptionPropertiesWrapper.Pay refPay = new OptionPropertiesWrapper.Pay();
                refPay.quantity = pqtPay.quantity;
                refPay.basePay = pqtPay.basePay;
                refPay.variablePay = pqtPay.variablePay;
                refWrapper.payOfProfessionals.add(refPay);
            }
            refMap.put(countryCode, refWrapper);
        }
        return refMap;
    }
    

}