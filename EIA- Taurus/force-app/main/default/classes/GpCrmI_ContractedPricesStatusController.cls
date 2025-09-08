public without sharing class GpCrmI_ContractedPricesStatusController {
    
    @AuraEnabled
    public static List<SBQQ__ContractedPrice__c> getContractedPrices(String accountId){
        return [SELECT Id, CreatedDate, GPP_Last_Pricing_Sync_Up_Date__c, GPP_Last_Pricing_Sync_Up_Error_Message__c,
                GP_Product_Name__c, Name, GP_Is_Active__c, SBQQ__EffectiveDate__c, SBQQ__ExpirationDate__c,
                SBQQ__Account__r.GPP_Client_Id__c, Percentage_Price_operational__c, SBQQ__Price__c, SBQQ__DiscountSchedule__c
                FROM SBQQ__ContractedPrice__c  
                WHERE SBQQ__Account__c = :accountId 
                ORDER BY CreatedDate ASC
                LIMIT 100];   
    }
}