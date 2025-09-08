public without sharing class GpCrmI_CountryMonitoringController {
    
    @AuraEnabled
    public static List<CrmIntegrationDto__c> getDtos(String recordId){
        return [SELECT Id, Name, PayloadType__c, Payload__c, CreatedBy.Name, CreatedDate
                FROM CrmIntegrationDto__c 
                WHERE PayloadType__c = 'countryFeeChanged' AND CountryId__c = :recordId
                ORDER BY CreatedDate DESC];
    }
    
}