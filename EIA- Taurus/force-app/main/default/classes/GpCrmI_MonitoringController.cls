public without sharing class GpCrmI_MonitoringController {
    
    @AuraEnabled
    public static List<CrmIntegrationDto__c> getDtosOpportunity(String recordId){
        return [SELECT Id, Name, AccountId__c, PayloadType__c, Payload__c,  CreatedBy.Name, CreatedDate
                FROM CrmIntegrationDto__c 
                WHERE OpportunityId__c = :recordId 
                ORDER BY CreatedDate DESC
                LIMIT 30];   
    }
    
    @AuraEnabled
    public static List<CrmIntegrationDto__c> getDtosAccount(String recordId){
        return [SELECT Id, Name, AccountId__c, PayloadType__c, Payload__c,  CreatedBy.Name, CreatedDate
                FROM CrmIntegrationDto__c 
                WHERE AccountId__c = :recordId 
                ORDER BY CreatedDate DESC
                LIMIT 30];   
    }
    
    @AuraEnabled
    public static List<GpCrmI_Log__c> getLogs(String recordId){
        return [SELECT Id, Name,  CreatedBy.Name, CreatedDate, Log__c, Summary__c, ObjectId__c, ObjectName__c, ProcessName__c, Level__c
                FROM GpCrmI_Log__c 
                WHERE ObjectId__c = :recordId 
                ORDER BY CreatedDate DESC
                LIMIT 30];   
    }
    
}