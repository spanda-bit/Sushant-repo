public class GpCrmI_LeadBatchable implements Database.Batchable<sObject>{
    private List<Id> ids;
    
    private GpCrmI_LeadBatchable(List<Id> ids){
        this.ids = ids;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, GPP_DES_ID__c
                                         FROM Lead 
                                         WHERE Id IN :ids]);
    }
    
    public void execute(Database.BatchableContext bc, List<Lead> leads){
        GpCrmI_LeadSyncUpHelper.syncUp(leads);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('all given leads synced.');
    }
    
    public static void run(List<Id> ids){
        GpCrmI_LeadBatchable batch = new GpCrmI_LeadBatchable(ids);
        Id batchId = Database.executebatch(batch, 100);
    }
    
}