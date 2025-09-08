public class GpCrmI_OpportunityBatchable implements Database.Batchable<sObject> {
    private List<Id> ids;
    
    private GpCrmI_OpportunityBatchable(List<Id> ids){
        this.ids = ids; 
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM Opportunity WHERE Id IN :ids
                                         AND (RecordType.DeveloperName = 'Main_Record_Type' OR RecordType.DeveloperName = 'Self_Serve')]);
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> opportunities){
        List<Id> ids = new List<Id>();
        for(Opportunity oppty : opportunities){
            ids.add(oppty.id);
        }
        GpCrmI_OpportunityHelper.syncUpByIds(ids);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('all opportunities synced.');
    }
    
    public static void run(List<Id> ids){
        if(System.isBatch() || System.isFuture() || System.isQueueable() || System.isScheduled()){
            // A batch, future, etc cannot call another batch in salesforce so execute it synchronously even with the
            // risk of CPU limit.
            GpCrmI_Logger.warning('running opportunity sync up synchronously for '+ids.size()+' opportunities','Opportunity', 'GpCrmI_OpportunityBatchable');
            GpCrmI_OpportunityHelper.syncUpByIds(ids);
        }else{
            GpCrmI_OpportunityBatchable batch = new GpCrmI_OpportunityBatchable(ids);
            Database.executebatch(batch, 30);
        }
    }
}