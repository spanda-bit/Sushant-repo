public with sharing class GpCrmI_ContractedPricesBatchable implements Database.Batchable<sObject> {
    
    private List<Id> ids;
  
    public GpCrmI_ContractedPricesBatchable(List<Id> ids) { 
        this.ids = ids;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM SBQQ__ContractedPrice__c  WHERE id IN :ids]);
    }

    public static void syncUp(List<Id> ids){
        if(System.isBatch() || System.isFuture() || System.isQueueable() || System.isScheduled()){
            // A batch, future, etc cannot call another batch in salesforce so execute it synchronously even with the
            // risk of CPU limit.
            GpCrmI_Logger.warning('running contracted prices sync up synchronously for '+ids.size()+' records','SBQQ__ContractedPrice__c', 'GpCrmI_ContractedPricesBatchable');
            GpCrmI_ContractedPriceHelper.syncUpByIds(ids);
        }else{
            GpCrmI_ContractedPricesBatchable batch = new GpCrmI_ContractedPricesBatchable(ids);
            Database.executebatch(batch, 10);
        }
        
    }

    public void execute(Database.BatchableContext bc, List<SBQQ__ContractedPrice__c> records){
        if (records.size() > 0) {
        	//List<CrmIntegrationDto__c> dtos = GpCrmI_ContractedPriceHelper.generateCrmDto(records);
        	//insert dtos;
        	GpCrmI_ContractedPriceHelper.syncUpByIds(ids);
        }
        //GpCrmI_ContractedPriceHelper.updatedNotSupportedRecords(ids);
    }

    public void finish(Database.BatchableContext bc){
        System.debug('Contracted prices sync up done: ');
    }

}